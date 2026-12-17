# Part 3 test harness -- OPTIMIZED engine routines (issue #16)
# Rules: no ecall, no mul, no div. Fixed inputs. Run on the Ripes 5-stage processor.
# Same inputs and call pattern as test_baseline.s so the CPIs are comparable.
#
# Optimizations:
#   check_self -- walk a pointer (strength reduction: drop slli+add per iter),
#                 bottom-tested loop (no separate unconditional jump), and the
#                 pointer bump sits between the load and its use to hide the
#                 load-use stall.
#   lfsr_next  -- branchless: build the tap mask from the low bit, no branch.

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
# check_self (OPTIMIZED): pointer walk, bottom-tested loop, load-use hidden.
# Inputs : a0 = cell, a1 = start slot   Outputs: a0 = 1 if found else 0
# Changes: a0, t0-t4
# ------------------------------------------------------------
check_self:
    la   t0, snake_body
    la   t1, snake_len
    lw   t1, 0(t1)
    slli t2, a1, 2
    add  t2, t0, t2           # p   = &body[start]
    slli t3, t1, 2
    add  t3, t0, t3           # end = &body[len]
    bge  t2, t3, cs_none      # empty range
cs_loop:
    lw   t4, 0(t2)            # body[p]
    addi t2, t2, 4           # ++p  -- independent, fills the load-use slot
    beq  t4, a0, cs_found
    blt  t2, t3, cs_loop      # single loop branch, no separate jump
cs_none:
    li   a0, 0
    ret
cs_found:
    li   a0, 1
    ret

# ------------------------------------------------------------
# lfsr_next (OPTIMIZED): branchless tap application.
#   mask = (0 - lowbit) & 0xB400  -> taps when lowbit=1, else 0
# Inputs : a0 = state   Outputs: a0 = next value
# Changes: a0, t0, t1
# ------------------------------------------------------------
lfsr_next:
    andi t0, a0, 1             # low bit (0/1)
    srli a0, a0, 1
    neg  t0, t0               # 0 -> 0x00000000, 1 -> 0xFFFFFFFF
    li   t1, 0xB400
    and  t0, t0, t1           # mask
    xor  a0, a0, t0           # apply taps (no branch)
    ret
