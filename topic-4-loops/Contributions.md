# Contributions

Topic 5: Compiling Decisions

The starter code has **28 `TODO (Topic 5)` markers** across 7 files. This file lists every one of them, says what has to be written there, and says who writes it. (Line numbers are from the starter code and will shift as we edit. Find them again with `grep -rn "TODO (Topic 5)" compiler`.)

The work is split by **feature** rather than by pipeline stage, so each of us goes through the whole compiler:

* **Reece** owns `if` / `else` (with the dangling-else resolution) and the **front end of `switch`**.
* **Stylianos** owns the logical operators `&&`, `||`, `!` and the **back end of `switch`**. He also does Step 0 below.

| | Reece | Stylianos |
|---|---|---|
| TODO markers | 13 | 15 |
| Hardest piece | `switch` grammar (ordered case list) and its semantic checks | `switch` lowering (dispatch + fall-through) and MIPS normalization |

Stylianos's count is higher because 9 of his markers are declaration-only (Step 0). Reece's markers are individually larger.

---

## Step 0: shared declarations (Stylianos, first)

Both features touch the same declaration lines, so Stylianos does all declaration-only TODOs in one small commit and pushes it. **Reece branches from that commit.** This avoids both of us editing the token and precedence lines of `parser.y` at the same time. These are the `ast.h` TODOs and the first four `parser.y` TODOs in the tables below. Nothing is implemented in this step; it only makes the names exist so both halves compile.

---

## TODO checklist by file

### `ast.h`: all Stylianos (Step 0)

| # | Where | What to do | Owner |
|---|---|---|---|
| 1 | enum `NodeType` | Add `NODE_IF`, `NODE_SWITCH`, `NODE_CASE` | Stylianos |
| 2 | union, before `while_stmt` | Add `if_stmt` with `condition`, `then_stmt`, `else_stmt` (`else_stmt` is `NULL` when there was no `else`) | Stylianos |
| 3 | union, after `array_index` | Add `switch_stmt` with `expr` and `cases` (head of the clause list) | Stylianos |
| 4 | union, after `switch_stmt` | Add `case_clause` with `value`, `isDefault`, `body` (may be `NULL`), and `next` | Stylianos |
| 5 | constructor declarations | Declare `createIf(condition, thenStmt, elseStmt)`, `createSwitch(expr, cases)`, `createCase(value, isDefault, body)` | Stylianos |

### `scanner.l`

| # | Where | What to do | Owner |
|---|---|---|---|
| 1 | after `"return"` | Return `IF` and `ELSE` for the `if` and `else` keywords (one line each, above the identifier rule) | Reece |
| 2 | after `"for"` | Return `SWITCH`, `CASE` and `DEFAULT` for the switch keywords | Reece |
| 3 | after the number rule | Return `AND` for `&&` and `OR` for `\|\|`. Think about longest match | Stylianos |
| 4 | after `">"` | Return `'!'`. Make sure `!=` still scans as `NE` | Stylianos |
| 5 | after `";"` | Return `':'` (needed for `case 3:` and `default:`) | Reece |

### `parser.y`

| # | Where | What to do | Owner |
|---|---|---|---|
| 1 | `%token` list | Declare `IF ELSE SWITCH CASE DEFAULT AND OR` (Step 0) | Stylianos |
| 2 | `%type` list | Declare `if_stmt switch_stmt case_list case_clause opt_stmt_list` (Step 0) | Stylianos |
| 3 | precedence table | Add `%nonassoc LOWER_THAN_ELSE`, `%nonassoc ELSE`, `%left OR`, `%left AND`, in that order (Step 0). Whoever of us is asked in the video must be able to explain why the order matters | Stylianos |
| 4 | after `%right UMINUS` | Add `%right NOT` (Step 0) | Stylianos |
| 5 | `stmt` alternatives | Add `if_stmt` and `switch_stmt` as alternatives | Reece |
| 6 | above `break_stmt` | Write the switch grammar: `switch_stmt`, `case_list` (empty or `case_list case_clause`, **appending to the tail** to keep source order), `case_clause` (`CASE NUM ':' opt_stmt_list` and `DEFAULT ':' opt_stmt_list`), and `opt_stmt_list` (empty gives `NULL`, or `stmt_list`) | Reece |
| 7 | after `return_stmt` | Write `if_stmt` with both forms. The no-`else` form gets `%prec LOWER_THAN_ELSE` and passes `NULL` as the else branch. Build it once without `%prec` first and keep the bison conflict report for the write-up | Reece |
| 8 | `expr` rules, before `'(' expr ')'` | Add `expr AND expr` (`'&'`), `expr OR expr` (`'\|'`), and `'!' expr %prec NOT` (`'!'` with a `NULL` right operand, like unary minus) | Stylianos |

### `ast.c`: all Reece

| # | Where | What to do | Owner |
|---|---|---|---|
| 1 | before `createWhile` | `createIf`: allocate `NODE_IF`, store condition, then-branch and else-branch, set `lineno = yylineno` | Reece |
| 2 | before `createBreak` | `createSwitch` and `createCase`: allocate the nodes, and a new case always starts with `next = NULL` | Reece |
| 3 | `printAST`, before `NODE_WHILE` | Print `NODE_IF`: label it, then condition, then-branch and, if present, else-branch, each one level deeper | Reece |
| 4 | `printAST`, before `NODE_BREAK` | Print `NODE_SWITCH` and `NODE_CASE`, walking the clause list via `->next`, with `default` labeled clearly | Reece |

### `semantic.c`: all Reece

| # | Where | What to do | Owner |
|---|---|---|---|
| 1 | before `NODE_WHILE` | `NODE_IF`: check the condition as an expression, then check the then-branch and, if not `NULL`, the else-branch | Reece |
| 2 | before `NODE_BREAK` | `NODE_SWITCH`: check the controlling expression, then walk the clauses. Report a **second `default`** and a **duplicate case value** (line number, what is wrong, how to fix it, `semInfo.errorCount++`, keep checking). Put `breakDepth++` / `breakDepth--` around the clause bodies | Reece |

### `tac.c`

| # | Where | What to do | Owner |
|---|---|---|---|
| 1 | binary-op switch, after `'u'` | Map the op codes `'&'`, `'\|'`, `'!'` to `TAC_AND`, `TAC_OR`, `TAC_NOT` | Stylianos |
| 2 | before `NODE_WHILE` | Lower `NODE_IF` with `newLabel()`: `IF_FALSE t GOTO Lelse`, then-branch, `GOTO Lend`, `Lelse:`, else-branch, `Lend:`. With no `else`, jump straight to `Lend` | Reece |
| 3 | before `NODE_BREAK` | Lower `NODE_SWITCH`: evaluate the controlling expression **once** into a hidden `__swN`, emit one compare-and-jump per case, jump to `default` (or `Lend`), then emit the bodies in order with **no jump between them** (that is fall-through). Push `Lend` on the break-label stack before the bodies and pop it after | Stylianos |

### `codegen.c`: all Stylianos

| # | Where | What to do | Owner |
|---|---|---|---|
| 1 | before `TAC_ASSIGN` | Logical operators. MIPS `and`/`or` are bitwise, so normalize each operand first (`sne $t, $operand, $zero`), then apply `and` / `or`. `!x` is `seq $d, $x, $zero` | Stylianos |

### Other files (`main.c`, `symtab.c`, `symtab.h`, `semantic.h`, `tac.h`, `codegen.h`, `trace.h`)

No TODO markers other than the banner comment at the top. Nothing to write.

---

## Summary by person

**Reece Gerhart (13):**

| File | TODOs | Work |
|---|---|---|
| `scanner.l` | 1, 2, 5 | `if`/`else`, `switch`/`case`/`default`, `':'` |
| `parser.y` | 5, 6, 7 | `stmt` alternatives, switch grammar, `if` grammar with `%prec` |
| `ast.c` | 1, 2, 3, 4 | `createIf`, `createSwitch`, `createCase`, and printing for all three |
| `semantic.c` | 1, 2 | `if` checking, `switch` checks (one default, no duplicates, `breakDepth`) |
| `tac.c` | 2 | `if` lowering |

**Done when** `t5_01_if` prints `1 20 99`, `t5_02_dangling_else` prints `2`, and the AST for `t5_04` and `t5_05` prints and passes semantic analysis.

**Stylianos Regas (15):**

| File | TODOs | Work |
|---|---|---|
| `ast.h` | 1, 2, 3, 4, 5 | All node kinds, union members and constructor declarations (Step 0) |
| `parser.y` | 1, 2, 3, 4, 8 | Tokens, types, precedence (Step 0), and the three logical `expr` rules |
| `scanner.l` | 3, 4 | `&&`, `\|\|`, `!` |
| `tac.c` | 1, 3 | Logical op mapping and `switch` lowering |
| `codegen.c` | 1 | Operand normalization for `&&`, `\|\|`, `!` |

**Done when** `t5_03_logical` prints `1 0 1 1 0 1 111`, `t5_04_switch` prints `20 0 45 30 99` and `t5_05_nested_switch` prints `200 7` (once Reece's front end is merged).

**Extra work (not a TODO marker), Stylianos:** confirm that the existing `NODE_BINOP` checking in `semantic.c` handles a unary `'!'` with a `NULL` right child, and fix it if it does not.

---

## Interface (do not rename)

| Node kind | Union member | Fields | Constructor |
|---|---|---|---|
| `NODE_IF` | `data.if_stmt` | `condition`, `then_stmt`, `else_stmt` | `createIf(condition, thenStmt, elseStmt)` |
| `NODE_SWITCH` | `data.switch_stmt` | `expr`, `cases` | `createSwitch(expr, cases)` |
| `NODE_CASE` | `data.case_clause` | `value`, `isDefault`, `body`, `next` | `createCase(value, isDefault, body)` |

Logical operators reuse `NODE_BINOP` with these codes in `binop.op`:

| Source | `&&` | `\|\|` | `!` |
|---|---|---|---|
| `op` code | `'&'` | `'\|'` | `'!'` |

`!` is unary: the operand is the left child and the right child is `NULL`, like unary minus (`'u'`).

Language design decisions agreed for this topic:

* **`else` binds to the nearest `if`**, resolved by precedence (`%prec LOWER_THAN_ELSE`). `bison -v parser.y` must report no conflicts.
* **`else_stmt` is `NULL` when there is no `else`.**
* **A condition is any expression.** Non-zero is true. `&&`, `||`, `!` and comparisons all yield exactly `1` or `0`.
* **`&&` and `||` do not short-circuit.** Both operands are normalized to 0 or 1 and then combined bitwise. Mention this in the write-up as a known difference from C.
* **Precedence, loosest to tightest:** `||`, `&&`, `== !=`, `< > <= >=`, `+ -`, `* /`, unary `- !`.
* **`case` labels are non-negative integer constants (`NUM`).** A case body may be empty, which is how `case 4: case 5:` groups labels.
* **Cases are a linked list in source order**, because fall-through depends on that order.
* **`break` leaves the innermost enclosing loop or switch.**
* **Semantic rules for `switch`:** at most one `default`, and no duplicate case values.

---

## Shared

* **Branches:** Stylianos pushes Step 0 to `StyliBranchTopic5` first. Reece creates his branch from that commit. After that, merge `main` into your branch often. The files we both edit are `parser.y`, `scanner.l` and `tac.c`, so keep each edit to the lines for your own feature.
* **Order of work:** Step 0 (Stylianos), then `if`/`else` and `switch` front end (Reece) in parallel with logical operators and `switch` lowering (Stylianos), then merge and run everything together. Until the parser is merged, Stylianos can test `switch` lowering with a hand-built AST, as in Topic 4.
* **Testing:** `make test` must pass all five `t5_*` tests plus every earlier `t3_*` and `t4_*` test. `bison -v parser.y` must report no conflicts.
* **Videos:** Each of us records our own video covering how the code works, our tasks from this file, the language design choices above, and a live run.
* **Write-up notes:**
  * `else` binds to the nearest `if` by precedence, with the conflict report shown before and after `%prec`.
  * `&&` and `||` do not short-circuit, and why the bitwise normalization is needed at all.
  * `switch` is lowered as a dispatch section plus a body section, so fall-through needs no extra code, and `break` reuses the label stack from loops.
  * Jump table versus compare chain trade-off (the assignment asks for this; Stylianos writes it).
  * The semantic checks (one `default`, no duplicate case values) are rules a grammar cannot express.