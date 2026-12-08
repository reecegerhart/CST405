# ============ CST-405 generated MIPS ============
.data
__nl: .asciiz "\n"
.align 2
g_n: .word 0            # int n

.text
.globl main

# ==== function show ====
fn_show:
    addi $sp, $sp, -16        # build activation record
    sw   $ra, 12($sp)        # save return address
    sw   $a0, 0($sp)        # parameter n
    lw   $t0, 0($sp)        # n
    move $v0, $t0            # return n
    j    fn_show__epilogue
fn_show__epilogue:
    lw   $ra, 12($sp)        # restore return address
    addi $sp, $sp, 16        # discard activation record
    jr   $ra                 # return to caller

# ==== function main ====
main:
    addi $sp, $sp, -16        # build activation record
    sw   $ra, 12($sp)        # save return address
    li   $t0, 1
    move $t1, $t0            # n = 1
    move $a0, $t0            # print 1
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t2, 2
    move $a0, $t2            # argument 2
    # write back live values (caller-saved registers before call)
    # spill: n -> memory
    sw   $t1, g_n
    jal  fn_show
    move $t0, $v0            # t0 = return value
    move $a0, $t0            # print t0
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    lw   $t1, g_n
    move $a0, $t1            # print n
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t2, 0
    move $v0, $t2            # return 0
    # write back live values (before return)
    # spill: t0 -> memory
    sw   $t0, 0($sp)        # t0
    j    main__epilogue
main__epilogue:
    lw   $ra, 12($sp)        # restore return address
    addi $sp, $sp, 16        # discard activation record
    li   $v0, 10             # syscall 10 = exit
    syscall
