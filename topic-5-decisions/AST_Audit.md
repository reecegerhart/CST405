# AST audit

For each program: the source, the AST printed by our parser (phase 2 of the trace), and what was checked against the source.

The audit found one defect in the tree **printer** (not the tree): the first statement of every list was indented too far. It is fixed in `ast.c`.

## t5_02_dangling_else.cm

```c
/* Expected output: 2
 * THE test for dangling-else. With `else` bound to the INNER if (correct),
 * y=0 fails the inner test and prints 2.  If your parser binds it to the
 * OUTER if, nothing prints at all. */
int main() {
    int x; int y;
    x = 1; y = 0;
    if (x > 0) if (y > 0) print(1); else print(2);
    return 0;
}
```

```text
FUNC_DEF: main
  BODY:
    BLOCK
      DECL: int x
      DECL: int y
      ASSIGN: x
        VALUE:
          NUM: 1
      ASSIGN: y
        VALUE:
          NUM: 0
      IF
        CONDITION:
          BINOP: >
            VAR: x
            NUM: 0
        THEN:
          IF
            CONDITION:
              BINOP: >
                VAR: y
                NUM: 0
            THEN:
              PRINT
                NUM: 1
            ELSE:
              PRINT
                NUM: 2
      RETURN
        NUM: 0
```

Checked:

- The `else` hangs off the **inner** `IF`: `ELSE` is indented under the second `IF`, not the first.
- Both conditions are `>` nodes with a variable and a number.
- Neither `IF` has braces, so there is no `BLOCK` node.

## t5_03_logical.cm

```c
/* Expected output: 1  0  1  1  0  1  111 */
int main() {
    int x; int y;
    x = 5; y = 0;
    print(x > 0 && x < 10);
    print(x > 0 && y > 0);
    print(x > 0 || y > 0);
    print(!y);
    print(!x);
    print(!(x < 0));
    if (x > 3 && !y) { print(111); } else { print(222); }
    return 0;
}
```

```text
FUNC_DEF: main
  BODY:
    BLOCK
      DECL: int x
      DECL: int y
      ASSIGN: x
        VALUE:
          NUM: 5
      ASSIGN: y
        VALUE:
          NUM: 0
      PRINT
        BINOP: &&
          BINOP: >
            VAR: x
            NUM: 0
          BINOP: <
            VAR: x
            NUM: 10
      PRINT
        BINOP: &&
          BINOP: >
            VAR: x
            NUM: 0
          BINOP: >
            VAR: y
            NUM: 0
      PRINT
        BINOP: ||
          BINOP: >
            VAR: x
            NUM: 0
          BINOP: >
            VAR: y
            NUM: 0
      PRINT
        BINOP: !
          VAR: y
      PRINT
        BINOP: !
          VAR: x
      PRINT
        BINOP: !
          BINOP: <
            VAR: x
            NUM: 0
      IF
        CONDITION:
          BINOP: &&
            BINOP: >
              VAR: x
              NUM: 3
            BINOP: !
              VAR: y
        THEN:
          BLOCK
            PRINT
              NUM: 111
        ELSE:
          BLOCK
            PRINT
              NUM: 222
      RETURN
        NUM: 0
```

Checked:

- `&&` and `||` sit above the comparisons, so comparisons bind tighter.
- `!` has one child.
- `!(x < 0)` has the comparison under the `!`, so the parentheses were honored.
- The final `IF` has `&&` at the top, with `>` and `!` below it.

## t5_05_nested_switch.cm

```c
/* Expected output: 200  7 */
int main() {
    int outer; int inner; int i;
    outer = 2; inner = 10;
    switch (outer) {
        case 1:
            switch (inner) { case 10: print(100); break; default: print(0); break; }
            break;
        case 2:
            switch (inner) { case 10: print(200); break; default: print(0); break; }
            break;
        default: print(0); break;
    }
    /* A break inside a switch must leave the SWITCH, not the enclosing loop. */
    i = 0;
    for (i = 0; i < 3; i = i + 1) {
        switch (i) { case 0: break; default: break; }
    }
    print(i + 4);   /* the loop ran to completion: i = 3, so 7 */
    return 0;
}
```

```text
FUNC_DEF: main
  BODY:
    BLOCK
      DECL: int outer
      DECL: int inner
      DECL: int i
      ASSIGN: outer
        VALUE:
          NUM: 2
      ASSIGN: inner
        VALUE:
          NUM: 10
      SWITCH
        EXPR:
          VAR: outer
        CASE 1:
          SWITCH
            EXPR:
              VAR: inner
            CASE 10:
              PRINT
                NUM: 100
              BREAK
            DEFAULT:
              PRINT
                NUM: 0
              BREAK
          BREAK
        CASE 2:
          SWITCH
            EXPR:
              VAR: inner
            CASE 10:
              PRINT
                NUM: 200
              BREAK
            DEFAULT:
              PRINT
                NUM: 0
              BREAK
          BREAK
        DEFAULT:
          PRINT
            NUM: 0
          BREAK
      ASSIGN: i
        VALUE:
          NUM: 0
      FOR
        INIT:
          ASSIGN: i
            VALUE:
              NUM: 0
        CONDITION:
          BINOP: <
            VAR: i
            NUM: 3
        UPDATE:
          ASSIGN: i
            VALUE:
              BINOP: +
                VAR: i
                NUM: 1
        BODY:
          BLOCK
            SWITCH
              EXPR:
                VAR: i
              CASE 0:
                BREAK
              DEFAULT:
                BREAK
      PRINT
        BINOP: +
          VAR: i
          NUM: 4
      RETURN
        NUM: 0
```

Checked:

- Each inner `SWITCH` is inside its outer `CASE`.
- Clauses appear in source order: 1, 2, default.
- Each `BREAK` sits in the clause body that wrote it.
- The `SWITCH` inside the `FOR` is inside the loop body.
- `print(i + 4)` is after the loop, not in it.
