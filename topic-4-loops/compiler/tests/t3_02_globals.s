# ============ CST-405 generated MIPS ============
.data
__nl: .asciiz "\n"
.align 2
g_counter: .word 0            # int counter
.align 2
g_limit: .word 0            # int limit

.text
.globl main

# ==== function bump ====
fn_bump:
    addi $sp, $sp, -16        # build activation record
    sw   $ra, 12($sp)        # save return address
    sw   $a0, 0($sp)        # parameter n
    lw   $t0, 0($sp)        # n
    li   $t1, 7
    add  $t2, $t0, $t1       # t0 = n add 7
    move $v0, $t2            # return t0
    # write back live values (before return)
    # spill: t0 -> memory
    sw   $t2, 4($sp)        # t0
    j    fn_bump__epilogue
fn_bump__epilogue:
    lw   $ra, 12($sp)        # restore return address
    addi $sp, $sp, 16        # discard activation record
    jr   $ra                 # return to caller

# ==== function main ====
main:
    addi $sp, $sp, -16        # build activation record
    sw   $ra, 12($sp)        # save return address
    li   $t0, 5
    move $t1, $t0            # counter = 5
    move $a0, $t0            # print 5
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    move $a0, $t0            # argument 5
    # write back live values (caller-saved registers before call)
    # spill: counter -> memory
    sw   $t1, g_counter
    jal  fn_bump
    move $t0, $v0            # t0 = return value
    move $t1, $t0            # limit = t0
    move $a0, $t0            # print t0
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    lw   $t2, g_counter
    add  $t0, $t2, $t0       # t0 = counter add t0
    move $a0, $t0            # print t0
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t3, 0
    move $v0, $t3            # return 0
    # write back live values (before return)
    # spill: t0 -> memory
    sw   $t0, 0($sp)        # t0
    # spill: limit -> memory
    sw   $t1, g_limit
    j    main__epilogue
main__epilogue:
    lw   $ra, 12($sp)        # restore return address
    addi $sp, $sp, 16        # discard activation record
    li   $v0, 10             # syscall 10 = exit
    syscall
