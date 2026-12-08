# ============ CST-405 generated MIPS ============
.data
__nl: .asciiz "\n"

.text
.globl main

# ==== function main ====
main:
    addi $sp, $sp, -24        # build activation record
    sw   $ra, 20($sp)        # save return address
    # int i  ->  0($sp)
    # int s  ->  4($sp)
    li   $t0, 1
    move $t1, $t0            # i = 1
    li   $t2, 0
    move $t3, $t2            # s = 0
    # write back live values (end of block: label can be reached from several paths)
    # spill: i -> memory
    sw   $t1, 0($sp)        # i
    # spill: s -> memory
    sw   $t3, 4($sp)        # s
L0:
    lw   $t0, 0($sp)        # i
    li   $t1, 10
    sle  $t2, $t0, $t1       # t0 = i sle 10
    # write back live values (before branch)
    # spill: t0 -> memory
    sw   $t2, 8($sp)        # t0
    beq  $t2, $zero, L1     # if t0 == 0 goto L1
    lw   $t0, 4($sp)        # s
    lw   $t1, 0($sp)        # i
    add  $t2, $t0, $t1       # t0 = s add i
    move $t0, $t2            # s = t0
    li   $t3, 1
    add  $t2, $t1, $t3       # t0 = i add 1
    move $t1, $t2            # i = t0
    # write back live values (before jump)
    # spill: s -> memory
    sw   $t0, 4($sp)        # s
    # spill: i -> memory
    sw   $t1, 0($sp)        # i
    # spill: t0 -> memory
    sw   $t2, 8($sp)        # t0
    j    L0
L1:
    lw   $t0, 4($sp)        # s
    move $a0, $t0            # print s
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    lw   $t1, 0($sp)        # i
    li   $t2, 1
    sub  $t3, $t1, $t2       # t0 = i sub 1
    move $a0, $t3            # print t0
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t4, 0
    move $v0, $t4            # return 0
    # write back live values (before return)
    # spill: t0 -> memory
    sw   $t3, 8($sp)        # t0
    j    main__epilogue
main__epilogue:
    lw   $ra, 20($sp)        # restore return address
    addi $sp, $sp, 24        # discard activation record
    li   $v0, 10             # syscall 10 = exit
    syscall
