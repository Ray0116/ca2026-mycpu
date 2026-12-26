// SPDX-License-Identifier: MIT
// quiz-arith: write the routines of Problem C of the quiz here, in RV32I
// assembly. The contracts are in quiz-arith.h; the checks in main.c say what each
// routine must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.
// Every routine below returns zeros, so every check fails until you replace it.

    .text

    .globl quiz_mulu
    .type quiz_mulu, @function
quiz_mulu:                      # a0 = a * b modulo 2^32, a = a0, b = a1
    li      t0, 0
.Lmulu_loop:
    andi    t1, a1, 1
    beqz    t1, .Lmulu_skip
    add     t0, t0, a0
.Lmulu_skip:
    slli    a0, a0, 1
    srli    a1, a1, 1
    bnez    a1, .Lmulu_loop
    mv      a0, t0
    ret
    .size quiz_mulu, .-quiz_mulu

    .globl quiz_qmul15
    .type quiz_qmul15, @function
quiz_qmul15:                    # a0 = a * b in Q15, rounded, a tie away from zero
    bgez    a1, .Lqmul_start
    neg     a1, a1
    neg     a0, a0

.Lqmul_start:
    li      t0, 0
.Lqmul_loop:
    andi    t1, a1, 1
    beqz    t1, .Lqmul_skip
    add     t0, t0, a0
.Lqmul_skip:
    slli    a0, a0, 1
    srli    a1, a1, 1
    bnez    a1, .Lqmul_loop

    srai    t1, t0, 31
    lui     t2, 4
    add     t0, t0, t2
    add     t0, t0, t1
    srai    a0, t0, 15
    ret
    .size quiz_qmul15, .-quiz_qmul15

    .globl quiz_udivmod
    .type quiz_udivmod, @function
quiz_udivmod:                   # a0 = n / d, a1 = n % d (unsigned, d != 0)
    mv      t0, a0
    li      a0, 0
    bltu    t0, a1, .Ludiv_done

    li      t1, 1
    srli    t2, t0, 1
    bltu    t2, a1, .Ludiv_loop

.Ludiv_align:
    slli    a1, a1, 1
    slli    t1, t1, 1
    bgeu    t2, a1, .Ludiv_align

.Ludiv_loop:
    bltu    t0, a1, .Ludiv_skip
    sub     t0, t0, a1
    or      a0, a0, t1
.Ludiv_skip:
    srli    a1, a1, 1
    srli    t1, t1, 1
    bnez    t1, .Ludiv_loop

.Ludiv_done:
    mv      a1, t0
    ret
    .size quiz_udivmod, .-quiz_udivmod

    .globl quiz_isqrt
    .type quiz_isqrt, @function
quiz_isqrt:                     # a0 = floor(sqrt(x)), a1 = x - a0 * a0
    mv      t0, a0
    li      a0, 0
    beqz    t0, .Lisqrt_done
    lui     t1, 0x40000

.Lisqrt_align:
    bgeu    t0, t1, .Lisqrt_loop
    srli    t1, t1, 2
    j       .Lisqrt_align

.Lisqrt_loop:
    add     t2, a0, t1
    srli    a0, a0, 1
    bltu    t0, t2, .Lisqrt_skip
    sub     t0, t0, t2
    add     a0, a0, t1
.Lisqrt_skip:
    srli    t1, t1, 2
    bnez    t1, .Lisqrt_loop

.Lisqrt_done:
    mv      a1, t0
    ret
    .size quiz_isqrt, .-quiz_isqrt

    .globl quiz_smin
    .type quiz_smin, @function
quiz_smin:                      # a0 = the smaller of a0 and a1 (signed)
    slt     t0, a0, a1
    sub     t0, zero, t0
    xor     t1, a0, a1
    and     t1, t1, t0
    xor     a0, a1, t1
    ret
    .size quiz_smin, .-quiz_smin

    .globl quiz_clz5
    .type quiz_clz5, @function
quiz_clz5:                      # a0 = the leading zeros of a0 (a0 != 0)
    li      t1, 0

    srli    t0, a0, 16
    bnez    t0, .Lclz8
    slli    a0, a0, 16
    addi    t1, t1, 16

.Lclz8:
    srli    t0, a0, 24
    bnez    t0, .Lclz4
    slli    a0, a0, 8
    addi    t1, t1, 8

.Lclz4:
    srli    t0, a0, 28
    bnez    t0, .Lclz2
    slli    a0, a0, 4
    addi    t1, t1, 4

.Lclz2:
    srli    t0, a0, 30
    bnez    t0, .Lclz1
    slli    a0, a0, 2
    addi    t1, t1, 2

.Lclz1:
    srli    t0, a0, 31
    xori    t0, t0, 1
    add     a0, t1, t0
    ret
    .size quiz_clz5, .-quiz_clz5