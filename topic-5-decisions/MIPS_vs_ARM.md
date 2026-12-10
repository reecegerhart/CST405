# MIPS vs ARM code generation

One function, compiled by our compiler to MIPS and translated **by hand** to 32-bit ARM (AAPCS). The ARM listing has not been assembled or run.

```c
int pick(int a, int b) {
    int r;
    if (a > 0 && b > 0) r = a + b; else r = 0;
    return r;
}
```

## MIPS (generated, comment-only lines removed): 32 instructions

```asm
fn_pick:
    addi $sp, $sp, -32        # build activation record
    sw   $ra, 28($sp)        # save return address
    sw   $a0, 0($sp)        # parameter a
    sw   $a1, 4($sp)        # parameter b
    lw   $t0, 0($sp)        # a
    li   $t1, 0
    sgt  $t2, $t0, $t1       # t0 = a sgt 0
    lw   $t3, 4($sp)        # b
    sgt  $t4, $t3, $t1       # t1 = b sgt 0
    sne  $v1, $t4, $zero      # normalize t1 to 0/1
    sne  $t5, $t2, $zero       # normalize t0 to 0/1
    and  $t5, $t5, $v1        # t2 = t0 && t1
    sw   $t2, 12($sp)        # t0
    sw   $t4, 16($sp)        # t1
    sw   $t5, 20($sp)        # t2
    beq  $t5, $zero, L0
    lw   $t0, 0($sp)        # a
    lw   $t1, 4($sp)        # b
    add  $t2, $t0, $t1       # t2 = a add b
    move $t3, $t2            # r = t2
    sw   $t2, 20($sp)        # t2
    sw   $t3, 8($sp)        # r
    j    L1
L0:
    li   $t0, 0
    move $t1, $t0            # r = 0
    sw   $t1, 8($sp)        # r
L1:
    lw   $t0, 8($sp)        # r
    move $v0, $t0            # return r
    j    fn_pick__epilogue
fn_pick__epilogue:
    lw   $ra, 28($sp)        # restore return address
    addi $sp, $sp, 32        # discard activation record
    jr   $ra                 # return to caller
```

## ARM, same strategy as our back end: 39 instructions

```asm
fn_pick:
    push  {r4-r9, lr}
    sub   sp, sp, #28
    str   r0, [sp, #0]        @ a
    str   r1, [sp, #4]        @ b
    ldr   r4, [sp, #0]
    cmp   r4, #0
    mov   r5, #0
    movgt r5, #1              @ t0 = a > 0
    ldr   r6, [sp, #4]
    cmp   r6, #0
    mov   r7, #0
    movgt r7, #1              @ t1 = b > 0
    cmp   r7, #0
    mov   r8, #0
    movne r8, #1              @ normalize t1
    cmp   r5, #0
    mov   r9, #0
    movne r9, #1              @ normalize t0
    and   r9, r9, r8          @ t2 = t0 && t1
    str   r5, [sp, #12]
    str   r7, [sp, #16]
    str   r9, [sp, #20]
    cmp   r9, #0
    beq   L0
    ldr   r4, [sp, #0]
    ldr   r5, [sp, #4]
    add   r6, r4, r5
    mov   r7, r6              @ r = a + b
    str   r6, [sp, #20]
    str   r7, [sp, #8]
    b     L1
L0:
    mov   r4, #0
    mov   r5, r4              @ r = 0
    str   r5, [sp, #8]
L1:
    ldr   r4, [sp, #8]
    mov   r0, r4              @ return r
    b     fn_pick_epilogue
fn_pick_epilogue:
    add   sp, sp, #28
    pop   {r4-r9, pc}
```

## ARM written by hand to use conditional execution: 5 instructions

```asm
fn_pick:
    cmp   r0, #0
    cmpgt r1, #0              @ only compares b if a > 0
    addgt r0, r0, r1
    movle r0, #0
    bx    lr
```

## What differs

| | MIPS | ARM |
|---|---|---|
| Comparison | `sgt` writes 0 or 1 to a register | `cmp` sets flags; a 0/1 value needs two more `mov`s |
| Branch | `beq $t, $zero, L` compares and branches | `cmp` then `beq` |
| Conditional execution | Branches only | Most instructions take a condition (`addgt`) |
| Arguments | `$a0`-`$a3` | `r0`-`r3` |
| Return | value in `$v0`, `jr $ra` | value in `r0`, `bx lr` or `pop {pc}` |
| Saved registers | our code saves only `$ra` | `r4`-`r11` must be preserved if used |

Translating instruction for instruction makes ARM **longer** (39 vs 32), mostly because of the 0/1 comparisons. Using ARM's own features makes it far shorter. Most of that saving also comes from keeping values in registers instead of stack slots, which a MIPS back end could do too, so it is not all down to ARM.

## What would change in our compiler

| File | Change |
|---|---|
| `scanner.l`, `parser.y` | None |
| `ast.c`, `ast.h`, `semantic.c` | None |
| `tac.c`, `tac.h` | None. TAC names no registers or instructions |
| `symtab.c`, `symtab.h` | None. `int` is 4 bytes on both |
| `codegen.c` | Rewrite: instruction selection, register names, compare and branch, calling convention, data section, `print` (SPIM syscalls become a library call or Linux system call), large constants, and division (not available on every ARM core) |
| `codegen.h` | Small interface edits if the back end is renamed |
| `main.c` | Messages that mention MIPS and SPIM |
| `Makefile` | `make test` would run an ARM emulator instead of SPIM |

This is why the compiler has an intermediate representation: a new target replaces the last phase and leaves the first five alone.
