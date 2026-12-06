// netload — a small closed-loop load generator for the socket servers (scripts/net-load.sh).
//
//   netload echo HOST PORT CONNS THREADS SECONDS   persistent connections, each sends 64 bytes and
//                                                   waits for the 64 to come back, again and again
//   netload http HOST PORT CONNS THREADS SECONDS   a new connection per `GET / HTTP/1.1`, reading
//                                                   the reply until the server closes it
//
// CONNS connections are spread over THREADS threads, each with its own epoll. Every connection has
// one request in flight at a time (closed loop), so CONNS is the concurrency. Prints one line:
//   requests=N errors=E rps=R p50_us=… p99_us=… max_us=…
// Latency is from the request's first byte written (echo) or the connect call (http) to the last
// byte of its reply. An error (refused, reset, short reply) counts and the connection starts over.
#define _GNU_SOURCE
#include <arpa/inet.h>
#include <errno.h>
#include <fcntl.h>
#include <netinet/in.h>
#include <netinet/tcp.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/epoll.h>
#include <sys/socket.h>
#include <time.h>
#include <unistd.h>

enum { ECHO, HTTP };
enum { MSG = 64 };

static int mode, port, seconds;
static struct sockaddr_in addr;
static const char http_req[] = "GET / HTTP/1.1\r\nHost: localhost\r\n\r\n";

typedef struct {
  int fd;
  int sent, got;   // bytes of the current request written / of its reply read
  uint64_t t0;     // when the current request started (ns)
} Conn;

typedef struct {
  int nconns;
  uint64_t requests, errors;
  uint32_t *lat;   // latencies in µs
  size_t nlat, cap;
} Worker;

static uint64_t now_ns(void) {
  struct timespec ts;
  clock_gettime(CLOCK_MONOTONIC, &ts);
  return (uint64_t)ts.tv_sec * 1000000000u + (uint64_t)ts.tv_nsec;
}

static void record(Worker *w, uint64_t ns) {
  if (w->nlat == w->cap) {
    w->cap = w->cap ? w->cap * 2 : 1 << 16;
    w->lat = realloc(w->lat, w->cap * sizeof *w->lat);
    if (!w->lat) { perror("realloc"); exit(2); }
  }
  w->lat[w->nlat++] = (uint32_t)(ns / 1000);
  w->requests++;
}

// Open a non-blocking connection for `c` and register it (write interest: the connect finishing).
static void open_conn(int ep, Conn *c) {
  c->fd = socket(AF_INET, SOCK_STREAM | SOCK_NONBLOCK | SOCK_CLOEXEC, 0);
  if (c->fd < 0) { perror("socket"); exit(2); }
  int one = 1;
  setsockopt(c->fd, IPPROTO_TCP, TCP_NODELAY, &one, sizeof one);
  c->sent = c->got = 0;
  c->t0 = now_ns();
  if (connect(c->fd, (struct sockaddr *)&addr, sizeof addr) < 0 && errno != EINPROGRESS) {
    // refused at once: try again on the next round through the loop
  }
  struct epoll_event ev = {.events = EPOLLOUT | EPOLLIN, .data.ptr = c};
  epoll_ctl(ep, EPOLL_CTL_ADD, c->fd, &ev);
}

static void restart(int ep, Conn *c) {
  epoll_ctl(ep, EPOLL_CTL_DEL, c->fd, NULL);
  close(c->fd);
  open_conn(ep, c);
}

// Write what is left of the current request; switch to read interest once it is all out.
static int pump_write(int ep, Conn *c) {
  const char *buf = mode == ECHO ? "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcde\n"
                                 : http_req;
  int len = mode == ECHO ? MSG : (int)sizeof http_req - 1;
  while (c->sent < len) {
    ssize_t n = write(c->fd, buf + c->sent, len - c->sent);
    if (n < 0) return errno == EAGAIN ? 0 : -1;
    c->sent += (int)n;
  }
  struct epoll_event ev = {.events = EPOLLIN, .data.ptr = c};
  epoll_ctl(ep, EPOLL_CTL_MOD, c->fd, &ev);
  return 0;
}

static void *run(void *arg) {
  Worker *w = arg;
  int ep = epoll_create1(EPOLL_CLOEXEC);
  Conn *cs = calloc((size_t)w->nconns, sizeof *cs);
  for (int i = 0; i < w->nconns; i++) open_conn(ep, &cs[i]);
  uint64_t end = now_ns() + (uint64_t)seconds * 1000000000u;
  struct epoll_event evs[256];
  char buf[65536];
  while (now_ns() < end) {
    int n = epoll_wait(ep, evs, 256, 100);
    for (int k = 0; k < n; k++) {
      Conn *c = evs[k].data.ptr;
      if (evs[k].events & (EPOLLERR | EPOLLHUP) && !(evs[k].events & EPOLLIN)) {
        w->errors++;
        restart(ep, c);
        continue;
      }
      if (evs[k].events & EPOLLOUT) {
        if (pump_write(ep, c) < 0) { w->errors++; restart(ep, c); }
        continue;
      }
      for (;;) {
        ssize_t r = read(c->fd, buf, sizeof buf);
        if (r > 0) {
          c->got += (int)r;
          if (mode == ECHO && c->got >= MSG) {
            record(w, now_ns() - c->t0);
            c->got = c->sent = 0;
            c->t0 = now_ns();
            struct epoll_event ev = {.events = EPOLLOUT, .data.ptr = c};
            epoll_ctl(ep, EPOLL_CTL_MOD, c->fd, &ev);
            break;
          }
          continue;
        }
        if (r == 0) {  // closed by the server: an http reply is complete, an echo is an error
          if (mode == HTTP && c->got > 0) record(w, now_ns() - c->t0);
          else w->errors++;
          restart(ep, c);
        } else if (errno != EAGAIN) {
          w->errors++;
          restart(ep, c);
        }
        break;
      }
    }
  }
  for (int i = 0; i < w->nconns; i++) close(cs[i].fd);
  free(cs);
  close(ep);
  return NULL;
}

static int cmp_u32(const void *a, const void *b) {
  uint32_t x = *(const uint32_t *)a, y = *(const uint32_t *)b;
  return (x > y) - (x < y);
}

int main(int argc, char **argv) {
  if (argc != 7) {
    fprintf(stderr, "usage: netload echo|http HOST PORT CONNS THREADS SECONDS\n");
    return 2;
  }
  mode = strcmp(argv[1], "http") == 0 ? HTTP : ECHO;
  port = atoi(argv[3]);
  int conns = atoi(argv[4]), threads = atoi(argv[5]);
  seconds = atoi(argv[6]);
  if (threads < 1) threads = 1;
  if (conns < threads) threads = conns;
  addr.sin_family = AF_INET;
  addr.sin_port = htons((uint16_t)port);
  inet_pton(AF_INET, argv[2], &addr.sin_addr);

  Worker *ws = calloc((size_t)threads, sizeof *ws);
  pthread_t *ts = calloc((size_t)threads, sizeof *ts);
  uint64_t t0 = now_ns();
  for (int i = 0; i < threads; i++) {
    ws[i].nconns = conns / threads + (i < conns % threads);
    pthread_create(&ts[i], NULL, run, &ws[i]);
  }
  uint64_t req = 0, err = 0;
  size_t nlat = 0;
  for (int i = 0; i < threads; i++) {
    pthread_join(ts[i], NULL);
    req += ws[i].requests;
    err += ws[i].errors;
    nlat += ws[i].nlat;
  }
  double secs = (double)(now_ns() - t0) / 1e9;
  uint32_t *all = malloc((nlat ? nlat : 1) * sizeof *all);
  size_t k = 0;
  for (int i = 0; i < threads; i++) {
    memcpy(all + k, ws[i].lat, ws[i].nlat * sizeof *all);
    k += ws[i].nlat;
    free(ws[i].lat);
  }
  qsort(all, nlat, sizeof *all, cmp_u32);
  uint32_t p50 = nlat ? all[nlat / 2] : 0, p99 = nlat ? all[nlat * 99 / 100] : 0,
           mx = nlat ? all[nlat - 1] : 0;
  printf("requests=%llu errors=%llu rps=%.0f p50_us=%u p99_us=%u max_us=%u\n",
         (unsigned long long)req, (unsigned long long)err, (double)req / secs, p50, p99, mx);
  return 0;
}
