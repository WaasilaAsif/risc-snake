# main.asm — entry point, game loop, game over, restart
# Owner: Waasila (issue #9)
.eqv DISPLAY 0x10040000

.globl main
.data
.globl snake_dir, food_cell, score, frame_delay
snake_dir:   .word 'd'        # current direction: 'w','a','s','d'
food_cell:   .word 0          # cell index of food
score:       .word 0
frame_delay: .word 150        # ms passed to ecall 32; lowered as score rises

.text
main:
    # TODO (#9): init_snake, clear_screen, spawn_food, reset score/delay
    # then fall into game_loop

# ------------------------------------------------------------
# game_loop: read input -> update state -> draw -> wait
# Inputs : none   Outputs: none (jumps to game_over)
# Changes: TODO
# ------------------------------------------------------------
game_loop:
    # 1. read_key -> update_direction
    # 2. move_snake -> check_wall / check_self -> game_over if hit
    # 3. head == food_cell ? grow, score++, spawn_food, speed up
    # 4. draw (snake, food)
    # 5. li a7, 32 ; lw a0, frame_delay ; ecall
    j game_loop

# ------------------------------------------------------------
# game_over: show score, wait for 'r', restart
# ------------------------------------------------------------
game_over:
    # TODO (#8/#9)
    j main
