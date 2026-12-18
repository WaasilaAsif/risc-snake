# ============================================================
# main.asm: entry point, game loop, game over, restart
# Grid 32 x 32; cell index = y*32 + x. Snake stored as a circular buffer
# (see snake.asm): head is at slot snake_head, segment k at (snake_head-k)&1023.
# Wires together: snake, collision, food, input, display, score.
# Owner: Waasila (issue #9)
# ============================================================
.eqv DISPLAY       0x10040000
.eqv SNAKE_COLOUR  0x0000FF00      # green body
.eqv HEAD_COLOUR   0x00FFFF00      # yellow head
.eqv FOOD_COLOUR   0x00FF0000      # red food
.eqv FOOD_PULSE    0x00FF8000      # orange food (alternate pulse frame)
.eqv START_DIR     'd'             # start moving right
.eqv START_DELAY   150             # initial frame delay (ms)
.eqv MIN_DELAY     60              # fastest the game gets
.eqv DELAY_STEP    10              # speed-up per food eaten
.eqv WIN_SCORE     50              # reach this score and you win (tunable)
.eqv SLEEP         32              # ecall service: sleep a0 ms

.globl main
.data
.globl snake_dir, food_cell, score, frame_delay
snake_dir:   .word 'd'        # current direction: 'w','a','s','d'
food_cell:   .word 0          # cell index of food
score:       .word 0
frame_delay: .word 150        # ms passed to ecall 32; lowered as score rises
frame_count: .word 0          # animation clock: +1 per drawn frame (food pulse)

.text
# ------------------------------------------------------------
# main: (re)initialise all game state, then fall into game_loop.
# ------------------------------------------------------------
main:
    jal  ra, init_snake            # length-3 snake in the middle

    la   t0, snake_dir             # reset direction -> right
    li   t1, START_DIR
    sw   t1, 0(t0)

    la   t0, score                 # reset score
    sw   zero, 0(t0)

    la   t0, frame_delay           # reset speed
    li   t1, START_DELAY
    sw   t1, 0(t0)

    la   t0, frame_count           # reset animation clock
    sw   zero, 0(t0)

    jal  ra, clear_screen
    jal  ra, spawn_food            # first food (needs snake initialised)

    jal  ra, start_screen          # 3-2-1 countdown before play
    # fall through into game_loop

# ------------------------------------------------------------
# game_loop: read input -> update state -> draw -> wait.
#   s0 = new head index; s2 = draw counter, s3 = head slot, s4 = len, s5 = base.
# Inputs : none   Outputs: none (jumps to game_over on a collision)
# Changes: a0-a2, t0-t5, s0,s2-s5 (all through saved-register callees)
# ------------------------------------------------------------
game_loop:
    # --- 1. input ---
    jal  ra, update_direction      # may change snake_dir

    # --- 2. move (circular buffer: O(1), nothing to remember) ---
    jal  ra, move_snake            # a0=head idx, a1=x, a2=y
    mv   s0, a0                    # keep head index (a1/a2 stay for check_wall)

    # --- 4. collisions -> game over ---
    jal  ra, check_wall            # reads a1,a2
    bnez a0, game_over

    mv   a0, s0                    # test new head against body[1..]
    li   a1, 1
    jal  ra, check_self
    bnez a0, game_over

    # --- 5. eat? ---
    la   t0, food_cell
    lw   t1, 0(t0)
    bne  s0, t1, gl_draw           # head != food -> no growth

    # grow: with a circular buffer, keeping the old tail is implicit --
    # just increment the length (one more slot stays occupied).
    la   t0, snake_len
    lw   t1, 0(t0)
    addi t1, t1, 1
    sw   t1, 0(t0)                 # snake_len++

    la   t0, score                 # score++
    lw   t1, 0(t0)
    addi t1, t1, 1
    sw   t1, 0(t0)

    li   t2, WIN_SCORE             # reached the target? -> you win
    bge  t1, t2, game_win

    la   t0, frame_delay           # speed up (clamped at MIN_DELAY)
    lw   t1, 0(t0)
    addi t1, t1, -DELAY_STEP
    li   t2, MIN_DELAY
    bge  t1, t2, gl_store_delay
    li   t1, MIN_DELAY
gl_store_delay:
    sw   t1, 0(t0)

    jal  ra, spawn_food            # new food off the snake

    # --- 6. draw frame: clear, food, whole body, score ---
gl_draw:
    jal  ra, clear_screen

    la   t0, frame_count           # advance the animation clock one tick
    lw   t1, 0(t0)
    addi t1, t1, 1
    sw   t1, 0(t0)

    la   t0, food_cell             # draw food, pulsing red <-> orange
    lw   a0, 0(t0)
    la   t1, frame_count
    lw   t1, 0(t1)
    andi t1, t1, 2                 # toggle every 2 frames
    bnez t1, gl_food_hot
    li   a1, FOOD_COLOUR
    j    gl_food_draw
gl_food_hot:
    li   a1, FOOD_PULSE
gl_food_draw:
    jal  ra, draw_cell

    la   s5, snake_body            # draw segments k = 0..len-1
    la   t0, snake_head
    lw   s3, 0(t0)                 # s3 = head slot
    la   t0, snake_len
    lw   s4, 0(t0)                 # s4 = len
    li   s2, 0                     # s2 = k
gl_body:
    bge  s2, s4, gl_body_done
    sub  t0, s3, s2               # slot = (head - k) & 1023
    andi t0, t0, 1023
    slli t0, t0, 2
    add  t0, s5, t0
    lw   a0, 0(t0)                 # a0 = cell index of segment k
    # gradient glow: bright green near the head, fading toward the tail.
    slli t1, s2, 3                 # 8 * k
    li   t2, 255
    sub  t2, t2, t1                # g = 255 - 8k
    li   t1, 72                    # floor so the tail never goes black
    bge  t2, t1, gl_grad_ok
    li   t2, 72
gl_grad_ok:
    slli a1, t2, 8                 # base colour = 0x0000GG00 (green)
    andi t1, s2, 1                 # checker: tint every other segment
    beqz t1, gl_cell_draw
    srli t3, t2, 1                 # add half-intensity blue -> teal stripe
    or   a1, a1, t3
gl_cell_draw:
    jal  ra, draw_cell
    addi s2, s2, 1
    j    gl_body
gl_body_done:
    mv   a0, s0                    # repaint head in its own colour
    li   a1, HEAD_COLOUR
    jal  ra, draw_cell

    jal  ra, draw_score            # HUD score

    # --- 7. wait one frame ---
    li   a7, SLEEP
    la   t0, frame_delay
    lw   a0, 0(t0)
    ecall

    j    game_loop

# ------------------------------------------------------------
# game_win: hit the target score. Show the win screen, then share the
# same 'r' wait loop as game_over so a win restarts too.
# ------------------------------------------------------------
game_win:
    jal  ra, draw_win
    j    go_wait

# ------------------------------------------------------------
# game_over: show final score, wait for 'r', restart.
# ------------------------------------------------------------
game_over:
    jal  ra, draw_game_over

go_wait:
    jal  ra, read_key
    ori  a0, a0, 0x20              # fold to lowercase (0 stays harmless)
    li   t0, 'r'
    beq  a0, t0, main             # restart

    li   a7, SLEEP                 # brief idle so we do not busy-spin
    li   a0, 50
    ecall
    j    go_wait

# ------------------------------------------------------------
# start_screen: 3 -> 2 -> 1 countdown before play begins.
# Uses the 3x5 digit font (draw_digit) centred on the grid.
# Inputs : none   Outputs: none
# Changes: a0-a2, t0 (through callees); saves/restores ra, s0
# ------------------------------------------------------------
start_screen:
    addi sp, sp, -8
    sw   ra, 4(sp)
    sw   s0, 0(sp)

    li   s0, 3                     # count from 3 down to 1
ss_loop:
    beqz s0, ss_done
    jal  ra, clear_screen
    mv   a0, s0                    # digit = current count
    li   a1, 431                   # top-left cell (y=13, x=15): centred-ish
    li   a2, 0x0000FFFF            # cyan
    jal  ra, draw_digit
    li   a7, SLEEP                 # hold the number on screen
    li   a0, 500
    ecall
    addi s0, s0, -1
    j    ss_loop
ss_done:
    jal  ra, clear_screen
    lw   s0, 0(sp)
    lw   ra, 4(sp)
    addi sp, sp, 8
    ret
