# input.asm — keyboard MMIO
# Owner: Farida (issue #4)
.eqv KEY_CTRL 0xFFFF0000

.globl read_key, update_direction

.text
# ------------------------------------------------------------
# read_key  (starter code from brief)
# Inputs : none
# Outputs: a0 = ASCII code of key, or 0 if no key waiting
# Changes: t0, t1, a0
# ------------------------------------------------------------
read_key:
    li   t0, KEY_CTRL
    lw   t1, 0(t0)
    andi t1, t1, 1
    beqz t1, no_key
    lw   a0, 4(t0)
    ret
no_key:
    li   a0, 0
    ret

# ------------------------------------------------------------
# update_direction: set snake_dir from key; ignore reverse moves
# Inputs : a0 = key (0 = none)
# Changes: TODO
# ------------------------------------------------------------
update_direction:
    # TODO (#4): w<->s and a<->d are reverses; ignore other keys
    ret
