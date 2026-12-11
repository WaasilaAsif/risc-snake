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
# Changes: TODO  (calls lfsr_next and check_self -> save ra on stack)
# Hint: cell = value & 1023
# ------------------------------------------------------------
spawn_food:
    # TODO (#7)
    ret
