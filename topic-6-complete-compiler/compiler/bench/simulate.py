#!/usr/bin/env python3
"""Count the assembly instructions a generated program executes.

SPIM 8.0 reports no instruction count, so this interprets the instructions
codegen.c emits.  It counts lines of assembly: SPIM expands some of them (mul,
div, seq, ...) into several machine instructions, so real counts are higher.
It stops on any instruction it does not know."""
import re, sys

def simulate(path):
    code, labels, data, in_text = [], {}, set(), False
    for line in open(path):
        line = line.split('#')[0].strip()
        if line.startswith('.text'): in_text = True; continue
        if line.startswith('.data'): in_text = False; continue
        if not line: continue
        m = re.match(r'([\w.$]+):\s*(.*)', line)
        if m:
            if in_text: labels[m.group(1)] = len(code)
            else: data.add(m.group(1))
            continue
        if in_text and not line.startswith('.'):
            code.append(re.split(r'[\s,]+', line))
    base = {name: 1_000_000 + 4096 * i for i, name in enumerate(sorted(data))}
    reg = {'$zero': 0, '$sp': 900_000, '$ra': -1}
    mem, out, pc, count = {}, [], labels['main'], 0
    val = lambda x: reg.get(x, 0) if x[0] == '$' else int(x)
    wrap = lambda n: (n + 2**31) % 2**32 - 2**31
    def addr(x):
        m = re.match(r'(-?\d+)\((\$\w+)\)', x)
        return int(m.group(1)) + reg[m.group(2)] if m else base[x]
    binary = {'add': lambda a, b: a + b, 'addi': lambda a, b: a + b, 'addu': lambda a, b: a + b,
              'sub': lambda a, b: a - b, 'mul': lambda a, b: a * b, 'sll': lambda a, b: a << b,
              'and': lambda a, b: a & b, 'or': lambda a, b: a | b,
              'slt': lambda a, b: int(a < b), 'sgt': lambda a, b: int(a > b),
              'sle': lambda a, b: int(a <= b), 'sge': lambda a, b: int(a >= b),
              'seq': lambda a, b: int(a == b), 'sne': lambda a, b: int(a != b)}
    while True:
        op, *a = code[pc]; pc += 1; count += 1
        if op in binary: reg[a[0]] = wrap(binary[op](val(a[1]), val(a[2])))
        elif op == 'li': reg[a[0]] = int(a[1])
        elif op == 'la': reg[a[0]] = base[a[1]]
        elif op == 'move': reg[a[0]] = val(a[1])
        elif op == 'neg': reg[a[0]] = wrap(-val(a[1]))
        elif op == 'div':
            q = abs(val(a[1])) // abs(val(a[2]))
            reg[a[0]] = wrap(q if (val(a[1]) < 0) == (val(a[2]) < 0) else -q)
        elif op == 'lw': reg[a[0]] = mem.get(addr(a[1]), 0)
        elif op == 'sw': mem[addr(a[1])] = val(a[0])
        elif op == 'beq':
            if val(a[0]) == val(a[1]): pc = labels[a[2]]
        elif op == 'bne':
            if val(a[0]) != val(a[1]): pc = labels[a[2]]
        elif op == 'j': pc = labels[a[0]]
        elif op == 'jal': reg['$ra'] = pc; pc = labels[a[0]]
        elif op == 'jr':
            if reg[a[0]] < 0: break
            pc = reg[a[0]]
        elif op == 'syscall':
            if reg['$v0'] == 10: break
            if reg['$v0'] == 1: out.append(str(reg['$a0']))
        else:
            sys.exit(f'unknown instruction {op} in {path}')
    return out, count

if __name__ == '__main__':
    output, executed = simulate(sys.argv[1])
    print('output:', ' '.join(output))
    print('executed:', executed)
