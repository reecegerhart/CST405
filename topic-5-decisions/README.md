# Topic 5 — Compiling Control Flow: Decisions

**CST-405 Compiler Design · Grand Canyon University · Project 5**
**Team:** Reece Gerhart and Stylianos Regas

## 1. What this project is

This project extends the Topic 4 compiler (functions, arrays, `while`, `for`, `break`, relational operators, and the optimizer) with **decisions**:

- `if` and `if`/`else`, including nested `if` statements, with the dangling-else ambiguity resolved so that an `else` binds to the nearest `if`
- the logical (Boolean) operators `&&`, `||` and `!`
- `switch` with `case`, `default`, fall-through and `break` (the optional part of the assignment, which we implemented)
- two semantic checks for `switch`: at most one `default`, and no duplicate `case` values

```c
int f(int x) {
    int r;
    if (x > 0 && x < 10) r = 1; else r = 2;
    switch (x) {
        case 1:
        case 2: r = r + 10; break;     /* case 1 falls through into case 2 */
        default: r = 99;
    }
    return r;
}
int main() { print(f(2)); return 0; }  /* prints 11 */
```

The compiler still runs all six phases, and each new construct passes through every one of them:

```
source (.cm) → tokens → AST → checked AST → TAC → optimized TAC → MIPS (.s)
               Phase 1   2        3            4        5            6
```

The task split between the two of us is in [`Contributions.md`](Contributions.md). See also the [AST audit](AST_Audit.md) and the [MIPS vs ARM comparison](MIPS_vs_ARM.md).

## 2. Requirements and how to build

You need `gcc`, `make`, `flex`, `bison`, and SPIM (or QtSPIM) to run the generated assembly. On Windows, use WSL with Ubuntu.

```bash
cd compiler
make            # builds ./minicompiler
make test       # compiles every tests/*.cm and runs the result in SPIM
make clean      # removes everything make produced
bison -v parser.y   # writes parser.output; must report no conflicts
```

## 3. How to run it

```bash
./minicompiler tests/t5_04_switch.cm out.s        # full trace of all six phases
./minicompiler tests/t5_04_switch.cm out.s -q     # quiet: only errors and a summary
spim -file out.s                                  # run the generated MIPS
```

Each compile also writes `out.tac` (unoptimized) and `out.optimized.tac`. Reading the two side by side shows what the optimizer did.

## 4. The six phases in detail

Only the Topic 5 additions are described here. Everything else works as in Topic 4.

### Phase 1 — Lexical analysis (`scanner.l`)

The new tokens are the keywords `if`, `else`, `switch`, `case`, `default`, the operators `&&`, `||`, `!`, and `:`. Keywords sit above the identifier rule, so `if` comes back as `IF` and not as an `ID`, because when two rules match the same length the first one wins. `!=` still scans as `NE` and not as `!` followed by `=`, because flex always takes the longest match.

### Phase 2 — Syntax analysis and the AST (`parser.y`, `ast.c`, `ast.h`)

New grammar rules:

```
stmt          → ... | if_stmt | switch_stmt
if_stmt       → IF '(' expr ')' stmt                %prec LOWER_THAN_ELSE
              | IF '(' expr ')' stmt ELSE stmt
switch_stmt   → SWITCH '(' expr ')' '{' case_list '}'
case_list     → ε | case_list case_clause
case_clause   → CASE NUM ':' opt_stmt_list | DEFAULT ':' opt_stmt_list
opt_stmt_list → ε | stmt_list
expr          → ... | expr AND expr | expr OR expr | '!' expr   %prec NOT
```

**The dangling else.** In `if (a) if (b) s1; else s2;` the parser has read `if (b) s1` and sees `else`. It can either reduce the inner `if` (giving the `else` to the outer one) or shift the `else` (giving it to the inner one). Without the `%prec` marker, bison reports this as a shift/reduce conflict:

```
parser.y: warning: 1 shift/reduce conflict [-Wconflicts-sr]

State 137
   44 if_stmt: IF '(' expr ')' stmt •
   45        | IF '(' expr ')' stmt • ELSE stmt
    ELSE  shift, and go to state 142
    ELSE      [reduce using rule 44 (if_stmt)]
```

The fix does not change the grammar. The precedence table lists `%nonassoc LOWER_THAN_ELSE` before `%nonassoc ELSE`, which makes the `else` token rank higher than the `if`-without-`else` rule. Bison therefore shifts, so the `else` binds to the nearest `if`, as in C. With the marker in place, `bison -v parser.y` reports no conflicts, and `t5_02_dangling_else.cm` prints `2`. If the two lines were listed the other way round, the rule would outrank the `else`, bison would reduce, and the `else` would bind to the outer `if`.

**Precedence, loosest to tightest:** `||`, `&&`, `== !=`, `< > <= >=`, `+ -`, `* /`, unary `-` and `!`. `OR` is listed before `AND`, so `a || b && c` parses as `a || (b && c)`. `!` binds tightest, so `!x == y` parses as `(!x) == y`.

**New AST nodes.** `NODE_IF` holds `condition`, `then_stmt` and `else_stmt` (`NULL` when there is no `else`). `NODE_SWITCH` holds the controlling `expr` and `cases`, the head of a linked list of `NODE_CASE` clauses. Each clause holds `value`, `isDefault`, `body` (`NULL` for an empty body) and `next`. The logical operators reuse `NODE_BINOP` with the codes `'&'`, `'|'` and `'!'`. `!` is unary, so its right child is `NULL`, just like unary minus.

The case list is kept in **source order**: the parser appends each new clause at the tail. Fall-through runs into the next clause in the list, so a reversed list would fall into the wrong body. An empty body is what lets labels share code (`case 4: case 5: ...`).

### Phase 3 — Semantic analysis (`semantic.c`)

An `if` needs no new kind of rule. The analyzer checks the condition as an expression and each branch as a statement, so new structure just means new recursion. A condition can be any `int` expression, and non-zero means true.

A `switch` has two rules the grammar cannot express, because the parser sees one clause at a time:

- **at most one `default`**
- **no two `case` labels with the same value**

Each violation prints the line, what is wrong, where the first occurrence was, and how to fix it. It also counts the error, and checking continues so one run reports every problem. An `if` whose condition is built only from literals (`if (0)`, `if (2 > 1)`) gets a warning, since one branch can never run. `breakDepth` is raised around the clause bodies, so `break` is legal inside a `switch` and still an error outside any loop or switch. The two negative tests in `tests/errors/` show both errors:

```
SEMANTIC ERROR - Duplicate case value
  Location: Line 7
  Error: 'case 2:' appears more than once in this switch (first on line 6)
```

### Phase 4 — Three-address code (`tac.c`)

TAC has no `if` or `switch`, only labels and jumps. The function above becomes:

```
    t0 = x > 0
    t1 = x < 10
    t2 = t0 && t1            logical operators: one TAC instruction each
    IF_FALSE t2 GOTO L0      if:   false -> else branch
    r = 1
    GOTO L1                  skip the else
L0:
    r = 2
L1:
    DECL int __sw0           switch: the expression is evaluated ONCE
    __sw0 = x
    t2 = __sw0 == 1          dispatch section: one test per case
    IF_TRUE t2 GOTO L3
    t2 = __sw0 == 2
    IF_TRUE t2 GOTO L4
    GOTO L5                  no match: go to default (or the end)
L3:                          body section: bodies back to back,
L4:                          no jump between them = fall-through
    t2 = r + 10
    r = t2
    GOTO L2                  break
L5:
    r = 99
L2:
```

- **`if`**: `IF_FALSE` jumps to the `else` label. With no `else`, it jumps straight to the end and the extra `GOTO` is not emitted.
- **`switch`**: the controlling expression is copied into a hidden variable `__swN`, so a side effect in it (such as a call) runs once and not once per test. Each switch gets its own `N`, so nested switches never collide. The dispatch tests every `case` in order. `default` is remembered by identity, so it may appear anywhere in the list, not only last.
- **`break`** inside a switch reuses the break-label stack from Topic 4. The switch pushes its end label before generating the bodies and pops it afterwards, so a `break` in a switch inside a loop leaves only the switch (`t5_05`).

**Jump table versus compare chain.** We lower `switch` to a compare chain, which costs one test per case. A jump table indexes an array of addresses with the case value, so it costs O(1) no matter how many cases there are. A table only pays off when the case values are **dense**, though: `case 1`, `case 1000` would need a 1000-entry table that is mostly empty. It also needs a bounds check before the indexed jump, and a table in `.data`. For the few, small, sparse switches this language is used for, a chain is simpler and just as fast. Real compilers choose per switch, using a table for dense ranges and a chain (or a binary search) otherwise.

### Phase 5 — Optimization (`tac.c`)

Topic 5 adds one technique, **jump and label cleanup**: a `GOTO` to the very next line is removed, and so is any label that no jump names. Decisions leave many such labels behind once a constant branch is simplified, and every label makes the optimizer forget what it knows, so removing them lets constant propagation reach further.

| TAC instructions | Unoptimized | Optimized before | Optimized now |
|---|---|---|---|
| `t5_01_if` | 29 | 28 | 8 |
| `t5_02_dangling_else` | 17 | 12 | 8 |
| `t5_03_logical` | 35 | 18 | 14 |
| `t5_04_switch` | 78 | 72 | 46 |
| `t5_05_nested_switch` | 69 | 67 | 36 |
| `t5_06_logic_switch_edges` | 121 | 114 | 73 |

Every test program prints the same output with the old and new optimizer. These are code sizes, not executed instruction counts. The pass limit was raised from 20 to 100, because `t5_06` now takes 18 passes to reach its fixed point.

Otherwise the existing techniques carry over. Constant folding already handles `TAC_AND`, `TAC_OR` and `TAC_NOT`, so `print(!0 && 1)` is folded to `PRINT 1`. Constant propagation pushes a known `__swN` value into the dispatch tests, folds them, and branch simplification then turns an always-true `IF_TRUE` into a `GOTO` and drops an always-false one. In `t5_04`, `x = 2` is known, so the whole first dispatch collapses to `GOTO` the `case 2` body. In `t5_06`, every logical expression that `main` computes itself is folded to a literal `PRINT`.

### Phase 6 — MIPS code generation (`codegen.c`)

`if` and `switch` need no new MIPS code, because they are already labels, `j`, `beq` and `bne`. The logical operators are the trap: MIPS `and` and `or` are **bitwise**, so `2 and 1` is `0`, but `2 && 1` must be `1`. Each operand is therefore normalized to exactly 0 or 1 before the bitwise instruction:

```
sne  $v1, $t1, $zero      # normalize y to 0/1
sne  $t2, $t0, $zero      # normalize x to 0/1
and  $t2, $t2, $v1        # t0 = x && y
seq  $t3, $t0, $zero      # t3 = !x
```

The right operand is normalized into `$v1`, which the register cache never hands out. Taking a cache register here could evict one of the instruction's own operands. `t5_06` passes `2` and `1` through function parameters, which the optimizer cannot fold, and checks that `land(2, 1)` prints `1` and `lor(2, 1)` prints `1` (not `0` and `3`).

## 5. How the AST drives code generation

Every later phase walks the same tree. For decisions, the shape of the tree is the control flow: an `IF` node's three children become the three regions between its labels, and a `SWITCH` node's clause list becomes the dispatch section followed by the bodies, in list order. Precedence is already resolved in the tree, so `x > 0 && x < 10` arrives as `BINOP && (BINOP > ..., BINOP < ...)`, and the TAC generator emits the two comparisons before the `&&` without re-parsing anything.

```
source:     if (x > 0 && x < 10) r = 1; else r = 2;
AST:        IF( BINOP(&&, BINOP(>, x, 0), BINOP(<, x, 10)), ASSIGN(r,1), ASSIGN(r,2) )
TAC:        t0 = x > 0 ; t1 = x < 10 ; t2 = t0 && t1 ; IF_FALSE t2 GOTO L0 ; ...
MIPS:       sgt ; slt ; sne ; sne ; and ; beq $t, $zero, L0 ; ...
```

## 6. Project structure

| File | Purpose |
|---|---|
| `compiler/scanner.l` | Flex rules that produce tokens |
| `compiler/parser.y` | Bison grammar, precedence table, and the actions that build the AST |
| `compiler/ast.c`, `ast.h` | AST node types, constructors, and `printAST` |
| `compiler/symtab.c`, `symtab.h` | Storage map: variable name to stack offset |
| `compiler/semantic.c`, `semantic.h` | Scopes, `break` placement, and the `switch` checks |
| `compiler/tac.c`, `tac.h` | TAC generation, temporary allocation, and the optimizer |
| `compiler/codegen.c`, `codegen.h` | Register cache, frame layout, and MIPS instruction selection |
| `compiler/main.c` | Driver that runs the six phases |
| `compiler/trace.h` | Verbose versus quiet (`-q`) output |
| `compiler/Makefile` | `make`, `make test`, `make clean` |
| `compiler/tests/` | Regression programs `t3_*`, `t4_*`, `t5_*` |
| `compiler/tests/errors/` | Programs that must be rejected (not run by `make test`) |
| `Contributions.md` | Per-member task breakdown |

## 7. Testing

`make test` compiles and runs every program in `tests/`. Each file states its expected output in its first line. All earlier `t3_*` and `t4_*` programs still pass.

| Test | What it checks | Expected output |
|---|---|---|
| `t5_01_if.cm` | `if` and `if`/`else` | `1 20 99` |
| `t5_02_dangling_else.cm` | `else` binds to the nearest `if` | `2` |
| `t5_03_logical.cm` | `&&`, `\|\|`, `!` on comparisons, and in an `if` condition | `1 0 1 1 0 1 111` |
| `t5_04_switch.cm` | dispatch, `default`, grouped labels, `return` inside a case | `20 0 45 30 99` |
| `t5_05_nested_switch.cm` | nested switches; `break` in a switch inside a loop leaves only the switch | `200 7` |
| `t5_06_logic_switch_edges.cm` (ours) | operands that are not 0/1 (the bitwise trap, through parameters so the optimizer cannot fold them), precedence of `!`/`&&`/`\|\|`, `default` first, fall-through, no match with no `default`, nested `if`/`else if` | `1 1 0 1 1 3 2 5 1 9 1 1 0 1` |
| `t5_07_dangling_nesting.cm` (ours) | all four `a`/`b` combinations of `if (a) if (b) X else Y`, and `if` nested three deep | `1 0 2 0 0 0 7 6 5 4 3 2 1 0` |
| `errors/e5_01_duplicate_case.cm` (ours) | duplicate `case 2` | rejected, error on line 7 |
| `errors/e5_02_two_defaults.cm` (ours) | two `default` clauses | rejected, error on line 7 |

## 8. Updates since the last submission

> **[Fill in before submitting.]** List each piece of instructor feedback from Project 4 and the change that addressed it.

## 9. Team contributions

| Member | Files and responsibilities |
|---|---|
| **Reece Gerhart** | `if`/`else` through the whole compiler, with the dangling-else resolution; the `switch` front end (scanner, grammar, AST) and its semantic checks |
| **Stylianos Regas** | Shared declarations (`ast.h`, tokens, precedence); the logical operators `&&`, `\|\|`, `!` through the whole compiler; `switch` lowering in `tac.c`; jump and label cleanup, the constant-`if` warning, `t5_07`, `t5_08`, the AST audit and the MIPS vs ARM comparison |

The full task breakdown is in [`Contributions.md`](Contributions.md).

Each member also recorded an individual video that explains the code, outlines their assigned tasks, and demonstrates the compiler running.

| Member | Video |
|---|---|
| Reece Gerhart | https://www.youtube.com/watch?v=bHaZVspApX4 |
| Stylianos Regas | https://mygcuedu6961-my.sharepoint.com/:v:/g/personal/sregas_my_gcu_edu/IQBPjS5qp4enQKb6NGh-P5d1Ade_3HD-Jg-acp4ct3Dpkho?e=LcL8oL |

## 10. Known limitations

- **`&&` and `||` do not short-circuit.** Both operands are always evaluated, then normalized and combined. This is a deliberate simplification and a known difference from C: `x != 0 && 10 / x > 1` still divides when `x` is 0, and a call in the right operand always runs.
- **`case` labels are non-negative integer literals.** Negative numbers and named constants are not accepted as labels.
- **`switch` is always a compare chain**, never a jump table (see Phase 4).
- **Hidden switch variables are named `__swN`.** A program that declares its own variable with exactly that name would clash with it.
- **`int` is the only type.** There is no separate Boolean type: conditions are integers, and every comparison and logical operator yields exactly 0 or 1.
