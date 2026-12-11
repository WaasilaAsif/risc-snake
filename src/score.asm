# score.asm — score display and game-over screen
# Owner: Farida (issue #8)

.globl score_to_digits, draw_score, draw_game_over

.text
# ------------------------------------------------------------
# score_to_digits: split score into tens and ones
# Inputs : a0 = score (0..99)
# Outputs: a0 = tens, a1 = ones
# Changes: TODO
# NOTE: use repeated subtraction (no div) -> reusable in Ripes
# ------------------------------------------------------------
score_to_digits:
    # TODO (#8)
    ret

# ------------------------------------------------------------
# draw_score: draw digits with 3x5 pixel patterns (or score bar)
# Changes: TODO
# ------------------------------------------------------------
draw_score:
    # TODO (#8)
    ret

# ------------------------------------------------------------
# draw_game_over: red screen/border + score
# Changes: TODO
# ------------------------------------------------------------
draw_game_over:
    # TODO (#8)
    ret
