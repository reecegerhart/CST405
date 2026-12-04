# Contributions

Topic 5: Compiling Decisions

This time the work is split by **feature**, not by pipeline stage. Topic 4 gave one person the whole front end and the other the whole back end, which meant one of us never touched the parser and the other never touched TAC or MIPS. Here each of us takes a feature all the way through the compiler, and each of us also gets one of the two hard parts of the assignment.

* **Reece** owns `if` / `else` (including the dangling-else resolution) and the **front end of `switch`**.
* **Stylianos** owns the logical operators `&&`, `||`, `!` and the **back end of `switch`**.
* The AST is still the handoff. Stylianos writes the shared declarations first (Step 0 below), so we never edit the same lines at the same time.

The assignment asks for `if`/`else` with the dangling-else resolved, the Boolean operators with operand normalization, and `switch` with `case`, `default`, fall-through and `break` (optional but recommended). We are doing all of it.

---

## Step 0: Shared declarations (Stylianos, first, before anything else)

Both features touch the same declaration lines in `ast.h`, `parser.y` and `scanner.l`. To avoid merge conflicts, Stylianos does all of the declaration-only work in one small commit and pushes it. Reece branches from that commit.

* `ast.h`: add `NODE_IF`, `NODE_SWITCH`, `NODE_CASE` to the enum, add the `if_stmt`, `switch_stmt` and `case_clause` union members, and declare `createIf`, `createSwitch` and `createCase`.
* `parser.y`: declare the tokens `IF ELSE SWITCH CASE DEFAULT AND OR`, the `%type <node>` line for `if_stmt switch_stmt case_list case_clause opt_stmt_list`, and the four precedence lines (`LOWER_THAN_ELSE`, `ELSE`, `OR`, `AND`) plus `%right NOT`.
* `scanner.l`: add all the new keyword, operator and `':'` rules.

Nothing is implemented yet in this step. It only makes the names exist, so both halves can compile and be written at the same time.

---

## Interface (do not rename)

| Node kind | Union member | Fields | Constructor |
|---|---|---|---|
| `NODE_IF` | `data.if_stmt` | `condition`, `then_stmt`, `else_stmt` | `createIf(condition, thenStmt, elseStmt)` |
| `NODE_SWITCH` | `data.switch_stmt` | `expr`, `cases` | `createSwitch(expr, cases)` |
| `NODE_CASE` | `data.case_clause` | `value`, `isDefault`, `body`, `next` | `createCase(value, isDefault, body)` |

Logical operators reuse `NODE_BINOP` with these one-character codes in `binop.op`:

| Source | `&&` | `\|\|` | `!` |
|---|---|---|---|
| `op` code | `'&'` | `'\|'` | `'!'` |

`!` is unary: the operand is the left child and the right child is `NULL`, exactly like unary minus (`'u'`).

Language design decisions agreed for this topic:

* **`else` binds to the nearest `if`.** It is resolved by precedence (`%prec LOWER_THAN_ELSE`), not by rewriting the grammar. `bison -v parser.y` must report no conflicts.
* **`else_stmt` is `NULL` when the source had no `else`.**
* **A condition is any expression.** Non-zero is true. There is no boolean type, and `&&`, `||`, `!` and comparisons all yield exactly `1` or `0`.
* **`&&` and `||` evaluate both operands (no short-circuiting).** Both operands are normalized to 0 or 1 and then combined with a bitwise instruction. This follows the codegen guidance and is a deliberate simplification. It goes in the write-up as a known difference from C.
* **Precedence, loosest to tightest:** `||`, `&&`, `== !=`, `< > <= >=`, `+ -`, `* /`, unary `- !`.
* **`case` labels are non-negative integer constants (`NUM`).** A case body may be empty, which is how `case 4: case 5:` groups labels.
* **Cases are a linked list in source order.** Fall-through depends on that order, so the parser appends to the tail.
* **`break` leaves the innermost enclosing loop or switch.** A `break` inside a switch leaves the switch, not the enclosing loop (`t5_05`).
* **Semantic rules for `switch`:** at most one `default`, and no two cases with the same constant value.

---

## Reece Gerhart

### `if` / `else` and the Dangling-Else Problem, End to End

**`scanner.l`**

* Return `IF` and `ELSE` for the keywords, above the identifier rule.

**`parser.y`**

* Add `if_stmt` as an alternative in `stmt`.
* `if_stmt: IF '(' expr ')' stmt %prec LOWER_THAN_ELSE` builds `createIf($3, $5, NULL)`.
* `if_stmt: IF '(' expr ')' stmt ELSE stmt` builds `createIf($3, $5, $7)`.
* Build it once **without** the `%prec` marker and read the conflict report in `parser.output`. Include that report in the write-up, since it is the lesson of this part. Then add the marker and confirm that bison reports no conflicts.
* Be ready to explain why `LOWER_THAN_ELSE` must be listed before `ELSE`.

**`ast.c`**

* `createIf`: allocate a `NODE_IF`, store the three children, and set `lineno = yylineno`.
* `printAST` for `NODE_IF`: label it, then print the condition, the then-branch and, if present, the else-branch, each indented one level deeper.

**`semantic.c`**

* `NODE_IF`: check the condition as an expression, then check both branches as statements. Check the `else` only when it is not `NULL`. Report errors with `node->lineno`.

**`tac.c`**

* Lower `NODE_IF` using `newLabel()`:

  ```
      t = <condition>
      IF_FALSE t GOTO Lelse
      <then branch>
      GOTO Lend
  Lelse:
      <else branch>
      Lend:
  ```

  With no `else`, jump straight to `Lend` and skip the extra `GOTO`.
* Free the condition temp once the branch has been emitted. The existing loop lowering is the worked example.

### Front End of `switch`

**`scanner.l`**

* Return `SWITCH`, `CASE` and `DEFAULT`, and return `':'`.

**`parser.y`**

* Add `switch_stmt` as an alternative in `stmt`.
* `switch_stmt: SWITCH '(' expr ')' '{' case_list '}'` builds `createSwitch($3, $6)`.
* `case_list`: empty, or `case_list case_clause`. **Append to the tail** so the list stays in source order. Do not prepend.
* `case_clause: CASE NUM ':' opt_stmt_list` and `DEFAULT ':' opt_stmt_list` build `createCase(...)`.
* `opt_stmt_list`: empty (`NULL`) or `stmt_list`.

**`ast.c`**

* `createSwitch` and `createCase`. A new case always starts with `next = NULL`, and the parser links the clauses together.
* `printAST` for `NODE_SWITCH` and `NODE_CASE`. Walk the clause list through `->next`, and label `default` clearly.

**`semantic.c`**

* `NODE_SWITCH`: check the controlling expression, then walk the clauses.
* Error on a second `default`, and error on a duplicate case value. Each error gets the line number, what is wrong, and how to fix it, increments `semInfo.errorCount`, and checking continues.
* Wrap the clause bodies in `breakDepth++` / `breakDepth--`, so `break` is legal inside a `switch` and illegal outside any loop or switch.
* Write two small negative tests (duplicate case, two defaults) to show the errors work. These are extra and not part of `make test`.

**Done when** `make test` passes `t5_01_if` (`1 20 99`), `t5_02_dangling_else` (`2`), and the AST for `t5_04_switch.cm` and `t5_05_nested_switch.cm` prints correctly and passes semantic analysis.

---

## Stylianos Regas

### Step 0: Shared Declarations

Everything listed in Step 0 above, including the whole `ast.h` interface. This comes first so Reece can start.

### Logical Operators `&&`, `||`, `!`, End to End

**`scanner.l`**

* Return `AND` for `&&`, `OR` for `||`, and `'!'`. Check longest match: `!` must not steal the `!` of `!=`, and the existing `NE` rule must still win for `!=`.

**`parser.y`**

* Add the three `expr` alternatives: `expr AND expr` builds `createBinOp('&', ...)`, `expr OR expr` builds `createBinOp('|', ...)`, and `'!' expr %prec NOT` builds `createBinOp('!', $2, NULL)`.
* Check that `!x == y` parses as `(!x) == y`, and that `a || b && c` parses as `a || (b && c)`. Be ready to explain why `OR` is declared before `AND`.

**`semantic.c`**

* Confirm that the existing `NODE_BINOP` checking already visits both operands for the new codes, and that a unary `'!'` with a `NULL` right child does not crash it. Fix it if it does.

**`tac.c`**

* Map the op codes `'&'`, `'|'` and `'!'` to `TAC_AND`, `TAC_OR` and `TAC_NOT`. For `!`, only `arg1` is used, like `TAC_NEG`.
* The optimizer already folds these opcodes (`TAC_AND`, `TAC_OR`, `TAC_NOT` in the constant-folding code). Confirm with a test that `print(!0 && 1)` folds to a constant.

**`codegen.c`**

* The trap: MIPS `and` and `or` are **bitwise**, so `2 && 1` would give `0` instead of `1`.
* `&&` and `||`: first normalize each operand with `sne $t, $operand, $zero`, then apply `and` or `or`.
* `!x`: `seq $d, $x, $zero`.
* Normalize into scratch registers without clobbering a cached operand, and follow the register-cache rules already used by the arithmetic and relational cases.

### Back End of `switch`

**`tac.c`**

* Lower `NODE_SWITCH` as a **dispatch section** followed by a **body section**:

  ```
      DECL __swN ; __swN = <controlling expr>      (evaluated ONCE)
      t = __swN == c0 ; IF_FALSE t -> next ; GOTO Lbody0
      ... one test per case ...
      GOTO Ldefault        (or Lend when there is no default)
  Lbody0:  <body of case 0>     (no jump at the end)
  Lbody1:  <body of case 1>     (control falls into the next body = fall-through)
  Lend:
  ```

* Evaluate the controlling expression exactly once, into a hidden variable, so a side effect in it cannot run once per test. Give each switch a unique `__swN` so nested switches do not collide.
* Push `Lend` on the break-label stack **before** generating the bodies and pop it afterwards. `break` then already works, because it jumps to the top of the stack. This is also what makes a `break` inside a switch inside a loop leave only the switch (`t5_05`).
* The `default` clause may appear anywhere in the list (not only last), so the dispatch must jump to its label by clause identity and not by position.
* A `return` inside a case body (`t5_04`'s `grade`) needs no special handling, but check it produces no unreachable-code problems in the optimizer.

**Testing and the benchmark**

* Compare `out.tac` and `out.optimized.tac` for `t5_03`, `t5_04` and `t5_05`, and note what the optimizer removed.
* Write up the **jump table versus compare chain** trade-off the assignment asks for: when a table wins (dense case values), and why a chain is fine here (few, sparse cases, and a table needs bounds checking and range analysis).

**Done when** `make test` passes `t5_03_logical` (`1 0 1 1 0 1 111`), `t5_04_switch` (`20 0 45 30 99`) and `t5_05_nested_switch` (`200 7`).

---

## Why this split is balanced

| | Reece | Stylianos |
|---|---|---|
| Easy, mostly mechanical | `if` scanner, parser, AST, semantic | logical-operator scanner, parser, semantic |
| Real problem to reason about | dangling-else conflict report and `%prec` | MIPS bitwise-versus-logical normalization |
| Hardest piece | `switch` grammar with an ordered linked list, plus the duplicate/default checks | `switch` lowering with fall-through, a `default` anywhere, and nested break labels |
| Back-end exposure | `if` lowering in `tac.c` | `tac.c` and `codegen.c` |
| Front-end exposure | scanner, parser, AST, semantic | scanner, parser, semantic |

Reece has more files to touch and Stylianos has the harder single algorithm, and Stylianos also does the shared Step 0 work. If one half runs long, the natural trade is for Reece to take over the `switch` negative tests and Stylianos to take over the AST printers, but we should agree on that before starting, not after.

---

## Shared

* **Interface agreement:** The node kinds, field names and op codes are listed at the top of this file and are added to `ast.h` in Step 0. Nobody renames them without telling the other person.
* **Branches:** Stylianos pushes Step 0 to `StyliBranchTopic5` first. Reece creates his branch from that commit, so the two of us are not both adding tokens to the same lines of `parser.y`. After that, merge `main` into your branch often. The conflict-prone files are `parser.y`, `scanner.l` and `tac.c`, so keep edits to the lines for your own feature.
* **Order of work:**
  1. Step 0 (Stylianos).
  2. `if` / `else` front end and `if` lowering (Reece), and logical operators (Stylianos), in parallel.
  3. `switch` front end (Reece) and `switch` lowering (Stylianos), in parallel, using hand-built ASTs for testing until the parser is merged, as in Topic 4.
  4. Merge, then run everything together.
* **Testing:** `make test` must pass all five `t5_*` tests plus every earlier `t3_*` and `t4_*` test. `bison -v parser.y` must report **no conflicts**, and `t5_02_dangling_else.cm` must print `2`.
* **Videos:** Each of us records our own video covering how the code works, the tasks we did (from this file), the language design choices above, and a live run.
* **Write-up notes:**
  * `else` binds to the nearest `if` by precedence, with the conflict report shown before and after `%prec`.
  * `&&` and `||` do not short-circuit (both operands are normalized and then combined bitwise), and why the normalization is needed at all.
  * `switch` is lowered as a dispatch section plus a body section, so fall-through needs no extra code, and `break` is the same label-stack mechanism already used for loops.
  * The jump table versus compare chain trade-off.
  * The semantic checks (one `default`, no duplicate case values) are rules a grammar cannot express, which is why semantic analysis exists.
