# Performance section - raw measurements

- OS: Linux-6.18.58.1-microsoft-standard-WSL2-x86_64-with-glibc2.39
- CPU: 13th Gen Intel(R) Core(TM) i7-1360P (16 logical cores)
- RAM: 15.4 GB
- Compiler built with: gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0  (Makefile CFLAGS: -g -Wall, i.e. no -O)
- Runs: 3 recorded after 1 warm-up; times are the compiler's own CPU-time clock()
- spim: /usr/bin/spim | count flags: '' | count regex: None

## Table 1 - code size, work done, compile time (median, and min-max when the runs differ)

| Benchmark | Build | TAC before | TAC after | MIPS static | SPIM executed | Spills | Reloads | Compile total (ms) |
|---|---|---|---|---|---|---|---|---|
| B1 straight-line | -O0 | 3228 | 3228 | 4580 | n/a | 17 | 10 | 68.856 (66.461-69.163) |
| B1 straight-line | optimized | 3228 | 3227 | 4181 | n/a | 16 | 10 | 137.645 (133.290-143.365) |
| B2 nested loop | -O0 | 101 | 101 | 209 | n/a | 43 | 34 | 5.555 (4.619-7.927) |
| B2 nested loop | optimized | 101 | 95 | 202 | n/a | 39 | 30 | 6.210 (5.768-6.662) |
| B3 recursion | -O0 | 23 | 23 | 57 | n/a | 2 | 0 | 2.441 (1.927-3.992) |
| B3 recursion | optimized | 23 | 23 | 57 | n/a | 2 | 0 | 3.428 (1.689-3.837) |

Correctness: all runs (both builds) printed the independently computed expected output.


## Table 2 - compile time per phase, optimized build (ms, median; min-max if runs differ)

| Benchmark | Lexical+syntax | AST construction | Semantic | TAC | Optimization | MIPS codegen |
|---|---|---|---|---|---|---|
| B1 straight-line | 1.544 (0.804-2.235) | 0.000 (0.000-0.001) | 1.805 (1.676-3.804) | 19.039 (16.901-20.395) | 79.946 (74.126-80.331) | 36.971 (35.764-38.906) |
| B2 nested loop | 0.163 (0.159-0.314) | 0.000 (0.000-0.001) | 0.045 (0.043-0.083) | 0.644 (0.453-1.190) | 1.286 (1.207-1.404) | 3.709 (3.664-4.255) |
| B3 recursion | 0.170 (0.161-0.465) | 0.000 (0.000-0.005) | 0.033 (0.023-0.065) | 0.651 (0.291-0.827) | 0.857 (0.298-1.659) | 0.914 (0.900-1.611) |

Phases under ~0.1 ms are within timer/noise range; do not read growth into them.

## Table 3 - growth: straight-line body at 1/3/10 x (no driver loop; compile only)

| Factor | Statements | TAC before | Lexical+syntax | AST construction | Semantic | TAC | Optimization | MIPS codegen | TOTAL |
|---|---|---|---|---|---|---|---|---|---|
| 1x | 900 | 3219 | 2.536 (1.993-2.556) | 0.001 (0.000-0.001) | 4.053 (2.809-4.140) | 18.379 (13.398-22.337) | 24.368 (21.434-29.439) | 9.436 (7.624-11.563) | 55.938 (54.140-66.020) |
| 3x | 2700 | FAILED: compile failed (/mnt/c/users/gerha/OneDrive - Grand Canyon University/college/cs |
| 10x | 9000 | FAILED: compile failed (/mnt/c/users/gerha/OneDrive - Grand Canyon University/college/cs |

## Amdahl's law: max overall speedup if one phase cost nothing = 1 / (1 - f), f = phase share of total

- B1 straight-line: biggest share = **Optimization** at 58.1% of 137.645 ms -> ceiling 2.39x; next: MIPS codegen 26.9% -> 1.37x
- B2 nested loop: biggest share = **MIPS codegen** at 59.7% of 6.210 ms -> ceiling 2.48x; next: Optimization 20.7% -> 1.26x
- B3 recursion: biggest share = **MIPS codegen** at 26.7% of 3.428 ms -> ceiling 1.36x; next: Optimization 25.0% -> 1.33x
- growth series, largest (1x): biggest share = **Optimization** at 43.6% of 55.938 ms -> ceiling 1.77x; next: TAC 32.9% -> 1.49x

Note: phase 1 also contains AST construction (the parser actions build the tree), and phases 4-5 include the .tac file writes.
