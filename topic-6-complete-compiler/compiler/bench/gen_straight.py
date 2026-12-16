#!/usr/bin/env python3
"""gen_straight.py - emits the straight-line arithmetic benchmark.

One 'cycle' is 9 statements.  The body is emitted `cycles` times in a row,
optionally wrapped in a driver loop that repeats it `repeat` times.

Values are kept bounded (every feedback statement divides back down), so the
program never overflows: SPIM's `add`/`sub` trap on signed overflow.  The
generator re-executes the program in Python and refuses to emit anything that
overflows or divides by zero, and returns the exact output SPIM must print.

The cycle deliberately contains optimizer targets:
    e = a - b;               dead store (overwritten before any read)
    e = 2 * 3 + 4 * 5 - 1;   constant folding
    a = a + 0;  c = c * 1;   algebraic simplification
"""
import sys

CYCLE = [
    "a = (a * 3 + b) / 4;",
    "b = (b * 2 + c * 2 + a) / 5;",
    "c = (a + b + c) / 3;",
    "e = a - b;",
    "e = 2 * 3 + 4 * 5 - 1;",
    "d = a * 2 + b * 3 - c;",
    "d = d + e;",
    "a = a + 0;",
    "c = c * 1;",
]
LIM = 2**31


def tdiv(x, y):                      # C / MIPS div truncates toward zero
    q = abs(x) // abs(y)
    return q if (x >= 0) == (y >= 0) else -q


def run_cycle(v):
    a, b, c, d, e = v
    # sequential evaluation, checking every intermediate value
    def chk(*xs):
        for x in xs:
            if not -LIM <= x < LIM:
                raise OverflowError("benchmark would overflow int32")
    t = a * 3;            chk(t, t + b);              a = tdiv(t + b, 4)
    t = b * 2 + c * 2;    chk(b * 2, c * 2, t, t + a); b = tdiv(t + a, 5)
    chk(a + b, a + b + c);                             c = tdiv(a + b + c, 3)
    e = a - b;            chk(e)
    e = 2 * 3 + 4 * 5 - 1
    chk(a * 2, b * 3, a * 2 + b * 3, a * 2 + b * 3 - c); d = a * 2 + b * 3 - c
    d = d + e;            chk(d)
    return [a, b, c, d, e]


def build(cycles, repeat=1):
    """Return (source_text, expected_output_list)."""
    v = [7, 11, 13, 0, 0]
    for _ in range(cycles * repeat):
        v = run_cycle(v)
    ind = "        " if repeat > 1 else "    "
    body = "\n".join(ind + s for s in CYCLE) + "\n"
    out = ["/* straight-line arithmetic benchmark: %d cycles x %d statements, "
           "repeated %d time(s) */" % (cycles, len(CYCLE), repeat),
           "int main() {",
           "    int a; int b; int c; int d; int e; int r;",
           "    a = 7; b = 11; c = 13; d = 0; e = 0;"]
    if repeat > 1:
        out.append("    for (r = 0; r < %d; r = r + 1) {" % repeat)
    out.append(body * cycles)
    if repeat > 1:
        out.append("    }")
    out += ["    print(a); print(b); print(c); print(d); print(e);",
            "    return 0;", "}", ""]
    return "\n".join(out), v


if __name__ == "__main__":
    cyc = int(sys.argv[1]) if len(sys.argv) > 1 else 100
    rep = int(sys.argv[2]) if len(sys.argv) > 2 else 1
    src, exp = build(cyc, rep)
    sys.stdout.write(src)
    sys.stderr.write("expected output: %s\n" % exp)
