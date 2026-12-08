# ============ CST-405 generated MIPS ============
.data
__nl: .asciiz "\n"

.text
.globl main

# ==== function main ====
main:
    addi $sp, $sp, -8        # build activation record
    sw   $ra, 4($sp)        # save return address
    li   $t0, 14
    move $a0, $t0            # print 14
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t1, 20
    move $a0, $t1            # print 20
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t2, 9
    move $a0, $t2            # print 9
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t3, 3
    move $a0, $t3            # print 3
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t4, -20
    move $a0, $t4            # print -20
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t5, 7
    move $a0, $t5            # print 7
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t6, 0
    move $v0, $t6            # return 0
    j    main__epilogue
main__epilogue:
    lw   $ra, 4($sp)        # restore return address
    addi $sp, $sp, 8        # discard activation record
    li   $v0, 10             # syscall 10 = exit
    syscall
