# ============ CST-405 generated MIPS ============
.data
__nl: .asciiz "\n"

.text
.globl main

# ==== function add3 ====
fn_add3:
    addi $sp, $sp, -32        # build activation record
    sw   $ra, 28($sp)        # save return address
    sw   $a0, 0($sp)        # parameter a
    sw   $a1, 4($sp)        # parameter b
    sw   $a2, 8($sp)        # parameter c
    lw   $t0, 0($sp)        # a
    lw   $t1, 4($sp)        # b
    add  $t2, $t0, $t1       # t0 = a add b
    lw   $t3, 8($sp)        # c
    add  $t4, $t2, $t3       # t1 = t0 add c
    move $v0, $t4            # return t1
    # write back live values (before return)
    # spill: t0 -> memory
    sw   $t2, 12($sp)        # t0
    # spill: t1 -> memory
    sw   $t4, 16($sp)        # t1
    j    fn_add3__epilogue
fn_add3__epilogue:
    lw   $ra, 28($sp)        # restore return address
    addi $sp, $sp, 32        # discard activation record
    jr   $ra                 # return to caller

# ==== function twice ====
fn_twice:
    addi $sp, $sp, -16        # build activation record
    sw   $ra, 12($sp)        # save return address
    sw   $a0, 0($sp)        # parameter x
    lw   $t0, 0($sp)        # x
    li   $t1, 2
    mul  $t2, $t0, $t1       # t1 = x mul 2
    move $v0, $t2            # return t1
    # write back live values (before return)
    # spill: t1 -> memory
    sw   $t2, 4($sp)        # t1
    j    fn_twice__epilogue
fn_twice__epilogue:
    lw   $ra, 12($sp)        # restore return address
    addi $sp, $sp, 16        # discard activation record
    jr   $ra                 # return to caller

# ==== function addup ====
fn_addup:
    addi $sp, $sp, -24        # build activation record
    sw   $ra, 20($sp)        # save return address
    sw   $a0, 0($sp)        # parameter a
    sw   $a1, 4($sp)        # parameter b
    lw   $t0, 0($sp)        # a
    lw   $t1, 4($sp)        # b
    add  $t2, $t0, $t1       # t1 = a add b
    move $v0, $t2            # return t1
    # write back live values (before return)
    # spill: t1 -> memory
    sw   $t2, 8($sp)        # t1
    j    fn_addup__epilogue
fn_addup__epilogue:
    lw   $ra, 20($sp)        # restore return address
    addi $sp, $sp, 24        # discard activation record
    jr   $ra                 # return to caller

# ==== function main ====
main:
    addi $sp, $sp, -32        # build activation record
    sw   $ra, 28($sp)        # save return address
    li   $t0, 1
    move $a0, $t0            # argument 1
    li   $t1, 2
    move $a1, $t1            # argument 2
    li   $t2, 3
    move $a2, $t2            # argument 3
    jal  fn_add3
    move $t0, $v0            # t1 = return value
    move $a0, $t0            # print t1
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t1, 2
    move $a0, $t1            # argument 2
    # write back live values (caller-saved registers before call)
    # spill: t1 -> memory
    sw   $t0, 0($sp)        # t1
    jal  fn_twice
    move $t0, $v0            # t1 = return value
    li   $t1, 1
    move $a0, $t1            # argument 1
    move $a1, $t0            # argument t1
    # write back live values (caller-saved registers before call)
    # spill: t1 -> memory
    sw   $t0, 0($sp)        # t1
    jal  fn_addup
    move $t0, $v0            # t0 = return value
    move $a0, $t0            # print t0
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t1, 3
    move $a0, $t1            # argument 3
    # write back live values (caller-saved registers before call)
    # spill: t0 -> memory
    sw   $t0, 4($sp)        # t0
    jal  fn_twice
    move $t0, $v0            # t0 = return value
    move $a0, $t0            # argument t0
    li   $t1, 1
    move $a1, $t1            # argument 1
    # write back live values (caller-saved registers before call)
    # spill: t0 -> memory
    sw   $t0, 4($sp)        # t0
    jal  fn_addup
    move $t0, $v0            # t2 = return value
    move $a0, $t0            # print t2
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t1, 1
    move $a0, $t1            # argument 1
    # write back live values (caller-saved registers before call)
    # spill: t2 -> memory
    sw   $t0, 8($sp)        # t2
    jal  fn_twice
    move $t0, $v0            # t2 = return value
    move $a0, $t0            # argument t2
    # write back live values (caller-saved registers before call)
    # spill: t2 -> memory
    sw   $t0, 8($sp)        # t2
    jal  fn_twice
    move $t0, $v0            # t3 = return value
    move $a0, $t0            # argument t3
    # write back live values (caller-saved registers before call)
    # spill: t3 -> memory
    sw   $t0, 12($sp)        # t3
    jal  fn_twice
    move $t0, $v0            # t4 = return value
    move $a0, $t0            # print t4
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t1, 0
    move $v0, $t1            # return 0
    # write back live values (before return)
    # spill: t4 -> memory
    sw   $t0, 16($sp)        # t4
    j    main__epilogue
main__epilogue:
    lw   $ra, 28($sp)        # restore return address
    addi $sp, $sp, 32        # discard activation record
    li   $v0, 10             # syscall 10 = exit
    syscall
