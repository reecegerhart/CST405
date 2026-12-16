# Mini Compiler: C-like language to MIPS

**CST-405 Compiler Design · Grand Canyon University · Project 6**
**Team:** Reece Gerhart and Stylianos Regas

## 1. What it does

It compiles a small C-like language into MIPS assembly that runs in SPIM. The language has `int` variables and arrays, functions with up to four parameters, `if`/`else`, `switch`, `while`, `for`, `break`, arithmetic, relational and logical operators, and `print`.

## 2. Requirements

Linux, or Windows with WSL. Tested with:

| Tool | Version |
|---|---|
| Ubuntu | 24.04.1 LTS |
| gcc | 13.3.0 |
| flex | 2.6.4 |
| bison | 3.8.2 |
| GNU Make | 4.3 |
| SPIM | 8.0 |
| Python (only for `make check` and `make bench`) | 3.12.3 |

```bash
sudo apt update && sudo apt install -y build-essential flex bison spim python3
```

## 3. Build and run

From the `topic-6-complete-compiler/compiler` folder:

```bash
make                                    # build ./minicompiler
./minicompiler program.cm out.s -q      # compile
spim -file out.s                        # run
```

| Option | Effect |
|---|---|
| `-q` | Print only warnings, errors and the summary. Without it, every phase is traced |
| `-O0` | Skip the optimizer |

Each compile also writes `out.tac` and `out.optimized.tac`.

| Command | Effect |
|---|---|
| `make test` | Compile and run every program in `tests/` |
| `make check` | Same, with pass/fail, at both optimization levels, plus the error tests |
| `make bench` | Compilation-time and execution measurements |
| `make clean` | Remove build output |

## 4. Worked example

`tests/t5_08_pick.cm`:

```c
int pick(int a, int b) {
    int r;
    if (a > 0 && b > 0) r = a + b; else r = 0;
    return r;
}
int main() { print(pick(2, 3)); return 0; }
```

```bash
./minicompiler tests/t5_08_pick.cm out.s -q
spim -file out.s
```

SPIM prints its banner and then:

```text
5
```

## 5. Grammar (BNF)

`ε` means empty. `NUM` is a non-negative integer literal and `ID` is a letter or `_` followed by letters, digits or `_`. Comments are `//` and `/* */`.

```bnf
program          ::= decl_or_func_list
decl_or_func_list::= decl_or_func | decl_or_func_list decl_or_func
decl_or_func     ::= func_def | decl
func_def         ::= "int" ID "(" params ")" block | "int" ID "(" ")" block
params           ::= param_list
param_list       ::= param | param_list "," param
param            ::= "int" ID | "int" ID "[" "]"
block            ::= "{" stmt_list "}" | "{" "}"
stmt_list        ::= stmt | stmt_list stmt
stmt             ::= decl | assign | print_stmt | return_stmt | while_stmt | for_stmt
                   | break_stmt | if_stmt | switch_stmt | block | func_call ";"
decl             ::= "int" ID ";" | "int" ID "[" NUM "]" ";"
assign           ::= ID "=" expr ";" | ID "[" expr "]" "=" expr ";"
print_stmt       ::= "print" "(" expr ")" ";"
return_stmt      ::= "return" expr ";" | "return" ";"
break_stmt       ::= "break" ";"
if_stmt          ::= "if" "(" expr ")" stmt | "if" "(" expr ")" stmt "else" stmt
while_stmt       ::= "while" "(" expr ")" stmt
for_stmt         ::= "for" "(" for_init ";" for_cond ";" for_update ")" stmt
for_init         ::= ε | ID "=" expr | ID "[" expr "]" "=" expr
for_cond         ::= ε | expr
for_update       ::= ε | ID "=" expr | ID "[" expr "]" "=" expr
switch_stmt      ::= "switch" "(" expr ")" "{" case_list "}"
case_list        ::= ε | case_list case_clause
case_clause      ::= "case" NUM ":" opt_stmt_list | "default" ":" opt_stmt_list
opt_stmt_list    ::= ε | stmt_list
expr             ::= NUM | ID | ID "[" expr "]" | func_call | "(" expr ")"
                   | "-" expr | "!" expr
                   | expr ("+" | "-" | "*" | "/") expr
                   | expr ("<" | ">" | "<=" | ">=" | "==" | "!=") expr
                   | expr ("&&" | "||") expr
func_call        ::= ID "(" args ")" | ID "(" ")"
args             ::= arg_list
arg_list         ::= expr | arg_list "," expr
```

Precedence, loosest to tightest: `||`, `&&`, `== !=`, `< > <= >=`, `+ -`, `* /`, unary `-` and `!`. An `else` binds to the nearest `if`.

## 6. The six phases

| Phase | File | What it does |
|---|---|---|
| 1. Lexical analysis | `scanner.l` | Characters to tokens. Unknown characters are reported with a line number and stop compilation |
| 2. Syntax analysis and AST | `parser.y`, `ast.c` | Checks the grammar and builds the tree |
| 3. Semantic analysis | `semantic.c` | Declarations, scopes, argument counts, `break` placement, `switch` labels, constant-condition warnings |
| 4. Intermediate code | `tac.c` | Tree to three-address code. Shadowed names become `x.1` |
| 5. Optimization | `tac.c` | Algebraic simplification, constant folding, constant and copy propagation, dead code, unreachable code, branch simplification, jump and label cleanup, repeated until nothing changes |
| 6. Code generation | `codegen.c`, `symtab.c` | Three-address code to MIPS, with ten registers used as a cache |

`main.c` runs the phases in order.

## 7. Errors

| Kind | Test file | Message |
|---|---|---|
| Lexical | `tests/errors/t6_e1_lexical_bad_char.cm` | `Lexical Error at line 4: unknown character '@'` |
| Syntax | `tests/errors/t2_05_errors_syntax.cm` | `Syntax Error at line 8: syntax error, unexpected ID` |
| Semantic | `tests/errors/t2_04_errors_undeclared.cm` | `SEMANTIC ERROR - Undeclared Variable` |

A missing `;` is reported on the following line, because the parser only notices when it reads the next token.

## 8. Test results

`make check` passes with 0 failures: every program in `tests/` at both optimization levels, and every program in `tests/errors/` is rejected. The Topic 1 lexer is a separate program, and its 11 tests pass too. The full output is in [`test-results.txt`](test-results.txt).

## 9. Performance

**Hardware:** Intel Core i7-13620H (16 threads), 7.6 GiB available to WSL2, Linux kernel 6.6.87.2. Reproduce with `make bench`.

### Compilation time

The compiler's own per-phase timer, with `-q`, on generated programs of identical small functions. Median of 5 runs in milliseconds, with min to max for the total.

| Phase | 9 lines | 73 lines | 721 lines |
|---|---|---|---|
| Lexing and parsing | 0.03 (0.02 to 0.11) | 0.09 (0.06 to 0.11) | 0.39 (0.36 to 0.41) |
| Semantic analysis | 0.03 (0.03 to 0.07) | 0.06 (0.04 to 0.19) | 0.10 (0.09 to 0.10) |
| Intermediate code | 0.13 (0.10 to 0.46) | 0.21 (0.19 to 0.23) | 0.74 (0.70 to 0.78) |
| Optimization | 0.07 (0.05 to 0.13) | 0.27 (0.22 to 0.30) | 4.68 (4.60 to 4.93) |
| Code generation | 0.08 (0.06 to 0.11) | 0.24 (0.23 to 0.27) | 1.10 (1.06 to 1.29) |
| **Total** | **0.39** (0.29 to 0.82) | **0.87** (0.75 to 1.06) | **7.13** (6.88 to 7.28) |

Building the tree happens during parsing, so it has no separate row.

**Optimization grows fastest and is super-linear:** from 73 to 721 lines (9.9 times) it takes 17 times longer, while the other phases grow by less than 10 times. The dead code and label checks each rescan the instruction list, so their cost grows with the square of its length. Times under 1 ms are close to the timer's noise.

### Execution

**Method:** assembly instructions executed, optimized against `-O0` of the same compiler. SPIM 8.0 does not report instruction counts, so [`bench/simulate.py`](compiler/bench/simulate.py) interprets the generated assembly, and its output is checked against SPIM's. It counts assembly lines; SPIM expands some of them into several machine instructions, so real counts are higher. Each count was repeated 3 times with a spread of 0, because the programs take no input.

| Benchmark | Shape | `-O0` | Optimized | Fewer |
|---|---|---|---|---|
| `bench/straight.cm` | Straight-line | 61 | 42 | 31.1% |
| `bench/hotloop.cm` | Nested loops | 8927 | 8027 | 10.1% |
| `bench/calls.cm` | Recursive calls | 45390 | 45390 | 0.0% |

Straight-line code gains most because every value is a known constant. Loops gain less because the optimizer forgets what it knows at each label. The recursive benchmark gains nothing: its cost is the calls, and there is no inlining.

## 10. Known limitations

| Limit | Why | To lift it |
|---|---|---|
| `&&` and `||` do not short-circuit | Both sides are computed, then combined | Lower them to conditional jumps |
| No array bounds checks | The index is not known at compile time and no run-time check is emitted | Emit a compare and branch before each access |
| At most 4 parameters | Only `$a0` to `$a3` are used | Pass the rest on the stack |
| Using an array as a number is not rejected (`s = a;` reads the first element) | Semantic analysis does not check whether a name is an array in every context | Record each name's kind and check each use |
| At most 128 variables in a function and 7 nested blocks inside a function; at 129 variables the message wrongly says "already declared" | Fixed-size tables | Grow the tables dynamically and fix the message |
| Large integer literals wrap silently (`3000000000` prints `-1294967296`) | The scanner uses `atoi` without a range check | Check the range in the scanner |
| A missing `main` is not reported by the compiler | No check for it | Add one in semantic analysis |
| A function that ends without `return` gives an unpredictable value | No path check | Report it, or return 0 |
| Division by zero is only reported by SPIM, and the program continues | No run-time check | Test the divisor before `div` |
| `case` labels cannot be negative, and `int x = 1;` is not allowed | The grammar does not include them | Add the grammar rules |
| Call-heavy programs are not sped up | No inlining | Inline small functions |

## 11. Build from a clean checkout by someone outside the team

> **[Fill in before submitting.]** Who followed this README, on what machine, and what they had to guess.

## 12. Updates since the last submission

> **[Fill in before submitting.]** List each piece of instructor feedback from Project 5 and the change that addressed it.

## 13. Team contributions

The task split is in [`Contributions.md`](Contributions.md).

| Member | Responsibilities |
|---|---|
| **Reece Gerhart** | Front end: lexical error handling, syntax error messages, semantic warning, AST printer; the grammar, usage and limitations sections of this README |
| **Stylianos Regas** | Back end: shadowing, temporary and register fixes, optimizer, `-O0`; the regression run, benchmarks and performance section |

| Member | Video |
|---|---|
| Reece Gerhart | https://youtu.be/tWxtMKvP2y8 |
| Stylianos Regas | https://mygcuedu6961-my.sharepoint.com/:v:/r/personal/sregas_my_gcu_edu/Documents/Videos/Clipchamp/Video%20Project%2016/Exports/Project6Complete.mp4?d=wd682a1acd08d48739bfc127bd4009994&csf=1&web=1&e=ZVKLCp |
