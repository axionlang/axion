# evgen.py FIFO STEPS…: writes struct input_event records to FIFO. Steps: "type:TEXT", "key:CODE",
# "chord:CODE,CODE,…" (held in order, released in reverse), "rel:DX,DY", "btn:CODE" (pressed and
# released; "down:CODE", "up:CODE" one of them), "sleep:S";
# touchpad (absolute, single-touch): "swipe:FINGERS,X,Y,DX,DY,STEPS" (the fingers down at X,Y,
# moved by DX,DY a step at a time, ~10 ms apart, then lifted), "tap:FINGERS"
import struct, sys, time
row = {}
for base, s, sh in ((2, "1234567890-=", "!@#$%^&*()_+"), (16, "qwertyuiop[]", "QWERTYUIOP{}"),
                    (30, "asdfghjkl;'`", 'ASDFGHJKL:"~'), (43, "\\zxcvbnm,./", "|ZXCVBNM<>?")):
    for i, c in enumerate(s): row[c] = (base + i, False)
    for i, c in enumerate(sh): row[c] = (base + i, True)
row[" "] = (57, False); row["\n"] = (28, False)
f = open(sys.argv[1], "wb", buffering=0)
def ev(t, c, v):
    now = time.time()
    f.write(struct.pack("<qqHHi", int(now), int(now * 1e6) % 1000000, t, c, v))
TOOL = {1: 325, 2: 333, 3: 334, 4: 335}
def touch(n, x, y):
    ev(1, 330, 1); ev(1, TOOL[n], 1); ev(3, 0, x); ev(3, 1, y); syn()
def lift(n): ev(1, 330, 0); ev(1, TOOL[n], 0); syn()
def syn(): ev(0, 0, 0)
def key(c, v): ev(1, c, v); syn()
for step in sys.argv[2:]:
    kind, _, arg = step.partition(":")
    if kind == "type":
        for ch in arg:
            code, shift = row[ch]
            if shift: key(42, 1)
            key(code, 1); key(code, 0)
            if shift: key(42, 0)
            time.sleep(0.01)
    elif kind == "key": key(int(arg), 1); key(int(arg), 0)
    elif kind == "chord":
        cs = [int(x) for x in arg.split(",")]
        for c in cs: key(c, 1)
        for c in reversed(cs): key(c, 0)
    elif kind == "rel":
        dx, dy = (int(x) for x in arg.split(",")); ev(2, 0, dx); ev(2, 1, dy); syn()
    elif kind == "btn": key(int(arg), 1); key(int(arg), 0)
    elif kind == "down": key(int(arg), 1)
    elif kind == "up": key(int(arg), 0)
    elif kind == "sleep": time.sleep(float(arg))
    elif kind == "swipe":
        n, x, y, dx, dy, steps = (int(v) for v in arg.split(","))
        touch(n, x, y); time.sleep(0.01)
        for i in range(1, steps + 1):
            ev(3, 0, x + dx * i); ev(3, 1, y + dy * i); syn(); time.sleep(0.01)
        lift(n)
    elif kind == "tap":
        n = int(arg); touch(n, 1000, 1000); time.sleep(0.03); lift(n)
