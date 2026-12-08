# ============ CST-405 generated MIPS ============
.data
__nl: .asciiz "\n"
.align 2
g_shared: .space 16          # int shared[4]

.text
.globl main

# ==== function sum3 ====
fn_sum3:
    addi $sp, $sp, -24        # build activation record
    sw   $ra, 20($sp)        # save return address
    sw   $a0, 0($sp)        # parameter a
    lw   $t0, 0($sp)        # base of a (by reference)
    li   $t1, 0
    sll  $t2, $t1, 2         # index * 4 bytes
    add  $t0, $t0, $t2       # base + offset
    lw   $t2, 0($t0)         # t0 = a[0]
    lw   $t0, 0($sp)        # base of a (by reference)
    li   $t3, 1
    sll  $t4, $t3, 2         # index * 4 bytes
    add  $t0, $t0, $t4       # base + offset
    lw   $t4, 0($t0)         # t1 = a[1]
    add  $t0, $t2, $t4       # t2 = t0 add t1
    lw   $t5, 0($sp)        # base of a (by reference)
    li   $t6, 2
    sll  $t7, $t6, 2         # index * 4 bytes
    add  $t5, $t5, $t7       # base + offset
    lw   $t4, 0($t5)         # t1 = a[2]
    add  $t2, $t0, $t4       # t0 = t2 add t1
    move $v0, $t2            # return t0
    # write back live values (before return)
    # spill: t2 -> memory
    sw   $t0, 12($sp)        # t2
    # spill: t0 -> memory
    sw   $t2, 4($sp)        # t0
    # spill: t1 -> memory
    sw   $t4, 8($sp)        # t1
    j    fn_sum3__epilogue
fn_sum3__epilogue:
    lw   $ra, 20($sp)        # restore return address
    addi $sp, $sp, 24        # discard activation record
    jr   $ra                 # return to caller

# ==== function main ====
main:
    addi $sp, $sp, -32        # build activation record
    sw   $ra, 28($sp)        # save return address
    # int local[3]  ->  0($sp)
    li   $t0, 10
    la   $t1, g_shared              # base of shared
    li   $t2, 0
    sll  $t3, $t2, 2         # index * 4 bytes
    add  $t1, $t1, $t3       # base + offset
    sw   $t0, 0($t1)         # shared[0] = 10
    li   $t1, 20
    la   $t3, g_shared              # base of shared
    li   $t4, 1
    sll  $t5, $t4, 2         # index * 4 bytes
    add  $t3, $t3, $t5       # base + offset
    sw   $t1, 0($t3)         # shared[1] = 20
    li   $t3, 30
    la   $t5, g_shared              # base of shared
    li   $t6, 2
    sll  $t7, $t6, 2         # index * 4 bytes
    add  $t5, $t5, $t7       # base + offset
    sw   $t3, 0($t5)         # shared[2] = 30
    li   $t5, 40
    la   $t7, g_shared              # base of shared
    li   $t8, 3
    sll  $t9, $t8, 2         # index * 4 bytes
    add  $t7, $t7, $t9       # base + offset
    sw   $t5, 0($t7)         # shared[3] = 40
    la   $t7, g_shared              # base of shared
    sll  $t9, $t6, 2         # index * 4 bytes
    add  $t7, $t7, $t9       # base + offset
    lw   $t9, 0($t7)         # t0 = shared[2]
    move $a0, $t9            # print t0
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    la   $t7, g_shared              # base of shared
    move $a0, $t7            # argument shared (array base)
    # write back live values (caller-saved registers before call)
    # spill: t0 -> memory
    sw   $t9, 12($sp)        # t0
    jal  fn_sum3
    move $t0, $v0            # t0 = return value
    li   $t1, 40
    add  $t2, $t0, $t1       # t1 = t0 add 40
    move $a0, $t2            # print t1
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t3, 10
    addi $t4, $sp, 0        # base of local
    li   $t5, 0
    sll  $t6, $t5, 2         # index * 4 bytes
    add  $t4, $t4, $t6       # base + offset
    sw   $t3, 0($t4)         # local[0] = 10
    li   $t4, 20
    addi $t6, $sp, 0        # base of local
    li   $t7, 1
    sll  $t8, $t7, 2         # index * 4 bytes
    add  $t6, $t6, $t8       # base + offset
    sw   $t4, 0($t6)         # local[1] = 20
    li   $t6, 30
    addi $t8, $sp, 0        # base of local
    li   $t9, 2
    sll  $t1, $t9, 2         # index * 4 bytes
    add  $t8, $t8, $t1       # base + offset
    sw   $t6, 0($t8)         # local[2] = 30
    addi $t1, $sp, 0        # base of local
    move $a0, $t1            # argument local (array base)
    # write back live values (caller-saved registers before call)
    # spill: t0 -> memory
    sw   $t0, 12($sp)        # t0
    # spill: t1 -> memory
    sw   $t2, 16($sp)        # t1
    jal  fn_sum3
    move $t0, $v0            # t1 = return value
    move $a0, $t0            # print t1
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t1, 0
    move $v0, $t1            # return 0
    # write back live values (before return)
    # spill: t1 -> memory
    sw   $t0, 16($sp)        # t1
    j    main__epilogue
main__epilogue:
    lw   $ra, 28($sp)        # restore return address
    addi $sp, $sp, 32        # discard activation record
    li   $v0, 10             # syscall 10 = exit
    syscall
