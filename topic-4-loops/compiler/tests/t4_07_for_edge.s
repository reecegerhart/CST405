# ============ CST-405 generated MIPS ============
.data
__nl: .asciiz "\n"
.align 2
g_data: .space 16          # int data[4]

.text
.globl main

# ==== function sum ====
fn_sum:
    addi $sp, $sp, -32        # build activation record
    sw   $ra, 28($sp)        # save return address
    sw   $a0, 0($sp)        # parameter a
    sw   $a1, 4($sp)        # parameter n
    # int i  ->  8($sp)
    # int s  ->  12($sp)
    li   $t0, 0
    move $t1, $t0            # s = 0
    move $t2, $t0            # i = 0
    # write back live values (end of block: label can be reached from several paths)
    # spill: s -> memory
    sw   $t1, 12($sp)        # s
    # spill: i -> memory
    sw   $t2, 8($sp)        # i
L0:
    lw   $t0, 8($sp)        # i
    lw   $t1, 4($sp)        # n
    slt  $t2, $t0, $t1       # t0 = i slt n
    # write back live values (before branch)
    # spill: t0 -> memory
    sw   $t2, 16($sp)        # t0
    beq  $t2, $zero, L1     # if t0 == 0 goto L1
    lw   $t0, 0($sp)        # base of a (by reference)
    lw   $t1, 8($sp)        # i
    sll  $t2, $t1, 2         # index * 4 bytes
    add  $t0, $t0, $t2       # base + offset
    lw   $t2, 0($t0)         # t0 = a[i]
    lw   $t0, 12($sp)        # s
    add  $t3, $t0, $t2       # t1 = s add t0
    move $t0, $t3            # s = t1
    li   $t4, 1
    add  $t3, $t1, $t4       # t1 = i add 1
    move $t1, $t3            # i = t1
    # write back live values (before jump)
    # spill: s -> memory
    sw   $t0, 12($sp)        # s
    # spill: i -> memory
    sw   $t1, 8($sp)        # i
    # spill: t0 -> memory
    sw   $t2, 16($sp)        # t0
    # spill: t1 -> memory
    sw   $t3, 20($sp)        # t1
    j    L0
L1:
    lw   $t0, 12($sp)        # s
    move $v0, $t0            # return s
    j    fn_sum__epilogue
fn_sum__epilogue:
    lw   $ra, 28($sp)        # restore return address
    addi $sp, $sp, 32        # discard activation record
    jr   $ra                 # return to caller

# ==== function main ====
main:
    addi $sp, $sp, -40        # build activation record
    sw   $ra, 36($sp)        # save return address
    # int i  ->  0($sp)
    # int s  ->  4($sp)
    # int a  ->  8($sp)
    # int b  ->  12($sp)
    # int t  ->  16($sp)
    li   $t0, 3
    move $t1, $t0            # i = 3
    # write back live values (end of block: label can be reached from several paths)
    # spill: i -> memory
    sw   $t1, 0($sp)        # i
L2:
    lw   $t0, 0($sp)        # i
    li   $t1, 0
    sgt  $t2, $t0, $t1       # t1 = i sgt 0
    # write back live values (before branch)
    # spill: t1 -> memory
    sw   $t2, 20($sp)        # t1
    beq  $t2, $zero, L3     # if t1 == 0 goto L3
    lw   $t0, 0($sp)        # i
    li   $t1, 1
    sub  $t2, $t0, $t1       # t1 = i sub 1
    move $t0, $t2            # i = t1
    # write back live values (before jump)
    # spill: i -> memory
    sw   $t0, 0($sp)        # i
    # spill: t1 -> memory
    sw   $t2, 20($sp)        # t1
    j    L2
L3:
    lw   $t0, 0($sp)        # i
    move $a0, $t0            # print i
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t1, 0
    move $t2, $t1            # s = 0
    li   $t3, 5
    move $t0, $t3            # i = 5
    # write back live values (end of block: label can be reached from several paths)
    # spill: i -> memory
    sw   $t0, 0($sp)        # i
    # spill: s -> memory
    sw   $t2, 4($sp)        # s
L4:
    lw   $t0, 0($sp)        # i
    li   $t1, 5
    slt  $t2, $t0, $t1       # t1 = i slt 5
    # write back live values (before branch)
    # spill: t1 -> memory
    sw   $t2, 20($sp)        # t1
    beq  $t2, $zero, L5     # if t1 == 0 goto L5
    lw   $t0, 4($sp)        # s
    li   $t1, 100
    add  $t2, $t0, $t1       # t1 = s add 100
    move $t0, $t2            # s = t1
    lw   $t3, 0($sp)        # i
    li   $t4, 1
    add  $t2, $t3, $t4       # t1 = i add 1
    move $t3, $t2            # i = t1
    # write back live values (before jump)
    # spill: s -> memory
    sw   $t0, 4($sp)        # s
    # spill: t1 -> memory
    sw   $t2, 20($sp)        # t1
    # spill: i -> memory
    sw   $t3, 0($sp)        # i
    j    L4
L5:
    lw   $t0, 4($sp)        # s
    move $a0, $t0            # print s
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t1, 0
    move $t2, $t1            # i = 0
    # write back live values (end of block: label can be reached from several paths)
    # spill: i -> memory
    sw   $t2, 0($sp)        # i
L6:
    lw   $t0, 0($sp)        # i
    li   $t1, 4
    sne  $t2, $t0, $t1       # t1 = i sne 4
    # write back live values (before branch)
    # spill: t1 -> memory
    sw   $t2, 20($sp)        # t1
    beq  $t2, $zero, L7     # if t1 == 0 goto L7
    lw   $t0, 4($sp)        # s
    li   $t1, 10
    add  $t2, $t0, $t1       # t1 = s add 10
    move $t0, $t2            # s = t1
    lw   $t3, 0($sp)        # i
    li   $t4, 1
    add  $t2, $t3, $t4       # t1 = i add 1
    move $t3, $t2            # i = t1
    # write back live values (before jump)
    # spill: s -> memory
    sw   $t0, 4($sp)        # s
    # spill: t1 -> memory
    sw   $t2, 20($sp)        # t1
    # spill: i -> memory
    sw   $t3, 0($sp)        # i
    j    L6
L7:
    lw   $t0, 4($sp)        # s
    move $a0, $t0            # print s
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t1, 0
    move $t0, $t1            # s = 0
    li   $t2, 5
    move $t3, $t2            # i = 5
    # write back live values (end of block: label can be reached from several paths)
    # spill: s -> memory
    sw   $t0, 4($sp)        # s
    # spill: i -> memory
    sw   $t3, 0($sp)        # i
L8:
    lw   $t0, 0($sp)        # i
    li   $t1, 1
    sge  $t2, $t0, $t1       # t1 = i sge 1
    # write back live values (before branch)
    # spill: t1 -> memory
    sw   $t2, 20($sp)        # t1
    beq  $t2, $zero, L9     # if t1 == 0 goto L9
    lw   $t0, 4($sp)        # s
    lw   $t1, 0($sp)        # i
    add  $t2, $t0, $t1       # t1 = s add i
    move $t0, $t2            # s = t1
    li   $t3, 1
    sub  $t2, $t1, $t3       # t1 = i sub 1
    move $t1, $t2            # i = t1
    # write back live values (before jump)
    # spill: s -> memory
    sw   $t0, 4($sp)        # s
    # spill: i -> memory
    sw   $t1, 0($sp)        # i
    # spill: t1 -> memory
    sw   $t2, 20($sp)        # t1
    j    L8
L9:
    lw   $t0, 4($sp)        # s
    move $a0, $t0            # print s
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t1, 0
    move $t2, $t1            # i = 0
    # write back live values (end of block: label can be reached from several paths)
    # spill: i -> memory
    sw   $t2, 0($sp)        # i
L10:
    lw   $t0, 0($sp)        # i
    li   $t1, 9
    sle  $t2, $t0, $t1       # t1 = i sle 9
    # write back live values (before branch)
    # spill: t1 -> memory
    sw   $t2, 20($sp)        # t1
    beq  $t2, $zero, L11     # if t1 == 0 goto L11
    lw   $t0, 0($sp)        # i
    li   $t1, 1
    add  $t2, $t0, $t1       # t1 = i add 1
    move $t0, $t2            # i = t1
    # write back live values (before jump)
    # spill: i -> memory
    sw   $t0, 0($sp)        # i
    # spill: t1 -> memory
    sw   $t2, 20($sp)        # t1
    j    L10
L11:
    lw   $t0, 0($sp)        # i
    move $a0, $t0            # print i
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t1, 2
    move $t2, $t1            # a = 2
    li   $t3, 3
    move $t4, $t3            # b = 3
    move $t5, $t3            # t1 = 3
    li   $t6, 6
    move $t7, $t6            # t0 = 6
    li   $t8, 1
    move $t9, $t8            # t2 = 1
    move $a0, $t8            # print 1
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    move $t9, $t8            # t2 = 1
    li   $t1, 0
    move $t7, $t1            # t0 = 0
    move $t5, $t1            # t1 = 0
    move $a0, $t1            # print 0
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t1, 4
    move $t5, $t1            # t1 = 4
    move $t7, $t1            # t0 = 4
    move $t9, $t8            # t2 = 1
    move $a0, $t8            # print 1
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t1, 0
    move $t0, $t1            # i = 0
    # write back live values (end of block: label can be reached from several paths)
    # spill: i -> memory
    sw   $t0, 0($sp)        # i
    # spill: a -> memory
    sw   $t2, 8($sp)        # a
    # spill: b -> memory
    sw   $t4, 12($sp)        # b
    # spill: t1 -> memory
    sw   $t5, 20($sp)        # t1
    # spill: t0 -> memory
    sw   $t7, 24($sp)        # t0
    # spill: t2 -> memory
    sw   $t9, 28($sp)        # t2
L12:
    lw   $t0, 0($sp)        # i
    li   $t1, 4
    slt  $t2, $t0, $t1       # t2 = i slt 4
    # write back live values (before branch)
    # spill: t2 -> memory
    sw   $t2, 28($sp)        # t2
    beq  $t2, $zero, L13     # if t2 == 0 goto L13
    lw   $t0, 0($sp)        # i
    li   $t1, 1
    add  $t2, $t0, $t1       # t2 = i add 1
    li   $t3, 10
    mul  $t4, $t2, $t3       # t0 = t2 mul 10
    la   $t5, g_data              # base of data
    sll  $t6, $t0, 2         # index * 4 bytes
    add  $t5, $t5, $t6       # base + offset
    sw   $t4, 0($t5)         # data[i] = t0
    add  $t4, $t0, $t1       # t0 = i add 1
    move $t0, $t4            # i = t0
    # write back live values (before jump)
    # spill: i -> memory
    sw   $t0, 0($sp)        # i
    # spill: t2 -> memory
    sw   $t2, 28($sp)        # t2
    # spill: t0 -> memory
    sw   $t4, 24($sp)        # t0
    j    L12
L13:
    li   $t0, 0
    move $t1, $t0            # t = 0
    move $t2, $t0            # i = 0
    # write back live values (end of block: label can be reached from several paths)
    # spill: t -> memory
    sw   $t1, 16($sp)        # t
    # spill: i -> memory
    sw   $t2, 0($sp)        # i
L14:
    lw   $t0, 0($sp)        # i
    li   $t1, 2
    slt  $t2, $t0, $t1       # t0 = i slt 2
    # write back live values (before branch)
    # spill: t0 -> memory
    sw   $t2, 24($sp)        # t0
    beq  $t2, $zero, L15     # if t0 == 0 goto L15
    li   $t0, 2
    lw   $t1, 0($sp)        # i
    add  $t2, $t0, $t1       # t0 = 2 add i
    la   $t3, g_data              # base of data
    move $a0, $t3            # argument data (array base)
    move $a1, $t2            # argument t0
    # write back live values (caller-saved registers before call)
    # spill: t0 -> memory
    sw   $t2, 24($sp)        # t0
    jal  fn_sum
    move $t0, $v0            # t2 = return value
    lw   $t1, 16($sp)        # t
    add  $t2, $t1, $t0       # t1 = t add t2
    move $t1, $t2            # t = t1
    lw   $t3, 0($sp)        # i
    li   $t4, 1
    add  $t2, $t3, $t4       # t1 = i add 1
    move $t3, $t2            # i = t1
    # write back live values (before jump)
    # spill: t2 -> memory
    sw   $t0, 28($sp)        # t2
    # spill: t -> memory
    sw   $t1, 16($sp)        # t
    # spill: t1 -> memory
    sw   $t2, 20($sp)        # t1
    # spill: i -> memory
    sw   $t3, 0($sp)        # i
    j    L14
L15:
    lw   $t0, 16($sp)        # t
    move $a0, $t0            # print t
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t1, 0
    move $t2, $t1            # s = 0
    li   $t3, 1
    move $t4, $t3            # a = 1
    # write back live values (end of block: label can be reached from several paths)
    # spill: s -> memory
    sw   $t2, 4($sp)        # s
    # spill: a -> memory
    sw   $t4, 8($sp)        # a
L16:
    lw   $t0, 8($sp)        # a
    li   $t1, 3
    sle  $t2, $t0, $t1       # t1 = a sle 3
    # write back live values (before branch)
    # spill: t1 -> memory
    sw   $t2, 20($sp)        # t1
    beq  $t2, $zero, L17     # if t1 == 0 goto L17
    li   $t0, 1
    move $t1, $t0            # b = 1
    # write back live values (end of block: label can be reached from several paths)
    # spill: b -> memory
    sw   $t1, 12($sp)        # b
L18:
    lw   $t0, 12($sp)        # b
    lw   $t1, 8($sp)        # a
    sle  $t2, $t0, $t1       # t1 = b sle a
    # write back live values (before branch)
    # spill: t1 -> memory
    sw   $t2, 20($sp)        # t1
    beq  $t2, $zero, L19     # if t1 == 0 goto L19
    lw   $t0, 4($sp)        # s
    li   $t1, 1
    add  $t2, $t0, $t1       # t1 = s add 1
    move $t0, $t2            # s = t1
    lw   $t3, 12($sp)        # b
    add  $t2, $t3, $t1       # t1 = b add 1
    move $t3, $t2            # b = t1
    # write back live values (before jump)
    # spill: s -> memory
    sw   $t0, 4($sp)        # s
    # spill: t1 -> memory
    sw   $t2, 20($sp)        # t1
    # spill: b -> memory
    sw   $t3, 12($sp)        # b
    j    L18
L19:
    lw   $t0, 8($sp)        # a
    li   $t1, 1
    add  $t2, $t0, $t1       # t1 = a add 1
    move $t0, $t2            # a = t1
    # write back live values (before jump)
    # spill: a -> memory
    sw   $t0, 8($sp)        # a
    # spill: t1 -> memory
    sw   $t2, 20($sp)        # t1
    j    L16
L17:
    lw   $t0, 4($sp)        # s
    move $a0, $t0            # print s
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
L20:
    li   $t0, 77
    move $a0, $t0            # print 77
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t1, 0
    move $v0, $t1            # return 0
    j    main__epilogue
    j    L20
L21:
    li   $t0, 999
    move $a0, $t0            # print 999
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t1, 0
    move $v0, $t1            # return 0
    j    main__epilogue
main__epilogue:
    lw   $ra, 36($sp)        # restore return address
    addi $sp, $sp, 40        # discard activation record
    li   $v0, 10             # syscall 10 = exit
    syscall
