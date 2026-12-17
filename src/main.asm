# ============================================================
# main.asm: entry point, game loop, game over, restart
# Grid 32 x 32; cell index = y*32 + x. Head at snake_body[0].
# Wires together: snake, collision, food, input, display, score.
# Owner: Waasila (issue #9)
# ============================================================
.eqv DISPLAY       0x10040000
.eqv SNAKE_COLOUR  0x0000FF00      # green body
.eqv HEAD_COLOUR   0x00FFFF00      # yellow head
.eqv FOOD_COLOUR   0x00FF0000      # red food
.eqv START_DIR     'd'             # start moving right
.eqv START_DELAY   150             # initial frame delay (ms)
.eqv MIN_DELAY     60              # fastest the game gets
.eqv DELAY_STEP    10              # speed-up per food eaten
.eqv SLEEP         32              # ecall service: sleep a0 ms

.globl main
.data
.globl snake_dir, food_cell, score, frame_delay
snake_dir:   .word 'd'        # current direction: 'w','a','s','d'
food_cell:   .word 0          # cell index of food
score:       .word 0
frame_delay: .word 150        # ms passed to ecall 32; lowered as score rises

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

    jal  ra, clear_screen
    jal  ra, spawn_food            # first food (needs snake initialised)
    # fall through into game_loop

# ------------------------------------------------------------
# game_loop: read input -> update state -> draw -> wait.
#   s0 = new head index, s1 = old tail cell (kept for growth).
# Inputs : none   Outputs: none (jumps to game_over on a collision)
# Changes: a0-a2, t0-t5, s0-s4 (all through saved-register callees)
# ------------------------------------------------------------
game_loop:
    # --- 1. input ---
    jal  ra, update_direction      # may change snake_dir

    # --- 2. remember current tail before moving (needed if we grow) ---
    la   t0, snake_len
    lw   t1, 0(t0)
    addi t1, t1, -1                # len-1
    slli t1, t1, 2
    la   t2, snake_body
    add  t1, t2, t1
    lw   s1, 0(t1)                 # s1 = old tail cell

    # --- 3. move ---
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

    # grow: append old tail at body[len], length++
    la   t0, snake_len
    lw   t1, 0(t0)                 # current len
    slli t2, t1, 2
    la   t3, snake_body
    add  t2, t3, t2
    sw   s1, 0(t2)                 # body[len] = old tail
    addi t1, t1, 1
    sw   t1, 0(t0)                 # snake_len++

    la   t0, score                 # score++
    lw   t1, 0(t0)
    addi t1, t1, 1
    sw   t1, 0(t0)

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

    la   t0, food_cell             # draw food
    lw   a0, 0(t0)
    li   a1, FOOD_COLOUR
    jal  ra, draw_cell

    la   s3, snake_body            # draw body cells 0..len-1
    la   t0, snake_len
    lw   s4, 0(t0)
    li   s2, 0
gl_body:
    bge  s2, s4, gl_body_done
    slli t0, s2, 2
    add  t0, s3, t0
    lw   a0, 0(t0)
    li   a1, SNAKE_COLOUR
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
