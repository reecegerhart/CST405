# ============ CST-405 generated MIPS ============
.data
__nl: .asciiz "\n"

.text
.globl main

# ==== function main ====
main:
    addi $sp, $sp, -24        # build activation record
    sw   $ra, 20($sp)        # save return address
    # int a  ->  0($sp)
    # int b  ->  4($sp)
    # int c  ->  8($sp)
    li   $t0, 10
    move $t1, $t0            # a = 10
    move $t2, $t0            # b = 10
    move $t3, $t0            # c = 10
    move $a0, $t0            # print 10
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t4, 0
    move $v0, $t4            # return 0
    # write back live values (before return)
    # spill: a -> memory
    sw   $t1, 0($sp)        # a
    # spill: b -> memory
    sw   $t2, 4($sp)        # b
    # spill: c -> memory
    sw   $t3, 8($sp)        # c
    j    main__epilogue
main__epilogue:
    lw   $ra, 20($sp)        # restore return address
    addi $sp, $sp, 24        # discard activation record
    li   $v0, 10             # syscall 10 = exit
    syscall
