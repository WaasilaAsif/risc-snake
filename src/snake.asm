# ============================================================
# snake.asm: snake body array and movement (OPTIMIZED, issue #14)
# Grid is 32 x 32; cell index = y*32 + x (0..1023).
# Direction comes from the global snake_dir ('w'=up 'a'=left 's'=down 'd'=right).
#
# OPTIMIZATION (Part 2, #14): the baseline shifted every body element each
# frame (O(n) hot loop). This version is a CIRCULAR BUFFER: move_snake just
# advances a head pointer and writes one cell (O(1), no loop). The baseline
# lives in git tag v1.0-baseline; this is v2.0-optimized.
#
# Representation:
#   snake_head = array slot of the head.
#   Body occupies slots  head, head-1, ... head-(len-1)  (mod 1024).
#   So the k-th segment from the head (0 = head) is at slot (head-k) & 1023.
#   Growth is implicit: incrementing snake_len keeps one extra (old tail) slot.
# Owner: Waasila (issues #5 baseline, #14 optimized)
# ============================================================

.globl snake_body, snake_len, snake_head, init_snake, move_snake

.eqv GRID_W     32
.eqv WRAP       1023           # mask for "mod 1024" (buffer is a power of two)
.eqv START_HEAD 528            # middle cell: y=16, x=16 -> 16*32 + 16

.data
snake_len:  .word 3            # number of occupied segments
snake_head: .word 2            # array slot holding the head
snake_body: .space 4096        # 1024 words: cell indices (circular buffer)

.text

# ------------------------------------------------------------
# init_snake: length-3 snake in the middle, laid head-first toward the left.
#   head slot = 2: body[2]=528 (head), body[1]=527, body[0]=526 (tail).
# Inputs : none
# Outputs: snake_len=3, snake_head=2, snake_body[0..2] set
# Changes: t0, t1
# ------------------------------------------------------------
init_snake:
    la   t0, snake_len
    li   t1, 3
    sw   t1, 0(t0)             # length = 3

    la   t0, snake_head
    li   t1, 2
    sw   t1, 0(t0)             # head slot = 2

    la   t0, snake_body
    li   t1, START_HEAD
    sw   t1, 8(t0)             # body[2] = head  (528)
    addi t1, t1, -1
    sw   t1, 4(t0)             # body[1]         (527)
    addi t1, t1, -1
    sw   t1, 0(t0)             # body[0] = tail  (526)
    ret

# ------------------------------------------------------------
# move_snake: O(1) move. Advance the head pointer by one slot and write the
#             new head cell (old head cell + direction delta). No shifting.
#   Leaf routine: uses only temporaries and makes no calls, so it needs no
#   stack frame (dropping the baseline's save/restore is part of the win).
# Inputs : none
# Outputs: a0 = new head index, a1 = new head x, a2 = new head y
# Changes: a0-a2, t0-t6
# ------------------------------------------------------------
move_snake:
    la   t0, snake_head
    lw   t1, 0(t0)            # t1 = head slot
    la   t2, snake_body       # t2 = base
    slli t3, t1, 2
    add  t3, t2, t3           # t3 = &body[head]
    lw   t4, 0(t3)            # t4 = old head cell

    la   t5, snake_dir        # direction delta -> t6
    lw   t5, 0(t5)
    li   t6, 'd'
    beq  t5, t6, mr_right
    li   t6, 'a'
    beq  t5, t6, mr_left
    li   t6, 'w'
    beq  t5, t6, mr_up
    li   t6, 's'
    beq  t5, t6, mr_down
    li   t6, 0                # unknown direction: no movement
    j    mr_apply
mr_right:
    li   t6, 1
    j    mr_apply
mr_left:
    li   t6, -1
    j    mr_apply
mr_up:
    li   t6, -GRID_W
    j    mr_apply
mr_down:
    li   t6, GRID_W

mr_apply:
    add  t4, t4, t6           # new head cell
    addi t1, t1, 1            # new head slot = (head + 1) mod 1024
    andi t1, t1, WRAP
    la   t0, snake_head
    sw   t1, 0(t0)            # store advanced head slot
    slli t3, t1, 2
    add  t3, t2, t3           # &body[new head]
    sw   t4, 0(t3)            # body[new head] = new head cell

    mv   a0, t4               # a0 = index
    andi a1, t4, 31           # a1 = x = index mod 32
    srli a2, t4, 5            # a2 = y = index / 32
    ret
