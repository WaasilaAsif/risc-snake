#!/usr/bin/env bash
# Creates labels + all issues with the gh CLI. Run from inside the cloned repo:
#   WAASILA_GH=your-username FARIDA_GH=her-username ./scripts/create_issues.sh
# Run once, on a repo with no issues/PRs yet, so numbers match ISSUES.md.
set -euo pipefail
: "${WAASILA_GH:?set WAASILA_GH}"
: "${FARIDA_GH:?set FARIDA_GH}"

for l in setup:BFD4F2 part1:0E8A16 part2:1D76DB part3:5319E7 report:FBCA04; do
  gh label create "${l%%:*}" --color "${l##*:}" --force >/dev/null
done

gh issue create --title '#1 Repo setup + coding conventions' --label setup --assignee "$WAASILA_GH" --body 'Push skeleton, protect `main`, add Farida as collaborator. Both read README §6 and agree on cell index, colours, register rules and shared `.data` labels.

Blocked by: none

**Done when:**
- [ ] Repo on GitHub with skeleton
- [ ] README §6 conventions agreed by both'
gh issue create --title '#2 Verify RARS + Bitmap + Keyboard MMIO on both laptops' --label setup --assignee "$FARIDA_GH" --body 'Install Java + RARS v1.6 on both Windows laptops. Write a throwaway test that draws one pixel and echoes a key, using README §5 settings. Note any setup quirks in README §4.

Blocked by: none

**Done when:**
- [ ] Pixel shows at correct place on both laptops
- [ ] Key press read via MMIO
- [ ] Quirks documented'
gh issue create --title '#3 Display procedures: draw_cell, clear_screen' --label part1 --assignee "$FARIDA_GH" --body 'Implement in `src/display.asm`. draw_cell takes a cell index (y*32+x), so no multiply needed.

Blocked by: #1

**Done when:**
- [ ] Header comment on each procedure
- [ ] clear_screen fills all 1024 cells
- [ ] Works with Assemble-all-files'
gh issue create --title '#4 Input: update_direction with no-reverse rule' --label part1 --assignee "$FARIDA_GH" --body 'Implement in `src/input.asm` using read_key. Ignore keys that reverse direction (w↔s, a↔d) and non-WASD keys (except '\''r'\'' handled in game over).

Blocked by: #1

**Done when:**
- [ ] Reverse key ignored
- [ ] Header comments'
gh issue create --title '#5 Snake body array: init_snake + move_snake (shift version)' --label part1 --assignee "$WAASILA_GH" --body 'Implement in `src/snake.asm`. This is the BASELINE (shift every element). Keep it simple; it is optimized later in #14. move_snake must save ra/s-regs on the stack (stack requirement).

Blocked by: #1

**Done when:**
- [ ] Snake of length 3 appears and moves
- [ ] Stack save/restore present
- [ ] Header comments'
gh issue create --title '#6 Collision: check_wall + check_self' --label part1 --assignee "$WAASILA_GH" --body 'Implement in `src/collision.asm`. check_self must be pure computation (no ecall/mul/div) so it can go into Ripes in Part 3.

Blocked by: #5

**Done when:**
- [ ] Game ends on wall hit
- [ ] Game ends on self hit
- [ ] No ecall/mul/div inside check_self'
gh issue create --title '#7 Food: spawn_food using lfsr_next' --label part1 --assignee "$WAASILA_GH" --body 'Implement in `src/food.asm`. cell = lfsr value & 1023; retry if check_self says it is on the snake.

Blocked by: #6

**Done when:**
- [ ] Food never spawns on the body
- [ ] Different positions each time'
gh issue create --title '#8 Score display + game-over screen' --label part1 --assignee "$FARIDA_GH" --body 'Implement in `src/score.asm`. score_to_digits by repeated subtraction (no div). Draw digits as small pixel patterns or a score bar.

Blocked by: #3

**Done when:**
- [ ] Score visible during play
- [ ] Game-over screen shows score
- [ ] No div used'
gh issue create --title '#9 Main game loop + grow + speed-up + restart' --label part1 --assignee "$WAASILA_GH" --body 'Implement `game_loop` in `src/main.asm`: read input → update → draw → ecall 32 wait. Eat → grow, score++, spawn_food, lower frame_delay (min ~60 ms). '\''r'\'' restarts after game over.

Blocked by: #3, #4, #5, #6, #7, #8

**Done when:**
- [ ] Full game playable start to restart
- [ ] All 4+ procedures called with jal/ret'
gh issue create --title '#10 Code review: header comments + requirement checklist' --label part1 --assignee "$FARIDA_GH" --body 'Go through every procedure: inputs/outputs/registers-changed header correct. Tick every row of README §2.

Blocked by: #9

**Done when:**
- [ ] Every procedure has a correct header
- [ ] README §2 checklist all satisfied'
gh issue create --title '#11 Tag v1.0-baseline + gameplay screenshots' --label part1 --assignee "$FARIDA_GH" --body '`git tag v1.0-baseline && git push --tags`. Take screenshots of gameplay, eating, game over, restart into docs/screenshots/.

Blocked by: #9

**Done when:**
- [ ] Tag pushed
- [ ] ≥ 4 gameplay screenshots'
gh issue create --title '#12 Part 2 Q1–Q2: Instruction Statistics' --label part2 --assignee "$FARIDA_GH" --body 'Run the baseline, connect Tools → Instruction Statistics, play ~30 s. Fill the table in docs/part2_analysis.md and explain the highest category.

Blocked by: #11

**Done when:**
- [ ] Screenshot saved
- [ ] Q1 table + Q2 explanation written'
gh issue create --title '#13 Part 2 Q3: hot loop + baseline CPI' --label part2 --assignee "$WAASILA_GH" --body 'Identify the hot loop (code run every frame, e.g. the body shift + check_self loop). Count instructions, load-use hazards, taken branches/jumps; apply the CPI formula.

Blocked by: #11

**Done when:**
- [ ] Hot loop code pasted
- [ ] CPI worked out step by step'
gh issue create --title '#14 Part 2 Q4–Q6: optimize hot loop, new CPI, % gain' --label part2 --assignee "$WAASILA_GH" --body 'Mark hazards. Optimize: circular buffer for snake_body, reorder loads away from their uses, unroll if useful. Before/after code + new CPI + % improvement. Tag v2.0-optimized. Answer Q6.

Blocked by: #13

**Done when:**
- [ ] Game still works after optimization
- [ ] Before/after code + CPI + %
- [ ] Tag v2.0-optimized pushed'
gh issue create --title '#15 Part 3: Ripes test harness + baseline CPI' --label part3 --assignee "$FARIDA_GH" --body 'In ripes/test_baseline.s call check_self and lfsr_next (from the v2.0 code) with fixed inputs. Calculate theoretical CPI, then run on Ripes 5-stage and record CPI + screenshot.

Blocked by: #14

**Done when:**
- [ ] Harness runs in Ripes with no ecall/mul/div
- [ ] Theoretical + Ripes CPI recorded'
gh issue create --title '#16 Part 3: optimize engine routines + re-measure' --label part3 --assignee "$WAASILA_GH" --body 'In ripes/test_optimized.s reorder/unroll check_self and lfsr_next. Record new CPIs, improvement and explanation in docs/part3_ripes.md.

Blocked by: #15

**Done when:**
- [ ] Optimized CPIs + screenshots
- [ ] Q5 improvement + explanation written'
gh issue create --title '#17 Report: structure, member table, Part 1 write-up' --label report --assignee "$FARIDA_GH" --body 'Create docs/report: title page, member table with CMS IDs and roles, game description, procedure list, gameplay screenshots, how to run.

Blocked by: #10

**Done when:**
- [ ] Part 1 section complete'
gh issue create --title '#18 Report: Part 2 + 3 sections, final review, submit' --label report --assignee "$WAASILA_GH" --body 'Merge docs/part2_analysis.md and docs/part3_ripes.md into the report. Both members proofread. Submit report + code files before 25 Dec (one member submits).

Blocked by: #12, #14, #16, #17

**Done when:**
- [ ] Report complete and proofread by both
- [ ] Submitted on LMS'
echo "Created 18 issues."
