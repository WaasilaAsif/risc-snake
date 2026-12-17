
# ============================================================
# input.asm: keyboard input and snake direction handling
# Keyboard MMIO: control 0xFFFF0000, data 0xFFFF0004
# Directions: 'w' = up, 'a' = left, 's' = down, 'd' = right
# Reverse directions are ignored.
# Owner: Farida (issue #4)
# ============================================================

.eqv KEY_CTRL 0xFFFF0000

.text

# ------------------------------------------------------------
# read_key
# Inputs : none
# Outputs: a0 = ASCII key, or 0 if no key is waiting
# Changes: a0, t0, t1
# ------------------------------------------------------------
.globl read_key
read_key:
    li   t0, KEY_CTRL
    lw   t1, 0(t0)
    andi t1, t1, 1
    beqz t1, rk_none
    lw   a0, 4(t0)
    ret

rk_none:
    li   a0, 0
    ret

# ------------------------------------------------------------
# update_direction
# Reads one key and changes snake_dir if the turn is valid.
# Inputs : none
# Outputs: snake_dir may change
# Changes: a0, a1, t0, t1, t2, ra
# ------------------------------------------------------------
.globl update_direction
update_direction:
    addi sp, sp, -4
    sw   ra, 0(sp)

    jal  ra, read_key
    beqz a0, ud_done

    # Convert uppercase letters to lowercase
    ori  a0, a0, 0x20

    li   t0, 'w'
    beq  a0, t0, ud_up

    li   t0, 'a'
    beq  a0, t0, ud_left

    li   t0, 's'
    beq  a0, t0, ud_down

    li   t0, 'd'
    beq  a0, t0, ud_right

    j    ud_done

# W is invalid when current direction is S
ud_up:
    li   t1, 's'
    j    ud_check

# A is invalid when current direction is D
ud_left:
    li   t1, 'd'
    j    ud_check

# S is invalid when current direction is W
ud_down:
    li   t1, 'w'
    j    ud_check

# D is invalid when current direction is A
ud_right:
    li   t1, 'a'

ud_check:
    la   t0, snake_dir
    lw   t2, 0(t0)

    beq  t2, t1, ud_done
    sw   a0, 0(t0)

ud_done:
    lw   ra, 0(sp)
    addi sp, sp, 4
    ret
