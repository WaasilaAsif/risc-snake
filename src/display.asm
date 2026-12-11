# display.asm — drawing procedures
# Owner: Farida (issue #3)
.eqv DISPLAY 0x10040000

.globl draw_pixel, clear_screen, draw_cell

.text
# ------------------------------------------------------------
# draw_pixel  (starter code from brief)
# Inputs : a0 = x, a1 = y, a2 = colour 0x00RRGGBB
# Outputs: none
# Changes: t0, t1
# ------------------------------------------------------------
draw_pixel:
    li   t0, DISPLAY
    slli t1, a1, 5          # t1 = y * 32
    add  t1, t1, a0         # t1 = y * 32 + x
    slli t1, t1, 2          # 4 bytes per pixel
    add  t0, t0, t1
    sw   a2, 0(t0)
    ret

# ------------------------------------------------------------
# draw_cell: colour a cell given its index (y*32 + x)
# Inputs : a0 = cell index, a1 = colour
# Changes: TODO
# ------------------------------------------------------------
draw_cell:
    # TODO (#3)
    ret

# ------------------------------------------------------------
# clear_screen: fill all 1024 cells with background colour
# Changes: TODO
# ------------------------------------------------------------
clear_screen:
    # TODO (#3)
    ret
