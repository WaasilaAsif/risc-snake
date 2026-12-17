# ============================================================
# display.asm: drawing procedures for the 32 x 32 bitmap grid
# Bitmap Display settings: unit 8x8, display 256x256, base 0x10040000 (heap)
# Cell index = y * 32 + x (0..1023); pixel address = DISPLAY + index * 4
# Owner: Farida (issue #3)
# ============================================================

.eqv DISPLAY    0x10040000
.eqv BG_COLOUR  0x00000000
.eqv CELLS      1024

.text

# ------------------------------------------------------------
# draw_cell: paint one grid cell with a colour
# Inputs : a0 = cell index (y*32 + x), 0..1023
#          a1 = colour (0x00RRGGBB)
# Outputs: none
# Changes: t0, t1
# ------------------------------------------------------------
.globl draw_cell
draw_cell:
    li   t0, DISPLAY
    slli t1, a0, 2              # byte offset = index * 4
    add  t0, t0, t1
    sw   a1, 0(t0)
    ret

# ------------------------------------------------------------
# clear_screen: paint all 1024 cells with the background colour
# Inputs : none
# Outputs: none
# Changes: a0, a1, t0-t2 (through draw_cell); saves/restores ra, s0
# ------------------------------------------------------------
.globl clear_screen
clear_screen:
    addi sp, sp, -8
    sw   ra, 4(sp)
    sw   s0, 0(sp)
    li   s0, 0                  # s0 = cell counter
cs_loop:
    li   t2, CELLS
    bge  s0, t2, cs_done
    mv   a0, s0                 # cell index
    li   a1, BG_COLOUR
    jal  ra, draw_cell
    addi s0, s0, 1
    j    cs_loop
cs_done:
    lw   s0, 0(sp)
    lw   ra, 4(sp)
    addi sp, sp, 8
    ret