# ============ CST-405 generated MIPS ============
.data
__nl: .asciiz "\n"

.text
.globl main

# ==== function main ====
main:
    addi $sp, $sp, -32        # build activation record
    sw   $ra, 28($sp)        # save return address
    # int i  ->  0($sp)
    # int s  ->  4($sp)
    # int p  ->  8($sp)
    li   $t0, 0
    move $t1, $t0            # s = 0
    move $t2, $t0            # i = 0
    # write back live values (end of block: label can be reached from several paths)
    # spill: s -> memory
    sw   $t1, 4($sp)        # s
    # spill: i -> memory
    sw   $t2, 0($sp)        # i
L0:
    lw   $t0, 0($sp)        # i
    li   $t1, 5
    slt  $t2, $t0, $t1       # t0 = i slt 5
    # write back live values (before branch)
    # spill: t0 -> memory
    sw   $t2, 12($sp)        # t0
    beq  $t2, $zero, L1     # if t0 == 0 goto L1
    lw   $t0, 0($sp)        # i
    mul  $t1, $t0, $t0       # t0 = i mul i
    lw   $t2, 4($sp)        # s
    add  $t3, $t2, $t1       # t1 = s add t0
    move $t2, $t3            # s = t1
    li   $t4, 1
    add  $t3, $t0, $t4       # t1 = i add 1
    move $t0, $t3            # i = t1
    # write back live values (before jump)
    # spill: i -> memory
    sw   $t0, 0($sp)        # i
    # spill: t0 -> memory
    sw   $t1, 12($sp)        # t0
    # spill: s -> memory
    sw   $t2, 4($sp)        # s
    # spill: t1 -> memory
    sw   $t3, 16($sp)        # t1
    j    L0
L1:
    lw   $t0, 4($sp)        # s
    move $a0, $t0            # print s
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t1, 1
    move $t2, $t1            # p = 1
    move $t3, $t1            # i = 1
    # write back live values (end of block: label can be reached from several paths)
    # spill: p -> memory
    sw   $t2, 8($sp)        # p
    # spill: i -> memory
    sw   $t3, 0($sp)        # i
L2:
    lw   $t0, 0($sp)        # i
    li   $t1, 5
    sle  $t2, $t0, $t1       # t1 = i sle 5
    # write back live values (before branch)
    # spill: t1 -> memory
    sw   $t2, 16($sp)        # t1
    beq  $t2, $zero, L3     # if t1 == 0 goto L3
    lw   $t0, 8($sp)        # p
    lw   $t1, 0($sp)        # i
    mul  $t2, $t0, $t1       # t1 = p mul i
    move $t0, $t2            # p = t1
    li   $t3, 1
    add  $t2, $t1, $t3       # t1 = i add 1
    move $t1, $t2            # i = t1
    # write back live values (before jump)
    # spill: p -> memory
    sw   $t0, 8($sp)        # p
    # spill: i -> memory
    sw   $t1, 0($sp)        # i
    # spill: t1 -> memory
    sw   $t2, 16($sp)        # t1
    j    L2
L3:
    lw   $t0, 8($sp)        # p
    move $a0, $t0            # print p
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t1, 0
    move $v0, $t1            # return 0
    j    main__epilogue
main__epilogue:
    lw   $ra, 28($sp)        # restore return address
    addi $sp, $sp, 32        # discard activation record
    li   $v0, 10             # syscall 10 = exit
    syscall
