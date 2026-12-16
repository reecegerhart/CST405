#!/usr/bin/env python3
"""bench/measure.py - Topic 6 Activity 1 harness  (run from the project root: make bench)

  compile time per phase   parsed from the compiler's own report (CPU time, ms)
  code size                TAC before/after optimization, MIPS instructions in the .s
  work done                instructions executed under SPIM, -O0 vs optimized
  spread                   min / median / max over N recorded runs (after warm-up)
  growth + Amdahl          1x / 3x / 10x straight-line body; log-log exponent per phase

SPIM's executed-instruction count is NOT assumed: pass the flag that makes your SPIM
print it and a regex whose group(1) is the count, e.g.
    python3 bench/measure.py --spim-flags="-keepstats" --count-regex="(\\d+) instructions"
Without them that column is reported as n/a.  Every optimized and -O0 run is also
checked against an expected output computed independently in Python.
"""
import argparse, csv, math, os, platform, re, shutil, statistics as st, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import gen_straight

PHASES = ["Lexical+syntax", "AST construction", "Semantic", "TAC", "Optimization", "MIPS codegen"]


# ---------------------------------------------------------------- expected outputs
def expect_matmul(n=20):
    A = [[i + j for j in range(n)] for i in range(n)]
    B = [[i - j for j in range(n)] for i in range(n)]
    C = [[sum(A[i][k] * B[k][j] for k in range(n)) for j in range(n)] for i in range(n)]
    return [C[0][0], C[n - 1][n - 1], sum(map(sum, C))]

def fib(n): return n if n < 2 else fib(n - 1) + fib(n - 2)


# ---------------------------------------------------------------- running things
def compile_one(a, src, out_s, opt):
    cmd = [a.compiler, src, out_s, "-q"] + ([] if opt else ["-O0"])
    p = subprocess.run(cmd, capture_output=True, text=True, timeout=a.timeout)
    if p.returncode != 0:
        raise RuntimeError("compile failed (%s):\n%s%s" % (" ".join(cmd), p.stdout[-800:], p.stderr[-800:]))
    t, r = p.stdout, {}
    m = re.search(r"TAC instructions\s*:\s*(\d+)\s*->\s*(\d+)", t)
    r["tac_before"], r["tac_after"] = (int(m.group(1)), int(m.group(2))) if m else (None, None)
    for key, pat in (("spills", r"Register spills[^:]*:\s*(\d+)"), ("reloads", r"Register reloads[^:]*:\s*(\d+)")):
        m = re.search(pat, t); r[key] = int(m.group(1)) if m else None
    ph = re.findall(r"^\s+(\d)\.\s.*?\s([\d.]+) ms\s*$", t, re.M)
    for d, v in ph: r["ph%d" % (int(d) - 1)] = float(v)
    m = re.search(r"^\s+TOTAL\s+([\d.]+) ms", t, re.M)
    r["total"] = float(m.group(1)) if m else None
    if len(ph) != 6 or r["total"] is None or r["tac_before"] is None:
        raise RuntimeError("could not parse compiler report; first 600 chars:\n" + t[:600])
    r["mips_static"] = count_mips(out_s)
    return r

def count_mips(path):
    """Instructions in .text as written (a pseudo-instruction counts once)."""
    n, text = 0, True
    for line in open(path):
        line = line.split("#")[0].strip()
        line = re.sub(r"^[\w$.]+:\s*", "", line)
        if not line: continue
        if line.startswith("."):
            if line.startswith(".text"): text = True
            elif line.startswith(".data"): text = False
            continue
        if text: n += 1
    return n

def run_spim(a, s_path):
    p = subprocess.run([a.spim, "-file", s_path] + a.spim_flags.split(), capture_output=True, text=True, timeout=a.timeout)
    raw = p.stdout + "\n" + p.stderr
    # SPIM 8.0 prints its banner on stdout ("... January 8, 2010"), so keep only lines that are
    # entirely an integer: that is exactly what print() emits, one per line.
    nums = [int(l.strip()) for l in p.stdout.splitlines() if re.fullmatch(r"\s*-?\d+\s*", l)]
    cnt = None
    if a.count_regex:
        m = re.search(a.count_regex, raw)
        if m: cnt = int(m.group(1).replace(",", ""))
    return nums, cnt

def stats(xs):
    xs = [x for x in xs if x is not None]
    if not xs: return None
    return min(xs), st.median(xs), max(xs)

def fmt(xs, nd=3):
    s = stats(xs)
    if s is None: return "n/a"
    if s[0] == s[2]: return ("%d" % s[0]) if float(s[0]).is_integer() else "%.*f" % (nd, s[0])
    return "%.*f (%.*f-%.*f)" % (nd, s[1], nd, s[0], nd, s[2])


# ---------------------------------------------------------------- machine
def machine():
    cpu = platform.processor()
    try:
        for l in open("/proc/cpuinfo"):
            if l.startswith("model name"): cpu = l.split(":", 1)[1].strip(); break
    except OSError:
        try: cpu = subprocess.check_output(["sysctl", "-n", "machdep.cpu.brand_string"], text=True).strip()
        except Exception: pass
    try: ram = "%.1f GB" % (os.sysconf("SC_PAGE_SIZE") * os.sysconf("SC_PHYS_PAGES") / 2**30)
    except Exception: ram = "unknown"
    try: gcc = subprocess.check_output(["gcc", "--version"], text=True).splitlines()[0]
    except Exception: gcc = "unknown"
    return ["OS: " + platform.platform(), "CPU: %s (%s logical cores)" % (cpu, os.cpu_count()), "RAM: " + ram,
            "Compiler built with: " + gcc + "  (Makefile CFLAGS: -g -Wall, i.e. no -O)"]


# ---------------------------------------------------------------- main
def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--compiler", default=os.path.join(ROOT, "minicompiler"))
    ap.add_argument("--spim", default="spim")
    ap.add_argument("--spim-flags", default="")
    ap.add_argument("--count-regex", default=None)
    ap.add_argument("--runs", type=int, default=3)
    ap.add_argument("--warmup", type=int, default=1)
    ap.add_argument("--timeout", type=int, default=600)
    ap.add_argument("--b1-cycles", type=int, default=100)
    ap.add_argument("--b1-repeat", type=int, default=40)
    ap.add_argument("--scale-cycles", type=int, default=100, help="1x size of the growth series")
    ap.add_argument("--factors", default="1,3,10")
    a = ap.parse_args()
    gen = os.path.join(HERE, "gen"); os.makedirs(gen, exist_ok=True)
    md = ["# Performance section - raw measurements", ""] + ["- " + l for l in machine()]
    md += ["- Runs: %d recorded after %d warm-up; times are the compiler's own CPU-time clock()" % (a.runs, a.warmup),
           "- spim: %s | count flags: %r | count regex: %r" % (shutil.which(a.spim) or "NOT FOUND", a.spim_flags, a.count_regex), ""]

    b1_src, b1_exp = gen_straight.build(a.b1_cycles, a.b1_repeat)
    p1 = os.path.join(gen, "bench1_straight.c"); open(p1, "w").write(b1_src)
    benches = [("B1 straight-line", p1, b1_exp),
               ("B2 nested loop", os.path.join(HERE, "bench2_matmul.c"), expect_matmul()),
               ("B3 recursion", os.path.join(HERE, "bench3_fib.c"), [fib(18)])]

    # ---------------- table 1: size + work + phases, 3 benchmarks x {-O0, optimized}
    rows, profile, csvrows, problems = [], {}, [], []
    for name, src, exp in benches:
        for opt in (False, True):
            tag = "opt" if opt else "O0"
            s = os.path.join(gen, "%s_%s.s" % (os.path.basename(src)[:-2], tag))
            recs = []
            for i in range(a.warmup + a.runs):
                r = compile_one(a, src, s, opt)
                out, cnt = run_spim(a, s)
                r["executed"] = cnt
                if out != exp: problems.append("%s %s: output %s != expected %s" % (name, tag, out, exp))
                if i >= a.warmup: recs.append(r)
            profile[(name, tag)] = recs
            g = lambda k: [x[k] for x in recs]
            rows.append((name, tag, g("tac_before"), g("tac_after"), g("mips_static"), g("executed"), g("spills"), g("reloads"), g("total")))
            for x in recs: csvrows.append([name, tag] + [x.get(k) for k in ("tac_before", "tac_after", "mips_static", "executed", "spills", "reloads", "total")] + [x["ph%d" % j] for j in range(6)])
    md += ["## Table 1 - code size, work done, compile time (median, and min-max when the runs differ)", "",
           "| Benchmark | Build | TAC before | TAC after | MIPS static | SPIM executed | Spills | Reloads | Compile total (ms) |",
           "|---|---|---|---|---|---|---|---|---|"]
    for r in rows: md.append("| %s | %s | %s |" % (r[0], "-O0" if r[1] == "O0" else "optimized", " | ".join(fmt(x, 3) for x in r[2:])))
    md += ["", "Correctness: " + ("all runs (both builds) printed the independently computed expected output." if not problems else "**MISMATCH**"), ""]
    md += ["- " + p for p in problems]
    for name, _, _ in benches:
        e, o = profile[(name, "O0")], profile[(name, "opt")]
        ce, co = stats([x["executed"] for x in e]), stats([x["executed"] for x in o])
        if ce and co: md.append("- %s: executed %d -> %d (%.1f%% fewer)" % (name, ce[1], co[1], 100 * (ce[1] - co[1]) / ce[1]))
        if co and co[1] < 100000: md.append("  - WARNING: only %d executed instructions; the activity asks for six figures" % co[1])
    md += ["", "## Table 2 - compile time per phase, optimized build (ms, median; min-max if runs differ)", "",
           "| Benchmark | " + " | ".join(PHASES) + " |", "|---|" + "---|" * 6]
    for name, _, _ in benches:
        recs = profile[(name, "opt")]
        md.append("| %s | %s |" % (name, " | ".join(fmt([x["ph%d" % j] for x in recs]) for j in range(6))))
    md += ["", "Phases under ~0.1 ms are within timer/noise range; do not read growth into them.", ""]

    # ---------------- growth series
    fac = [int(f) for f in a.factors.split(",")]
    series = []
    md += ["## Table 3 - growth: straight-line body at %s x (no driver loop; compile only)" % "/".join(map(str, fac)), "",
           "| Factor | Statements | TAC before | " + " | ".join(PHASES) + " | TOTAL |", "|---|---|---|" + "---|" * 7]
    for f in fac:
        cyc = a.scale_cycles * f
        src, _ = gen_straight.build(cyc, 1)
        p = os.path.join(gen, "scale_%dx.c" % f); open(p, "w").write(src)
        recs = []
        for i in range(a.warmup + a.runs):
            try: r = compile_one(a, p, os.path.join(gen, "scale_%dx.s" % f), True)
            except Exception as ex:
                md.append("| %dx | %d | FAILED: %s |" % (f, cyc * 9, str(ex).splitlines()[0][:80])); r = None; break
            if i >= a.warmup: recs.append(r)
        if recs:
            series.append((f, cyc * 9, recs))
            md.append("| %dx | %d | %s | %s | %s |" % (f, cyc * 9, fmt([x["tac_before"] for x in recs]),
                      " | ".join(fmt([x["ph%d" % j] for x in recs]) for j in range(6)), fmt([x["total"] for x in recs])))
    if len(series) >= 2:
        (f0, n0, r0), (f1, n1, r1) = series[0], series[-1]
        md += ["", "Growth exponent k in time ~ size^k between %dx and %dx (k~1 linear, k>1.3 worth investigating):" % (f0, f1), ""]
        names = PHASES + ["TOTAL"]
        best = None
        for j in range(7):
            key = "ph%d" % j if j < 6 else "total"
            t0, t1 = st.median(x[key] for x in r0), st.median(x[key] for x in r1)
            if t0 > 0 and t1 > 0:
                k = math.log(t1 / t0) / math.log(n1 / n0)
                flag = "  (t0 under 0.1 ms: unreliable)" if t0 < 0.1 else ""
                md.append("- %s: %.3f -> %.3f ms, k = %.2f%s" % (names[j], t0, t1, k, flag))
                if j < 6 and t0 >= 0.1 and (best is None or k > best[1]): best = (names[j], k)
            else: md.append("- %s: below timer resolution" % names[j])
        if best: md.append("\nFastest-growing reliable phase: **%s** (k = %.2f)." % best)
        try:
            import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
            for j in range(7):
                key = "ph%d" % j if j < 6 else "total"
                ys = [st.median(x[key] for x in s[2]) for s in series]
                if min(ys) > 0: plt.loglog([s[1] for s in series], ys, "o-", label=names[j])
            plt.xlabel("source statements"); plt.ylabel("ms (median)"); plt.legend(fontsize=7); plt.grid(True, which="both", alpha=.3)
            plt.savefig(os.path.join(HERE, "growth.png"), dpi=150); md.append("\nPlot written to bench/growth.png")
        except Exception as ex: md.append("\n(no plot: %s)" % ex)

    # ---------------- Amdahl
    md += ["", "## Amdahl's law: max overall speedup if one phase cost nothing = 1 / (1 - f), f = phase share of total", ""]
    profs = [(n, profile[(n, "opt")]) for n, _, _ in benches]
    if series: profs.append(("growth series, largest (%dx)" % series[-1][0], series[-1][2]))
    for n, recs in profs:
        tot = st.median(x["total"] for x in recs)
        sh = sorted(((st.median(x["ph%d" % j] for x in recs) / tot, PHASES[j]) for j in range(6)), reverse=True)
        f, ph = sh[0]
        md.append("- %s: biggest share = **%s** at %.1f%% of %.3f ms -> ceiling %.2fx; next: %s %.1f%% -> %.2fx"
                  % (n, ph, 100 * f, tot, 1 / (1 - f) if f < 1 else float("inf"), sh[1][1], 100 * sh[1][0], 1 / (1 - sh[1][0])))
    md += ["", "Note: phase 1 also contains AST construction (the parser actions build the tree), and phases 4-5 include the .tac file writes.", ""]

    text = "\n".join(md)
    open(os.path.join(HERE, "results.md"), "w").write(text)
    with open(os.path.join(HERE, "results.csv"), "w", newline="") as fh:
        w = csv.writer(fh); w.writerow(["bench", "build", "tac_before", "tac_after", "mips_static", "executed", "spills", "reloads", "total_ms"] + ["phase%d_ms" % j for j in range(6)]); w.writerows(csvrows)
    print(text)

if __name__ == "__main__":
    main()
