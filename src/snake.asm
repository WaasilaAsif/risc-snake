# snake.asm — snake body array and movement
# Owner: Waasila (issue #5)

.globl snake_body, snake_len, init_snake, move_snake

.data
.globl snake_body, snake_len
snake_len:  .word 3
snake_body: .space 4096        # 1024 words: cell indices, head at [0]

.text
# ------------------------------------------------------------
# init_snake: length 3 in the middle of the grid, moving right
# Changes: TODO
# ------------------------------------------------------------
init_snake:
    # TODO (#5)
    ret

# ------------------------------------------------------------
# move_snake: shift body back one slot, write new head from snake_dir
# Inputs : none   Outputs: a0 = new head index, a1 = new head x, a2 = new head y
# Changes: TODO   (must save ra/s-registers on stack — stack requirement)
# NOTE: baseline = shift-array version. Optimized version (#14) = circular buffer.
# ------------------------------------------------------------
move_snake:
    # TODO (#5)
    ret
