
# ============================================================
# score.asm: score digits, HUD and game-over screen
# Grid: 32 x 32
# HUD: rows 0..5
# Score digits: 3 x 5 pixels, four digits
# Owner: Farida (issue #8)
#
# IMPORTANT:
# score is defined in main.asm.
# draw_cell and clear_screen are defined in display.asm.
# ============================================================

.eqv BG_COLOUR  0x00000000
.eqv WHITE      0x00FFFFFF
.eqv HUD_CELL   34          # y=1, x=2
.eqv GO_CELL    424         # y=13, x=8

.data
.align 2

place_vals:
    .word 1000, 100, 10, 1

.globl digit_buf
digit_buf:
    .byte 0, 0, 0, 0

# 3 x 5 font: five bytes per digit.
# Low three bits represent the pixels.
# Left pixel = bit 2.
font_3x5:
    .byte 7,5,5,5,7       # 0
    .byte 2,2,2,2,7       # 1
    .byte 7,1,7,4,7       # 2
    .byte 7,1,7,1,7       # 3
    .byte 5,5,7,1,1       # 4
    .byte 7,4,7,1,7       # 5
    .byte 7,4,7,5,7       # 6
    .byte 7,1,1,1,1       # 7
    .byte 7,5,7,5,7       # 8
    .byte 7,5,7,1,7       # 9

.text

.globl score_to_digits
.globl draw_digit
.globl draw_number
.globl draw_score
.globl draw_game_over
.globl draw_win

# ------------------------------------------------------------
# score_to_digits
# Converts score into four decimal digits.
# Inputs : a0 = score (0..9999)
# Outputs: digit_buf = thousands, hundreds, tens, units
# Changes: t0-t6
# ------------------------------------------------------------
score_to_digits:
    la   t3, place_vals
    la   t4, digit_buf
    li   t5, 0

std_next_place:
    li   t6, 4
    bge  t5, t6, std_done

    slli t0, t5, 2
    add  t0, t3, t0
    lw   t1, 0(t0)

    li   t2, 0

std_subtract:
    blt  a0, t1, std_store
    sub  a0, a0, t1
    addi t2, t2, 1
    j    std_subtract

std_store:
    add  t0, t4, t5
    sb   t2, 0(t0)
    addi t5, t5, 1
    j    std_next_place

std_done:
    ret

# ------------------------------------------------------------
# draw_digit
# Draws one 3 x 5 digit.
# Inputs : a0 = digit (0..9)
#          a1 = top-left cell index
#          a2 = lit pixel colour
# Outputs: none
# Changes: a0-a2, t0-t2, s0-s4
# Saves/restores: ra, s0-s4
# ------------------------------------------------------------
draw_digit:
    addi sp, sp, -24
    sw   ra, 20(sp)
    sw   s0, 16(sp)
    sw   s1, 12(sp)
    sw   s2, 8(sp)
    sw   s3, 4(sp)
    sw   s4, 0(sp)

    la   s0, font_3x5

    # Digit address = font + digit * 5
    slli t0, a0, 2
    add  t0, t0, a0
    add  s0, s0, t0

    mv   s1, a1
    mv   s2, a2

    li   s3, 0

dd_row:
    li   t0, 5
    bge  s3, t0, dd_done

    li   s4, 0

dd_col:
    li   t0, 3
    bge  s4, t0, dd_next_row

    add  t1, s0, s3
    lbu  t1, 0(t1)

    li   t2, 2
    sub  t2, t2, s4
    srl  t1, t1, t2
    andi t1, t1, 1

    # Cell index = starting cell + row*32 + column
    slli t0, s3, 5
    add  t0, t0, s4
    add  a0, s1, t0

    mv   a1, s2
    bnez t1, dd_draw
    li   a1, BG_COLOUR

dd_draw:
    jal  ra, draw_cell

    addi s4, s4, 1
    j    dd_col

dd_next_row:
    addi s3, s3, 1
    j    dd_row

dd_done:
    lw   s4, 0(sp)
    lw   s3, 4(sp)
    lw   s2, 8(sp)
    lw   s1, 12(sp)
    lw   s0, 16(sp)
    lw   ra, 20(sp)
    addi sp, sp, 24
    ret

# ------------------------------------------------------------
# draw_number
# Draws a four-digit number, with one-cell gaps.
# Inputs : a0 = value (0..9999)
#          a1 = first digit's cell index
#          a2 = lit colour
# Outputs: none
# Changes: a0-a2, t0-t2, s0-s2
# Saves/restores: ra, s0-s2
# ------------------------------------------------------------
draw_number:
    addi sp, sp, -16
    sw   ra, 12(sp)
    sw   s0, 8(sp)
    sw   s1, 4(sp)
    sw   s2, 0(sp)

    mv   s1, a1
    mv   s2, a2

    jal  ra, score_to_digits

    li   s0, 0

dn_loop:
    li   t0, 4
    bge  s0, t0, dn_done

    la   t1, digit_buf
    add  t1, t1, s0
    lbu  a0, 0(t1)

    # Each digit occupies four cells horizontally.
    slli t2, s0, 2
    add  a1, s1, t2
    mv   a2, s2

    jal  ra, draw_digit

    addi s0, s0, 1
    j    dn_loop

dn_done:
    lw   s2, 0(sp)
    lw   s1, 4(sp)
    lw   s0, 8(sp)
    lw   ra, 12(sp)
    addi sp, sp, 16
    ret

# ------------------------------------------------------------
# draw_score
# Draws current score in the HUD.
# Inputs : none (reads score from main.asm)
# Outputs: none
# Changes: a0-a2, t0-t2
# Saves/restores: ra
# ------------------------------------------------------------
draw_score:
    addi sp, sp, -4
    sw   ra, 0(sp)

    la   t0, score
    lw   a0, 0(t0)

    li   a1, HUD_CELL
    li   a2, WHITE

    jal  ra, draw_number

    lw   ra, 0(sp)
    addi sp, sp, 4
    ret

# ------------------------------------------------------------
# draw_game_over
# Clears screen and displays final score in the centre.
# Inputs : none (reads score from main.asm)
# Outputs: none
# Changes: a0-a2, t0-t2
# Saves/restores: ra
# ------------------------------------------------------------
draw_game_over:
    addi sp, sp, -8
    sw   ra, 4(sp)
    sw   s0, 0(sp)

    li   s0, 3                     # flash the screen a few times first
dgo_flash:
    beqz s0, dgo_show
    li   a0, 0x00550000            # dim red
    jal  ra, fill_screen
    li   a7, 32                    # sleep (ms)
    li   a0, 80
    ecall
    li   a0, BG_COLOUR
    jal  ra, fill_screen
    li   a7, 32
    li   a0, 60
    ecall
    addi s0, s0, -1
    j    dgo_flash

dgo_show:
    jal  ra, clear_screen

    la   t0, score
    lw   a0, 0(t0)

    li   a1, GO_CELL
    li   a2, WHITE

    jal  ra, draw_number

    lw   s0, 0(sp)
    lw   ra, 4(sp)
    addi sp, sp, 8
    ret

# ------------------------------------------------------------
# draw_win
# Victory screen: flashes green a few times, then shows the final
# score in green. Mirrors draw_game_over but signals a win.
# Inputs : none (reads score from main.asm)
# Outputs: none
# Changes: a0-a2, t0-t2 (through callees); saves/restores ra, s0
# ------------------------------------------------------------
draw_win:
    addi sp, sp, -8
    sw   ra, 4(sp)
    sw   s0, 0(sp)

    li   s0, 3                     # celebratory green flashes
dw_flash:
    beqz s0, dw_show
    li   a0, 0x00005500            # dim green
    jal  ra, fill_screen
    li   a7, 32                    # sleep (ms)
    li   a0, 80
    ecall
    li   a0, BG_COLOUR
    jal  ra, fill_screen
    li   a7, 32
    li   a0, 60
    ecall
    addi s0, s0, -1
    j    dw_flash

dw_show:
    jal  ra, clear_screen

    la   t0, score
    lw   a0, 0(t0)

    li   a1, GO_CELL
    li   a2, 0x0000FF00            # green number = you won
    jal  ra, draw_number

    lw   s0, 0(sp)
    lw   ra, 4(sp)
    addi sp, sp, 8
    ret
