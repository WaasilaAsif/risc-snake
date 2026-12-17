# ============================================================
# collision.asm: wall and self collision (Part 3 engine routines)
# Grid is 32 x 32 (valid x,y are 0..31). Snake body is snake_body[0..len-1].
# Owner: Waasila (issue #6)
# ============================================================

.globl check_wall, check_self

.text
# ------------------------------------------------------------
# check_wall: did the head leave the 32x32 grid?
# Inputs : a1 = new head x, a2 = new head y (before any wrapping)
# Outputs: a0 = 1 if x or y is outside 0..31, else 0
# Changes: a0, t0
# ------------------------------------------------------------
check_wall:
    li   a0, 1
    bltz a1, cw_out            # x < 0
    bltz a2, cw_out            # y < 0
    li   t0, 31
    bgt  a1, t0, cw_out        # x > 31
    bgt  a2, t0, cw_out        # y > 31
    li   a0, 0                 # inside the grid
cw_out:
    ret

# ------------------------------------------------------------
# check_self: is a cell occupied by the snake body? (circular-buffer aware)
#   Segment k from the head (0 = head) lives at slot (snake_head - k) & 1023.
# Inputs : a0 = cell index to test
#          a1 = start offset from head (1 = skip head, 0 = whole body)
# Outputs: a0 = 1 if the cell matches a body segment, else 0
# Changes: a0, t0-t5
# NOTE: pure computation (no ecall/mul/div). slli/andi are shifts/masks, not
#       multiplies, so they are allowed. A standalone linear copy used for the
#       Ripes Part-3 CPI measurement lives in ripes/test_*.s.
# ------------------------------------------------------------
check_self:
    la   t0, snake_body        # t0 = base of body array
    la   t1, snake_head
    lw   t1, 0(t1)             # t1 = head slot
    la   t2, snake_len
    lw   t2, 0(t2)             # t2 = length
    mv   t3, a1                # t3 = k = start offset from head
cself_loop:
    bge  t3, t2, cself_none    # scanned every segment -> not found
    sub  t4, t1, t3            # slot = head - k
    andi t4, t4, 1023          #        (mod 1024)
    slli t4, t4, 2             # byte offset = slot*4
    add  t4, t0, t4            # &body[slot]
    lw   t5, 0(t4)             # body[slot]
    beq  t5, a0, cself_found   # matches the tested cell?
    addi t3, t3, 1
    j    cself_loop
cself_found:
    li   a0, 1
    ret
cself_none:
    li   a0, 0
    ret
