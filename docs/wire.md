# Unix sockets, file descriptors, poll and shared memory

What a Wayland server needs from the operating system, as Axión primitives: a listening unix
socket, `poll` over the listener and every client, binary messages that carry file descriptors
(`SCM_RIGHTS`), memfds for data it hands out (a keymap), and shared memory mapped from the fds
clients send (`wl_shm` pools). They run in ordinary functions on every backend (the interpreter,
`--dev`, `--release`), so a server is one poll loop that threads its state through. Inside a
session task (`bound`/`spawn`) the socket operations stay the scheduler's suspension points
(docs/async-sockets.md); the primitives below are for ordinary code.

The runtime side is `axion_rt::wire` (the interpreter calls the same functions).

## Types

Two linear types join `Sock` and `Listener` (spec R3):

- **`Fd`**: a file descriptor the program owns — received with a message, or made by
  `fdFromBuffer`, `fdMemfd` or `fdDup`. `-1` when there was none to take, `-errno` when making it failed. It is consumed
  exactly once on every path: closed (`fdClose`), sent (`netSendFd`) or mapped (`fdMap`).
- **`Mapping`**: memory mapped from an `Fd`. Unmapped exactly once (`mapUnmap`); `mapResize`
  consumes it and hands back the resized one.

Forgetting one is AX0002, using one twice AX0001, using one after it was consumed AX0004. A
record holding one is itself linear, and so is any value holding one anywhere in its type: a
`List Fd`, a `Maybe Mapping`, an `(Int, Sock)`, a `List Pool` of such records, or a record with a
field of one of those. Take it apart with `case` and consume each part (a function over the list,
`%1`, one element at a time); a parameter without `%1` only reads it. Dropping one, a `_` over an
element, and `take`/`drop`/`head`/`last`/`nub`/`delete` on one (they drop elements) are AX0002.
`++` hands both lists on. A resource made right there and only read is AX0002 too:
`fdNum (fdMemfd 16)`, or `size (fdMemfd 8)` with `size` reading its parameter, leaves nothing that
could close it; bind it (`let f = fdMemfd 16`), use it, then close it.

## Primitives

| Primitive | Type | |
|---|---|---|
| `unixListen` | `String -> Listener` | listen at a path; a socket file left by a dead server is replaced, a live one is `-EADDRINUSE` |
| `unixConnect` | `String -> Sock` | connect to a path |
| `sockFd`, `listenerFd` | `Sock -> Int`, `Listener -> Int` | the descriptor (negative: `-errno` of a failed open), for `netPoll` |
| `netPoll` | `List Int -> Int -> List Int` | the fds that are readable, hung up or in error after at most the timeout in ms (`-1`: wait), in the order given; `[]` on a timeout |
| `netRecvBuf` | `Sock -> Int -> Buffer U8` | at most `n` bytes; empty when the peer closed. The fds that came with them wait in the socket's queue |
| `netTakeFd` | `Sock -> Fd` | the oldest fd received on the socket not yet taken (`fdNum` is `-1` when none) |
| `netSendFd` | `Sock -> Fd -> Int` | the fd goes out with the next send on the socket (`netSendBuf`, `netSend`) and is closed once sent |
| `fdNum` | `Fd -> Int` | the descriptor number |
| `fdClose` | `Fd -> IO ()` | close it |
| `fdFromBuffer` | `Buffer a -> Fd` | a sealed memfd holding the buffer's bytes (it maps read-only) |
| `fdMemfd` | `Int -> Fd` | a memfd of `n` zero bytes, not sealed: memory to write into and share |
| `fdDup` | `Fd -> Fd` | a second descriptor for the same file (to map one and send the other) |
| `fdMap` | `Fd -> Int -> Mapping` | map `n` bytes shared (read-write, else read-only); the fd is closed |
| `fdOpen` | `String -> Fd` | a device opened read-write, non-blocking and close-on-exec (a DRM card, an evdev node); `fdNum` is `-errno` when it failed |
| `fdMapAt` | `Fd -> Int -> Int -> Mapping` | `fdMapAt fd n off`: `n` bytes from byte `off`, shared read-write; the fd stays open (a DRM card maps each buffer at its own offset) |
| `fdRead` | `Fd -> Int -> Buffer U8` | at most `n` bytes read from the fd; empty when none are ready (it is non-blocking), at its end or on an error |
| `mapLen` | `Mapping -> Int` | its length, or `-errno` when the map failed |
| `mapAddr` | `Mapping -> Int` | its address, for FFI (`0` when the map failed) |
| `mapReadU8`, `mapReadU32` | `Mapping -> Int -> Int` | a byte / little-endian u32 at a byte offset; out of range stops the program |
| `mapWriteU32` | `Mapping -> Int -> Int -> Int` | write a little-endian u32 at a byte offset; out of range, or a read-only mapping, stops the program |
| `mapFill32` | `Mapping -> Int -> Int -> Int -> Int` | `mapFill32 m off count v`: `count` words `v` from `off` (checked the same way) |
| `mapCopy` | `Mapping -> Int -> Mapping -> Int -> Int -> Int` | `mapCopy dst doff src soff n`: `n` bytes copied (both ranges checked; they may overlap) |
| `mapResize` | `Mapping -> Int -> Mapping` | grow or shrink it (it may move) |
| `mapUnmap` | `Mapping -> IO ()` | unmap it |

`netListen`, `netConnect`, `netAccept`, `netRecv`, `netSend`, `netSendBuf` and `netClose` also
run in ordinary functions now, as blocking calls (natively they were session-only). Messages are
binary, so they go through `Buffer`s (`pokeU32`/`peekU32`) rather than `String`s, which stop at
the first NUL byte.

## A poll loop

```haskell
serve :: Listener %1 -> Int -> IO ()
serve l n = do
  let ready = netPoll [listenerFd l] 1000
  if length ready == 0 then netCloseL l
  else do
    let s = netAccept l
    let msg = netRecvBuf s 4096
    let f = netTakeFd s          -- the fd sent with the message, if any
    let m = fdMap f 4096
    putStrLn (showInt (bufLen msg) ++ " bytes, then " ++ showInt (mapReadU32 m 0))
    _ <- mapUnmap m
    _ <- netClose s
    serve l (n + 1)
```

`axionc/tests/fixtures/wire_unix_fds.axi` runs a client and a server in one process.
`examples/axwl/` is a Wayland server built on them: the wire format in `Wire.axi`, the replies in
`Proto.axi`, input in `Input.axi`, the nested host window in `Host.axi`, the poll loop in
`axwl.axi`. It serves the real `foot` terminal: surfaces, subsurfaces, shm buffers read from the
client's pool, xdg toplevels and their configure, xdg popups (a positioner's anchor, gravity and
offset; the grab) and window geometry, server-side decorations (or none: `AXWL_CSD=1` leaves
them to the client, foot's as subsurfaces), frame callbacks, one
output, a seat with a keyboard (an xkb keymap sent as a memfd: `AXWL_KEYMAP`, else the system's
US layout; keys, modifiers, repeat info) and a pointer (enter, motion, buttons, scroll). The
keyboard focus goes to a toplevel with its first buffer.

- Headless (the default): `AXWL_INPUT` plays an input script (`type TEXT`, `key NAME`, `move X Y`,
  `click`, `down`/`up` (a button held), `press`/`release MOD` (a modifier held), `wait N`, one a
  line) to the focused window, and `AXWL_SHOT=FILE` writes each
  window-sized frame as an image.
- Nested: `AXWL_HOST=wayland-1` (or a socket path) opens a window on that display, and the
  clients' toplevels become windows in it: placed in a cascade, two thirds of its size, stacked
  (a new one on top). Each keeps a copy of its last frame, so only the damaged rectangles are
  copied in (`mapCopy`) and any part of the window can be drawn again. The host's keyboard (its
  keymap included) goes to the focused window, the pointer to the window under it, and a click
  raises that window and gives it the focus. Alt+drag moves a window (left button) or resizes
  it (right button: its client is asked for the new size and the window takes it with the next
  frame); `AXWL_MOD=super` uses Super instead, for a host that keeps Alt. Popups and
  subsurfaces are windows tied to their toplevel: placed from it, moved, raised and gone with
  it. A popup with the grab has the keyboard, and a click outside the client's popups dismisses
  them (popup_done) without reaching any window. Try it inside
  your session with `AXWL_HOST=$WAYLAND_DISPLAY axionc --release examples/axwl/axwl.axi -- /tmp/axwl.sock`,
  then `WAYLAND_DISPLAY=/tmp/axwl.sock foot`.

- On a screen: `AXWL_DRM=/dev/dri/cardN` shows the clients on that card through KMS, with no
  other compositor (`Drm.axi`: libdrm through the FFI). Every connected connector is used at its
  preferred mode, with a CRTC of its own; the screens sit side by side from the left
  (`Output.axi`), on one canvas as wide as all of them and as tall as the tallest, and windows
  move across them as across one screen. Clients are told of each screen as a `wl_output` (the
  first is global 7, the others 20, 21, …): where it sits, its mode and refresh rate, its size in
  mm and its connector's name ("eDP-1"). Nested or headless, they are told of one, 1920x1080.
  The pointer stays on the screens (off canvas no screen shows) and is drawn by the cursor plane
  of the screen it is on. `AXWL_SCREENS=N` uses the first N
  only. The canvas is a CPU-mapped dumb buffer twice that height: two framebuffers per screen,
  its rectangles of the two halves. axwl composes into the one not shown, as it does into a host window's buffer, and
  flips to it (`drmModePageFlip`): the screen takes it at the next vertical blank, never showing
  a frame half drawn, and the card says so with an event on its fd (every screen flips; the frame
  is shown when all have). What changed waits until then, and the next frame carries all of it, with what the other buffer missed. Frame
  callbacks fire when their frame is on the screen, so clients draw at the screen's refresh
  rate, no faster; a client whose drawing shows nothing gets its callbacks at the next vertical
  blank. A card that refuses the second framebuffer gets one, drawn into as it shows. The card
  must be free: a running compositor holds it (DRM master), and axwl says so. The test uses the
  kernel's virtual card (`modprobe vkms`), found by its `Virtual` connector; `DrmShow.axi` puts a
  test picture on a card by itself, flipping to it.

- The seat: on a card (or headless with `AXWL_SEAT=1`) axwl asks seatd for the seat over its
  socket (`$SEATD_SOCK`, else `/run/seatd.sock`) in `Seat.axi`, its protocol written out in
  Axión rather than libseat, whose events come as C callbacks. seatd opens the card (and makes
  axwl its master) and every `/dev/input/event*` node, and hands their fds over the socket, so
  axwl needs neither root nor the `input` group. `Evdev.axi` turns the kernel's input events
  into axwl's input: keys with the modifiers worked out by libxkbcommon (`Xkb.axi`: the keymap
  compiled from `XKB_DEFAULT_LAYOUT`, `_VARIANT`, `_OPTIONS`, `_MODEL` and `_RULES` and sent to
  the clients, each key run through its state, so AltGr, Caps Lock, Num Lock and a second layout
  behave as the layout says), the mouse's relative motion
  moving a pointer kept on the screen (drawn by the card's cursor plane), buttons and wheels.
  Touchpads move it by the finger's motion, scaled by the pad's resolution (asked of the kernel,
  `EVIOCGABS`) with a little acceleration (`AXWL_TOUCHPAD_SPEED`, pixels per mm: 8); two
  fingers scroll; a tap is the left button, two fingers the right, three the middle, and a
  clickpad pressed with two fingers down is the right button.
  Ctrl+Alt+F1…F12 asks seatd for that session (a VT switch) and Ctrl+Alt+Backspace stops axwl:
  neither reaches a client. When seatd gives the seat to another session it revokes the input
  devices; axwl closes them, agrees, and on getting the seat back sets the screen's mode again,
  draws it whole and opens the input devices anew. Without seatd the card is opened directly,
  and `AXWL_SEAT=0` asks for that. `AXWL_EVDEV=PATH,…` adds input devices opened directly (the
  test feeds one through a FIFO); headless axwl with input devices keeps its windows, so the
  pointer has something to point at. Devices plugged in later are seen through the kernel's
  uevents (`Hotplug.axi`: a `NETLINK_KOBJECT_UEVENT` socket, which needs no privilege and no
  udev): an input event node added is asked of seatd like the first ones. A device unplugged
  stops reading; axwl closes it and tells seatd. `AXWL_UEVENTS=PATH` reads uevents from a FIFO
  instead (the test's).

`scripts/axwl-test.sh` speaks seatd's protocol with a private seatd (one built with a relative
socket path, never the system's: a device's fd received, an evdev node refused, the seat handed to
another session and back), serves an Axión client that shares a memfd pool, `wayland-info` and `foot`
(its window, typing into its shell, a click it reports), and runs every build nested in a headless
one: several foots moved and resized, `PopupClient.axi` (a toplevel, a subsurface and a grabbing
popup, composed in place and dismissed by a click outside), and foot drawing its own
decorations. It types into foot and clicks through kernel-format input events, hands axwl's
seat to another session with Ctrl+Alt+F2 and back, and plugs a device in through kernel-format
uevents.

## Limits

- One message carries at most 28 fds (libwayland's limit); more queued fds go with later sends.
- Sends block when the peer's buffer is full (there is no output buffering yet).
- Mappings are read-only from Axión apart from FFI through `mapAddr`.
- Linux only (`memfd_create`, `mremap`, `MSG_CMSG_CLOEXEC`).
- axwl on a card: drawn by the CPU into dumb buffers (no GPU composition, no direct scan-out of a
  client's buffer); screens side by side in the card's order, each at its preferred mode (no
  arrangement, scale or rotation of one's own, one card only, a screen plugged in later not seen;
  no `wl_surface.enter`, so a client does not learn which screen its window is on); with
  `AXWL_KEYMAP`, the
  modifiers of evdev's keys from a US table (the keymap clients get is the file's); no key repeat
  from axwl (clients repeat keys themselves);
  touchpads read through the kernel's single-touch emulation (no palm rejection, no
  disable-while-typing, no natural scrolling or pinch gestures), and every absolute device is taken
  for a touchpad (a touchscreen or tablet moves the pointer relatively); devices plugged in are
  seen only by native builds and only with seatd (the interpreter's FFI cannot bind the netlink
  socket).
- axwl's popups go where their positioner says, never moved or flipped to stay inside the
  window (no constraint adjustment); subsurfaces draw in the order they were made, on top of
  their parent (no place_above/place_below), and every commit shows (no synchronized mode).
