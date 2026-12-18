# evgen.py FIFO STEPS…: writes struct input_event records to FIFO. Steps: "type:TEXT", "key:CODE",
# "chord:CODE,CODE,…" (held in order, released in reverse), "rel:DX,DY", "btn:CODE", "sleep:S"
import struct, sys, time
row = {}
for base, s, sh in ((2, "1234567890-=", "!@#$%^&*()_+"), (16, "qwertyuiop[]", "QWERTYUIOP{}"),
                    (30, "asdfghjkl;'`", 'ASDFGHJKL:"~'), (43, "\\zxcvbnm,./", "|ZXCVBNM<>?")):
    for i, c in enumerate(s): row[c] = (base + i, False)
    for i, c in enumerate(sh): row[c] = (base + i, True)
row[" "] = (57, False); row["\n"] = (28, False)
f = open(sys.argv[1], "wb", buffering=0)
def ev(t, c, v): f.write(struct.pack("<qqHHi", 0, 0, t, c, v))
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
    elif kind == "sleep": time.sleep(float(arg))
