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
    li   $t1, 1000
    slt  $t2, $t0, $t1       # t0 = i slt 1000
    # write back live values (before branch)
    # spill: t0 -> memory
    sw   $t2, 8($sp)        # t0
    beq  $t2, $zero, L1     # if t0 == 0 goto L1
    li   $t0, 6
    move $t1, $t0            # t0 = 6
    lw   $t2, 4($sp)        # s
    add  $t3, $t2, $t0       # t1 = s add 6
    lw   $t4, 0($sp)        # i
    move $t1, $t4            # t0 = i
    add  $t5, $t3, $t4       # t2 = t1 add i
    move $t1, $t5            # t0 = t2
    move $t2, $t5            # s = t2
    li   $t6, 1
    add  $t1, $t4, $t6       # t0 = i add 1
    move $t4, $t1            # i = t0
    # write back live values (before jump)
    # spill: t0 -> memory
    sw   $t1, 8($sp)        # t0
    # spill: s -> memory
    sw   $t2, 4($sp)        # s
    # spill: t1 -> memory
    sw   $t3, 12($sp)        # t1
    # spill: i -> memory
    sw   $t4, 0($sp)        # i
    # spill: t2 -> memory
    sw   $t5, 16($sp)        # t2
    j    L0
L1:
    lw   $t0, 4($sp)        # s
    move $a0, $t0            # print s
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
