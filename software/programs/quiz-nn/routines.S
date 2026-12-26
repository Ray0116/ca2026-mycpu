// SPDX-License-Identifier: MIT
// quiz-nn: write the routines of Problem E of the quiz here, in RV32I assembly.
// The contracts are in quiz-nn.h; the checks in main.c say what each routine
// must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.
// quiz_states (the array of states) is defined by main.c: use
// lui/addi with %hi(quiz_states) and %lo(quiz_states). The tables of the network
// come in through the pointer in a1 of quiz_net.
// Every routine below returns zeros, so every check fails until you replace it.

    .text

    .globl quiz_rank
    .type quiz_rank, @function
quiz_rank:                      # a0 = p * 1197 + o, p = a0, o = a1
    slli    t0, a0, 1
    add     t0, t0, a0
    slli    a0, a0, 4
    add     a0, a0, t0
    slli    t0, a0, 6
    sub     a0, t0, a0
    add     a0, a0, a1
    ret
    .size quiz_rank, .-quiz_rank

    .globl quiz_slot
    .type quiz_slot, @function
quiz_slot:                      # a0 = quiz_states + 130 * i, i = a0
    slli    t0, a0, 7
    slli    a0, a0, 1
    add     a0, a0, t0
    lui     t0, %hi(quiz_states)
    addi    t0, t0, %lo(quiz_states)
    add     a0, a0, t0
    ret
    .size quiz_slot, .-quiz_slot

    .globl quiz_state_copy
    .type quiz_state_copy, @function
quiz_state_copy:                # element dst = element src, dst = a0, src = a1 (even)
    slli    t0, a0, 7
    slli    a0, a0, 1
    add     a0, a0, t0

    slli    t0, a1, 7
    slli    a1, a1, 1
    add     a1, a1, t0

    lui     t0, %hi(quiz_states)
    addi    t0, t0, %lo(quiz_states)
    add     a0, a0, t0
    add     a1, a1, t0

    li      t2, 8

.Lcopy_loop:
    lw      t3, 0(a1)
    lw      t4, 4(a1)
    lw      t5, 8(a1)
    lw      t6, 12(a1)

    sw      t3, 0(a0)
    sw      t4, 4(a0)
    sw      t5, 8(a0)
    sw      t6, 12(a0)

    addi    a0, a0, 16
    addi    a1, a1, 16
    addi    t2, t2, -1
    bnez    t2, .Lcopy_loop

    lhu     t0, 0(a1)
    sh      t0, 0(a0)
    ret
    .size quiz_state_copy, .-quiz_state_copy

    .globl quiz_mul16
    .type quiz_mul16, @function
quiz_mul16:                     # a0 = a * b, a = a0, b = a1 from -4096 to 4096
    bgez    a1, .Lmul_start
    neg     a0, a0
    neg     a1, a1

.Lmul_start:
    li      t0, 0

.Lmul_loop:
    andi    t1, a1, 1
    beqz    t1, .Lmul_skip
    add     t0, t0, a0

.Lmul_skip:
    slli    a0, a0, 1
    srli    a1, a1, 1
    bnez    a1, .Lmul_loop

    mv      a0, t0
    ret
    .size quiz_mul16, .-quiz_mul16

    .globl quiz_net
    .type quiz_net, @function
quiz_net:                       # a0 = the sine of u in Q4.12, u = a0, tables at a1
    mv      a7, ra
    mv      a3, a0
    mv      a4, a1
    addi    a5, a1, 16
    addi    a6, a1, 50

    lh      a2, 48(a4)
    slli    a2, a2, 12

    li      t5, 16384
    li      t6, 32767

.Lnet_loop:
    lh      a0, 0(a4)
    mv      a1, a3
    jal     ra, quiz_mul16
    srai    a0, a0, 12

    lh      t2, 16(a4)
    add     a0, a0, t2

    add     a0, a0, t5
    bgez    a0, .Lnet_nonneg
    li      a0, 0

.Lnet_nonneg:
    bge     t6, a0, .Lnet_clamped
    mv      a0, t6

.Lnet_clamped:
    srli    t2, a0, 10
    andi    a1, a0, 1023

    slli    t2, t2, 1
    add     t2, a6, t2

    lh      t3, 0(t2)
    lh      a0, 2(t2)
    sub     a0, a0, t3

    jal     ra, quiz_mul16
    srai    a0, a0, 10
    add     a1, a0, t3

    lh      a0, 32(a4)
    jal     ra, quiz_mul16

    add     a2, a2, a0
    addi    a4, a4, 2
    bne     a4, a5, .Lnet_loop

    srai    a0, a2, 12
    mv      ra, a7
    ret
    .size quiz_net, .-quiz_net

    .globl quiz_dfs
    .type quiz_dfs, @function
quiz_dfs:                       # a0 = sum over m = n..0 of (x ^ m), n = a0, x = a1
    beqz    a0, .Ldfs_base

    addi    sp, sp, -16
    sw      ra, 12(sp)

    xor     t0, a0, a1
    sw      t0, 8(sp)

    addi    a0, a0, -1
    jal     ra, quiz_dfs

    lw      t0, 8(sp)
    lw      ra, 12(sp)
    add     a0, a0, t0

    addi    sp, sp, 16
    ret

.Ldfs_base:
    mv      a0, a1
    ret
    .size quiz_dfs, .-quiz_dfs