# Issues plan — Snake (CS-339)

Numbers assume issues are created in this order on a fresh repo (PRs share the numbering, so create issues before opening any PR).

**Parallel tracks:** Waasila #5→#6→#7 while Farida does #2, #3, #4, #8. They meet at #9.

| # | Title | Owner | Blocked by |
|---|---|---|---|
| 1 | Repo setup + coding conventions | Waasila | — |
| 2 | Verify RARS + Bitmap + Keyboard MMIO on both laptops | Farida | — |
| 3 | Display procedures: draw_cell, clear_screen | Farida | #1 |
| 4 | Input: update_direction with no-reverse rule | Farida | #1 |
| 5 | Snake body array: init_snake + move_snake (shift version) | Waasila | #1 |
| 6 | Collision: check_wall + check_self | Waasila | #5 |
| 7 | Food: spawn_food using lfsr_next | Waasila | #6 |
| 8 | Score display + game-over screen | Farida | #3 |
| 9 | Main game loop + grow + speed-up + restart | Waasila | #3, #4, #5, #6, #7, #8 |
| 10 | Code review: header comments + requirement checklist | Farida | #9 |
| 11 | Tag v1.0-baseline + gameplay screenshots | Farida | #9 |
| 12 | Part 2 Q1–Q2: Instruction Statistics | Farida | #11 |
| 13 | Part 2 Q3: hot loop + baseline CPI | Waasila | #11 |
| 14 | Part 2 Q4–Q6: optimize hot loop, new CPI, % gain | Waasila | #13 |
| 15 | Part 3: Ripes test harness + baseline CPI | Farida | #14 |
| 16 | Part 3: optimize engine routines + re-measure | Waasila | #15 |
| 17 | Report: structure, member table, Part 1 write-up | Farida | #10 |
| 18 | Report: Part 2 + 3 sections, final review, submit | Waasila | #12, #14, #16, #17 |

```
#1 setup ─┬─► #5 snake ─► #6 collision ─► #7 food ──────┐   (Waasila)
          ├─► #3 display ─► #8 score ──────────────────┤   (Farida)
          └─► #4 input ────────────────────────────────┤   (Farida)
#2 RARS check (independent)                            ▼
                                              #9 main loop
                     ┌──────────────────────────┼───────────────┐
              #10 review → #17 report     #11 tag baseline
                                          ├─► #12 stats (F)
                                          └─► #13 CPI → #14 optimize → #15 Ripes → #16 Ripes opt
                                                                    #18 final report ◄─ #12 #14 #16 #17
```

## Details

### #1 Repo setup + coding conventions
**Owner:** Waasila · **Label:** setup · **Blocked by:** none

Push skeleton, protect `main`, add Farida as collaborator. Both read README §6 and agree on cell index, colours, register rules and shared `.data` labels.

**Done when:**
- [ ] Repo on GitHub with skeleton
- [ ] README §6 conventions agreed by both

### #2 Verify RARS + Bitmap + Keyboard MMIO on both laptops
**Owner:** Farida · **Label:** setup · **Blocked by:** none

Install Java + RARS v1.6 on both Windows laptops. Write a throwaway test that draws one pixel and echoes a key, using README §5 settings. Note any setup quirks in README §4.

**Done when:**
- [ ] Pixel shows at correct place on both laptops
- [ ] Key press read via MMIO
- [ ] Quirks documented

### #3 Display procedures: draw_cell, clear_screen
**Owner:** Farida · **Label:** part1 · **Blocked by:** #1

Implement in `src/display.asm`. draw_cell takes a cell index (y*32+x), so no multiply needed.

**Done when:**
- [ ] Header comment on each procedure
- [ ] clear_screen fills all 1024 cells
- [ ] Works with Assemble-all-files

### #4 Input: update_direction with no-reverse rule
**Owner:** Farida · **Label:** part1 · **Blocked by:** #1

Implement in `src/input.asm` using read_key. Ignore keys that reverse direction (w↔s, a↔d) and non-WASD keys (except 'r' handled in game over).

**Done when:**
- [ ] Reverse key ignored
- [ ] Header comments

### #5 Snake body array: init_snake + move_snake (shift version)
**Owner:** Waasila · **Label:** part1 · **Blocked by:** #1

Implement in `src/snake.asm`. This is the BASELINE (shift every element). Keep it simple; it is optimized later in #14. move_snake must save ra/s-regs on the stack (stack requirement).

**Done when:**
- [ ] Snake of length 3 appears and moves
- [ ] Stack save/restore present
- [ ] Header comments

### #6 Collision: check_wall + check_self
**Owner:** Waasila · **Label:** part1 · **Blocked by:** #5

Implement in `src/collision.asm`. check_self must be pure computation (no ecall/mul/div) so it can go into Ripes in Part 3.

**Done when:**
- [ ] Game ends on wall hit
- [ ] Game ends on self hit
- [ ] No ecall/mul/div inside check_self

### #7 Food: spawn_food using lfsr_next
**Owner:** Waasila · **Label:** part1 · **Blocked by:** #6

Implement in `src/food.asm`. cell = lfsr value & 1023; retry if check_self says it is on the snake.

**Done when:**
- [ ] Food never spawns on the body
- [ ] Different positions each time

### #8 Score display + game-over screen
**Owner:** Farida · **Label:** part1 · **Blocked by:** #3

Implement in `src/score.asm`. score_to_digits by repeated subtraction (no div). Draw digits as small pixel patterns or a score bar.

**Done when:**
- [ ] Score visible during play
- [ ] Game-over screen shows score
- [ ] No div used

### #9 Main game loop + grow + speed-up + restart
**Owner:** Waasila · **Label:** part1 · **Blocked by:** #3, #4, #5, #6, #7, #8

Implement `game_loop` in `src/main.asm`: read input → update → draw → ecall 32 wait. Eat → grow, score++, spawn_food, lower frame_delay (min ~60 ms). 'r' restarts after game over.

**Done when:**
- [ ] Full game playable start to restart
- [ ] All 4+ procedures called with jal/ret

### #10 Code review: header comments + requirement checklist
**Owner:** Farida · **Label:** part1 · **Blocked by:** #9

Go through every procedure: inputs/outputs/registers-changed header correct. Tick every row of README §2.

**Done when:**
- [ ] Every procedure has a correct header
- [ ] README §2 checklist all satisfied

### #11 Tag v1.0-baseline + gameplay screenshots
**Owner:** Farida · **Label:** part1 · **Blocked by:** #9

`git tag v1.0-baseline && git push --tags`. Take screenshots of gameplay, eating, game over, restart into docs/screenshots/.

**Done when:**
- [ ] Tag pushed
- [ ] ≥ 4 gameplay screenshots

### #12 Part 2 Q1–Q2: Instruction Statistics
**Owner:** Farida · **Label:** part2 · **Blocked by:** #11

Run the baseline, connect Tools → Instruction Statistics, play ~30 s. Fill the table in docs/part2_analysis.md and explain the highest category.

**Done when:**
- [ ] Screenshot saved
- [ ] Q1 table + Q2 explanation written

### #13 Part 2 Q3: hot loop + baseline CPI
**Owner:** Waasila · **Label:** part2 · **Blocked by:** #11

Identify the hot loop (code run every frame, e.g. the body shift + check_self loop). Count instructions, load-use hazards, taken branches/jumps; apply the CPI formula.

**Done when:**
- [ ] Hot loop code pasted
- [ ] CPI worked out step by step

### #14 Part 2 Q4–Q6: optimize hot loop, new CPI, % gain
**Owner:** Waasila · **Label:** part2 · **Blocked by:** #13

Mark hazards. Optimize: circular buffer for snake_body, reorder loads away from their uses, unroll if useful. Before/after code + new CPI + % improvement. Tag v2.0-optimized. Answer Q6.

**Done when:**
- [ ] Game still works after optimization
- [ ] Before/after code + CPI + %
- [ ] Tag v2.0-optimized pushed

### #15 Part 3: Ripes test harness + baseline CPI
**Owner:** Farida · **Label:** part3 · **Blocked by:** #14

In ripes/test_baseline.s call check_self and lfsr_next (from the v2.0 code) with fixed inputs. Calculate theoretical CPI, then run on Ripes 5-stage and record CPI + screenshot.

**Done when:**
- [ ] Harness runs in Ripes with no ecall/mul/div
- [ ] Theoretical + Ripes CPI recorded

### #16 Part 3: optimize engine routines + re-measure
**Owner:** Waasila · **Label:** part3 · **Blocked by:** #15

In ripes/test_optimized.s reorder/unroll check_self and lfsr_next. Record new CPIs, improvement and explanation in docs/part3_ripes.md.

**Done when:**
- [ ] Optimized CPIs + screenshots
- [ ] Q5 improvement + explanation written

### #17 Report: structure, member table, Part 1 write-up
**Owner:** Farida · **Label:** report · **Blocked by:** #10

Create docs/report: title page, member table with CMS IDs and roles, game description, procedure list, gameplay screenshots, how to run.

**Done when:**
- [ ] Part 1 section complete

### #18 Report: Part 2 + 3 sections, final review, submit
**Owner:** Waasila · **Label:** report · **Blocked by:** #12, #14, #16, #17

Merge docs/part2_analysis.md and docs/part3_ripes.md into the report. Both members proofread. Submit report + code files before 25 Dec (one member submits).

**Done when:**
- [ ] Report complete and proofread by both
- [ ] Submitted on LMS
