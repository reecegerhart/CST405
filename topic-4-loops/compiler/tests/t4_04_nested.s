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
    # int j  ->  4($sp)
    # int s  ->  8($sp)
    # int c  ->  12($sp)
    li   $t0, 0
    move $t1, $t0            # s = 0
    move $t2, $t0            # c = 0
    li   $t3, 1
    move $t4, $t3            # i = 1
    # write back live values (end of block: label can be reached from several paths)
    # spill: s -> memory
    sw   $t1, 8($sp)        # s
    # spill: c -> memory
    sw   $t2, 12($sp)        # c
    # spill: i -> memory
    sw   $t4, 0($sp)        # i
L0:
    lw   $t0, 0($sp)        # i
    li   $t1, 5
    sle  $t2, $t0, $t1       # t0 = i sle 5
    # write back live values (before branch)
    # spill: t0 -> memory
    sw   $t2, 16($sp)        # t0
    beq  $t2, $zero, L1     # if t0 == 0 goto L1
    li   $t0, 1
    move $t1, $t0            # j = 1
    # write back live values (end of block: label can be reached from several paths)
    # spill: j -> memory
    sw   $t1, 4($sp)        # j
L2:
    lw   $t0, 4($sp)        # j
    li   $t1, 5
    sle  $t2, $t0, $t1       # t0 = j sle 5
    # write back live values (before branch)
    # spill: t0 -> memory
    sw   $t2, 16($sp)        # t0
    beq  $t2, $zero, L3     # if t0 == 0 goto L3
    lw   $t0, 0($sp)        # i
    lw   $t1, 4($sp)        # j
    mul  $t2, $t0, $t1       # t0 = i mul j
    lw   $t3, 8($sp)        # s
    add  $t4, $t3, $t2       # t1 = s add t0
    move $t3, $t4            # s = t1
    lw   $t5, 12($sp)        # c
    li   $t6, 1
    add  $t4, $t5, $t6       # t1 = c add 1
    move $t5, $t4            # c = t1
    add  $t4, $t1, $t6       # t1 = j add 1
    move $t1, $t4            # j = t1
    # write back live values (before jump)
    # spill: j -> memory
    sw   $t1, 4($sp)        # j
    # spill: t0 -> memory
    sw   $t2, 16($sp)        # t0
    # spill: s -> memory
    sw   $t3, 8($sp)        # s
    # spill: t1 -> memory
    sw   $t4, 20($sp)        # t1
    # spill: c -> memory
    sw   $t5, 12($sp)        # c
    j    L2
L3:
    lw   $t0, 0($sp)        # i
    li   $t1, 1
    add  $t2, $t0, $t1       # t1 = i add 1
    move $t0, $t2            # i = t1
    # write back live values (before jump)
    # spill: i -> memory
    sw   $t0, 0($sp)        # i
    # spill: t1 -> memory
    sw   $t2, 20($sp)        # t1
    j    L0
L1:
    lw   $t0, 8($sp)        # s
    move $a0, $t0            # print s
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    lw   $t1, 12($sp)        # c
    li   $t2, 16
    sub  $t3, $t1, $t2       # t1 = c sub 16
    move $a0, $t3            # print t1
    li   $v0, 1
    syscall
    la   $a0, __nl
    li   $v0, 4
    syscall
    li   $t4, 0
    move $v0, $t4            # return 0
    # write back live values (before return)
    # spill: t1 -> memory
    sw   $t3, 20($sp)        # t1
    j    main__epilogue
main__epilogue:
    lw   $ra, 28($sp)        # restore return address
    addi $sp, $sp, 32        # discard activation record
    li   $v0, 10             # syscall 10 = exit
    syscall
