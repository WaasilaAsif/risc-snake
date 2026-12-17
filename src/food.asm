# food.asm — random food placement
# Owner: Waasila (issue #7)

.globl lfsr_next, spawn_food

.data
.globl lfsr_state
lfsr_state: .word 0xACE1       # must never be 0

.text
# ------------------------------------------------------------
# lfsr_next  (starter code from brief)
# Inputs : a0 = state (non-zero)
# Outputs: a0 = next pseudo-random 16-bit value
# Changes: t0, t1, a0
# ------------------------------------------------------------
lfsr_next:
    andi t0, a0, 1
    srli a0, a0, 1
    beqz t0, lfsr_done
    li   t1, 0xB400
    xor  a0, a0, t1
lfsr_done:
    ret

# ------------------------------------------------------------
# spawn_food: pick a random cell not on the snake, store in food_cell
# Inputs : none   Outputs: food_cell = chosen cell index (0..1023)
# Changes: a0, a1, t0, t1, s0; saves/restores ra, s0
#          (calls lfsr_next and check_self -> save ra on stack)
# Hint: cell = value & 1023
# ------------------------------------------------------------
spawn_food:
    addi sp, sp, -8
    sw   ra, 4(sp)
    sw   s0, 0(sp)

sf_retry:
    la   t0, lfsr_state
    lw   a0, 0(t0)
    jal  ra, lfsr_next         # a0 = next pseudo-random value
    la   t0, lfsr_state
    sw   a0, 0(t0)             # persist state so each call differs

    andi s0, a0, 1023          # s0 = candidate cell = value & 1023

    li   t1, 192               # cells 0..191 are the HUD band (rows 0..5):
    blt  s0, t1, sf_retry      # the score is drawn over them, so food there
                               # is invisible -> pick another cell

    mv   a0, s0                # check_self(cell, whole body)
    li   a1, 0
    jal  ra, check_self
    bnez a0, sf_retry          # cell is on the snake -> pick again

    la   t0, food_cell
    sw   s0, 0(t0)             # store accepted cell

    lw   s0, 0(sp)
    lw   ra, 4(sp)
    addi sp, sp, 8
    ret
