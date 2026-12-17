# Part 3 test harness -- BASELINE engine routines (issue #15)
# Rules: no ecall, no mul, no div. Fixed inputs. Run on the Ripes 5-stage processor.
# Routines measured: check_self (collision scan) and lfsr_next (RNG).
# Linear snake_body is used here on purpose so the two harnesses are comparable.

.data
snake_len:  .word 10
snake_body: .word 528, 527, 526, 525, 524, 523, 522, 521, 520, 519
lfsr_init:  .word 0xACE1

.text
main:
    # --- exercise lfsr_next: feed the state through 8 steps ---
    la   t6, lfsr_init
    lw   a0, 0(t6)
    li   s0, 8
lf_rep:
    beqz s0, lf_rep_done
    jal  ra, lfsr_next
    addi s0, s0, -1
    j    lf_rep
lf_rep_done:
    mv   s1, a0                # final state (keeps result live)

    # --- exercise check_self: a miss then a hit ---
    li   a0, 999               # not in body
    li   a1, 0
    jal  ra, check_self
    mv   s2, a0                # expect 0

    li   a0, 522               # present in body
    li   a1, 0
    jal  ra, check_self
    mv   s3, a0                # expect 1

end:
    j    end

# ------------------------------------------------------------
# check_self (BASELINE): index-scan with slli+add address calc, and a
# separate unconditional jump closing the loop.
# Inputs : a0 = cell, a1 = start slot   Outputs: a0 = 1 if found else 0
# Changes: a0, t0-t5
# ------------------------------------------------------------
check_self:
    la   t0, snake_body
    la   t1, snake_len
    lw   t1, 0(t1)
    mv   t2, a1
cs_loop:
    bge  t2, t1, cs_none
    slli t3, t2, 2             # i*4
    add  t4, t0, t3           # &body[i]
    lw   t5, 0(t4)            # body[i]   (load-use: beq depends on t5)
    beq  t5, a0, cs_found
    addi t2, t2, 1
    j    cs_loop               # extra taken jump every iteration
cs_found:
    li   a0, 1
    ret
cs_none:
    li   a0, 0
    ret

# ------------------------------------------------------------
# lfsr_next (BASELINE): one conditional branch on the shifted-out bit.
# Inputs : a0 = state   Outputs: a0 = next value
# Changes: a0, t0, t1
# ------------------------------------------------------------
lfsr_next:
    andi t0, a0, 1
    srli a0, a0, 1
    beqz t0, lf_done           # data-dependent branch (~50% taken)
    li   t1, 0xB400
    xor  a0, a0, t1
lf_done:
    ret
