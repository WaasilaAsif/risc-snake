# ============================================================
# snake.asm: snake body array and movement (BASELINE)
# Grid is 32 x 32; cell index = y*32 + x (0..1023); head at snake_body[0].
# Direction comes from the global snake_dir ('w'=up 'a'=left 's'=down 'd'=right).
# This is the shift-every-element baseline. Optimized in #14 (circular buffer).
# Owner: Waasila (issue #5)
# ============================================================

.globl snake_body, snake_len, init_snake, move_snake

.eqv GRID_W     32
.eqv START_HEAD 528            # middle cell: y=16, x=16 -> 16*32 + 16

.data
.globl snake_body, snake_len
snake_len:  .word 3
snake_body: .space 4096        # 1024 words: cell indices, head at [0]

.text

# ------------------------------------------------------------
# init_snake: place a length-3 snake in the middle of the grid.
#   Body laid out head-first toward the left so it reads as moving right:
#   [0]=528 (head), [1]=527, [2]=526.
# Inputs : none
# Outputs: snake_len = 3, snake_body[0..2] set
# Changes: t0, t1
# ------------------------------------------------------------
init_snake:
    la   t0, snake_len
    li   t1, 3
    sw   t1, 0(t0)             # length = 3

    la   t0, snake_body
    li   t1, START_HEAD
    sw   t1, 0(t0)             # body[0] = head  (528)
    addi t1, t1, -1
    sw   t1, 4(t0)             # body[1]         (527)
    addi t1, t1, -1
    sw   t1, 8(t0)             # body[2]         (526)
    ret

# ------------------------------------------------------------
# move_snake: shift the body back one slot, then write a new head
#             one cell further in the current snake_dir.
# Inputs : none
# Outputs: a0 = new head index, a1 = new head x, a2 = new head y
# Changes: a0-a2, t0-t5; saves/restores ra, s0, s1 (stack requirement)
# ------------------------------------------------------------
move_snake:
    addi sp, sp, -12
    sw   ra, 8(sp)
    sw   s0, 4(sp)
    sw   s1, 0(sp)

    la   s0, snake_body        # s0 = base of body array
    la   t0, snake_len
    lw   s1, 0(t0)             # s1 = length

    # --- shift: body[i] = body[i-1] for i = len-1 down to 1 ---
    addi t1, s1, -1            # t1 = i = len-1
ms_shift:
    blez t1, ms_newhead        # stop once i reaches 0 (keep old head in body[0])
    slli t2, t1, 2             # t2 = i*4
    add  t3, s0, t2            # t3 = &body[i]
    lw   t4, -4(t3)            # t4 = body[i-1]
    sw   t4, 0(t3)             # body[i] = body[i-1]
    addi t1, t1, -1
    j    ms_shift

    # --- compute new head from old head + direction delta ---
ms_newhead:
    lw   t0, 0(s0)             # t0 = old head (body[0], untouched by shift)

    la   t1, snake_dir
    lw   t1, 0(t1)
    li   t2, 'd'
    beq  t1, t2, ms_right
    li   t2, 'a'
    beq  t1, t2, ms_left
    li   t2, 'w'
    beq  t1, t2, ms_up
    li   t2, 's'
    beq  t1, t2, ms_down
    li   t5, 0                 # unknown direction: no movement
    j    ms_apply
ms_right:
    li   t5, 1                 # x + 1
    j    ms_apply
ms_left:
    li   t5, -1                # x - 1
    j    ms_apply
ms_up:
    li   t5, -GRID_W           # y - 1
    j    ms_apply
ms_down:
    li   t5, GRID_W            # y + 1

ms_apply:
    add  t0, t0, t5            # new head index
    sw   t0, 0(s0)             # body[0] = new head

    mv   a0, t0                # a0 = index
    andi a1, t0, 31            # a1 = x = index mod 32  (32 is power of two)
    srli a2, t0, 5             # a2 = y = index / 32

    lw   s1, 0(sp)
    lw   s0, 4(sp)
    lw   ra, 8(sp)
    addi sp, sp, 12
    ret
