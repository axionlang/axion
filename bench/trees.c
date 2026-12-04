/* Binary-trees allocation kernel: the C tier for bench/trees.axi (malloc/free per node). */
#include <stdio.h>
#include <stdlib.h>
typedef struct Node { struct Node *l, *r; } Node;
static Node *make(long d) {
  Node *n = malloc(sizeof *n);
  if (d == 0) { n->l = n->r = NULL; } else { n->l = make(d - 1); n->r = make(d - 1); }
  return n;
}
static long check(Node *t) {  /* walks and frees, like Axion's consuming `check` */
  if (!t) return 0;
  long c = 1 + check(t->l) + check(t->r);
  free(t);
  return c;
}
int main(void) {
  Node *long_lived = make(18);
  long s = 0;
  for (long d = 4; d <= 18; d += 2)
    for (long i = 1L << (18 - d + 4); i; i--) s += check(make(d));
  printf("%ld\n", s + check(long_lived));
  return 0;
}
