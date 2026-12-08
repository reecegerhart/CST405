# ============ CST-405 generated MIPS ============
.data
__nl: .asciiz "\n"

.text
.globl main

# ==== function main ====
main:
    addi $sp, $sp, -8        # build activation record
    sw   $ra, 4($sp)        # save return address
    li   $t0, 1
    move $a0, $t0            # print 1
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t1, 0
    move $a0, $t1            # print 0
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    move $a0, $t0            # print 1
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    move $a0, $t1            # print 0
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    move $a0, $t0            # print 1
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    move $a0, $t1            # print 0
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    move $v0, $t1            # return 0
    j    main__epilogue
main__epilogue:
    lw   $ra, 4($sp)        # restore return address
    addi $sp, $sp, 8        # discard activation record
    li   $v0, 10             # syscall 10 = exit
    syscall
