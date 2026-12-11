#!/usr/bin/env python3
"""Regression run (make check).  Every tests/*.cm must compile, run under SPIM
and print the integers on its 'Expected output:' line, both optimized and with
-O0.  Every tests/errors/*.cm must be rejected."""
import glob, os, re, subprocess, sys, tempfile

def run(cmd):
    return subprocess.run(cmd, capture_output=True, text=True, timeout=60)

def program_output(asm):
    out = run(['spim', '-file', asm]).stdout
    return out.split('exceptions.s\n', 1)[-1].split()

failures = 0
tmp = tempfile.mkdtemp()
asm = os.path.join(tmp, 'out.s')
for src in sorted(glob.glob('tests/*.cm')):
    header = re.search(r'Expected output:((?:\s+-?\d+\b)+)', open(src).read())
    want = header.group(1).split()
    for flags in ([], ['-O0']):
        r = run(['./minicompiler', src, asm, '-q'] + flags)
        got = program_output(asm) if r.returncode == 0 else ['COMPILE FAILED']
        ok = got == want
        failures += not ok
        print(f"{'PASS' if ok else 'FAIL'} {src} {' '.join(flags) or 'optimized'}: {' '.join(got)}")
for src in sorted(glob.glob('tests/errors/*.cm')):
    r = run(['./minicompiler', src, asm, '-q'])
    lines = (r.stdout + r.stderr).splitlines()
    why = [l.strip(' ║') for l in lines if re.search(r'error|codegen:', l, re.I)]
    ok = r.returncode != 0
    failures += not ok
    print(f"{'PASS' if ok else 'FAIL'} {src} rejected: {why[0] if why else '(no message)'}")
print(f"\n{failures} failure(s)")
sys.exit(1 if failures else 0)
