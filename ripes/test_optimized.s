# Part 3 test harness — OPTIMIZED engine routines (issue #16)
# Rules: no ecall, no mul, no div. Fixed inputs. Run on Ripes 5-stage processor.
# Copy check_self + lfsr_next (optimized versions) below, call them with fixed inputs.
.data
snake_len:  .word 10
snake_body: .word 528, 527, 526, 525, 524, 523, 522, 521, 520, 519

.text
main:
    # TODO: call lfsr_next N times, call check_self with a hit and a miss case
end:
    j end
