# collision.asm — wall and self collision (Part 3 engine routine)
# Owner: Waasila (issue #6)

.globl check_wall, check_self

.text
# ------------------------------------------------------------
# check_wall
# Inputs : a1 = new head x, a2 = new head y (before wrapping)
# Outputs: a0 = 1 if outside 0..31, else 0
# Changes: TODO
# ------------------------------------------------------------
check_wall:
    # TODO (#6)
    ret

# ------------------------------------------------------------
# check_self: is a cell occupied by the snake body?
# Inputs : a0 = cell index, a1 = start slot (1 = skip head, 0 = whole body)
# Outputs: a0 = 1 if found, else 0
# Changes: TODO
# NOTE: pure computation (no ecall/mul/div) so it can be reused in Ripes
# ------------------------------------------------------------
check_self:
    # TODO (#6)
    ret
