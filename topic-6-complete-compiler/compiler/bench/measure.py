#!/usr/bin/env python3
"""Compilation-time and execution measurements (make bench)."""
import os, re, statistics, subprocess, sys, tempfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from simulate import simulate

RUNS = 5
tmp = tempfile.mkdtemp()
asm = os.path.join(tmp, 'out.s')

def compile_(src, *flags):
    r = subprocess.run(['./minicompiler', src, asm, '-q', *flags],
                       capture_output=True, text=True, timeout=600)
    if r.returncode:
        sys.exit(f'{src}: compile failed\n{r.stdout[-600:]}{r.stderr[-600:]}')
    return r.stdout

def generate(functions):
    """A program of `functions` small functions: a loop, a branch, arithmetic."""
    path = os.path.join(tmp, f'gen{functions}.cm')
    with open(path, 'w') as f:
        for n in range(functions):
            f.write(f'int f{n}(int a) {{\n    int i; int s;\n    s = 0;\n'
                    f'    for (i = 0; i < a; i = i + 1) {{\n'
                    f'        if (i > 2 && i < 9) s = s + i * 2; else s = s + 1;\n'
                    f'    }}\n    return s + {n};\n}}\n')
        f.write('int main() { print(f0(10)); return 0; }\n')
    return path

print('COMPILATION TIME (ms), median of %d runs [min-max]' % RUNS)
for size in (1, 9, 90):
    src = generate(size)
    runs = []
    for _ in range(RUNS):
        text = compile_(src)
        runs.append({m[0].strip(): float(m[1]) for m in
                     re.findall(r'^\s+((?:\d\. .+?|TOTAL))\s+([\d.]+) ms', text, re.M)})
    lines = len(open(src).read().splitlines())
    print(f'\n{size} function(s) + main, {lines} lines')
    for phase in runs[0]:
        v = [r[phase] for r in runs]
        print(f'  {phase:32} {statistics.median(v):9.2f}  [{min(v):.2f}-{max(v):.2f}]')

print('\nEXECUTED ASSEMBLY INSTRUCTIONS, 3 runs each')
here = os.path.dirname(os.path.abspath(__file__))
for name in ('straight', 'hotloop', 'calls'):
    result = {}
    for flag in ('-O0', None):
        counts = set()
        for _ in range(3):
            compile_(f'{here}/{name}.cm', *([flag] if flag else []))
            out, n = simulate(asm)
            counts.add(n)
        spim = subprocess.run(['spim', '-file', asm], capture_output=True, text=True).stdout
        assert spim.split('exceptions.s\n', 1)[-1].split() == out, 'simulator disagrees with SPIM'
        result[flag] = (counts, out)
    before, after = max(result['-O0'][0]), max(result[None][0])
    print(f'  {name:9} -O0 {before:6}  optimized {after:6}  '
          f'{100 * (before - after) / before:5.1f}% fewer  '
          f'spread {len(result["-O0"][0]) - 1}/{len(result[None][0]) - 1}  '
          f'output {" ".join(result[None][1])}')
