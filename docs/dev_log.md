# Development Log — Snake in RISC-V (Waasila's track)

Engine track: #1 setup → #5 snake → #6 collision → #7 food → #9 main loop →
#13/#14 Part 2 → #16 Part 3 → #18 report.

Toolchain: RARS 1.6. All code below was assembled and bounded-run headlessly via
the CLI (`java -jar rars.jar a p ae2 nc src/main.asm` to assemble all; `… p se3
nc <steps> src/main.asm` to run). Interactive items (keystrokes, the bitmap, the
eat/turn paths) still need the RARS GUI — flagged as **GUI-verify** below.

## Status by issue

| # | Issue | State | Verification |
|---|---|---|---|
| 5 | `init_snake` + `move_snake` (baseline shift) | Done | Data dump: body `530,529,528` after 2 moves |
| 6 | `check_wall` + `check_self` | Done | Self-scan pure (no ecall/mul/div); wall path reached fault-free |
| 7 | `spawn_food` (LFSR, retry off body) | Done | `food_cell` populated off the snake; state persists between calls |
| 9 | `game_loop` + grow + speed-up + restart | Done | Full loop runs 60k steps fault-free; data dump confirms state |
| 14 | Part 2: optimize hot loop → circular buffer | Done (code) | O(1) move; identical gameplay to baseline; Q3–Q5 analysis written |
| 16 | Part 3: optimize engine routines + harnesses | Done (code) | Both harnesses assemble; equal results (`s1=49860`, miss 0, hit 1) |
| 13 | Part 2 Q3 (hot loop + baseline CPI) | Analysis done | In `part2_analysis.md` Q3 |
| 18 | Report: compile Part 2/3, final review, submit | **Open (human)** | Needs GUI numbers + write-up |

## What changed in the code

- **`src/snake.asm`** — rewritten from the baseline shift to a **circular buffer**
  (`snake_head` slot pointer; segment *k* at `(snake_head−k) & 1023`). `move_snake`
  is now straight-line O(1) and, as a deliberate optimization, drops its stack
  frame (it is now a leaf). *The baseline remains in git tag `v1.0-baseline`.*
- **`src/collision.asm`** — `check_self` made circular-buffer aware (walks slots
  from the head). Still pure computation.
- **`src/main.asm`** — removed the tail-copy before/after `move_snake`; growth is
  now just `snake_len++` (implicit in the circular buffer); body draw loop
  iterates segments circularly.
- **`ripes/test_baseline.s` / `ripes/test_optimized.s`** — filled with standalone
  baseline vs optimized `check_self` + `lfsr_next` (linear array), fixed inputs,
  no `ecall`/`mul`/`div`.
- **`docs/part2_analysis.md`, `docs/part3_ripes.md`** — Q3–Q5 and the theoretical
  CPI/cycle tables filled; GUI-measured cells left as `TODO`.
- **`.github/workflows/assemble.yml`** — CI that assembles all sources on push/PR.

## Key design notes
- Circular-buffer growth is free: incrementing `snake_len` keeps one extra slot.
- `mod 1024` is done with `& 1023` (buffer size is a power of two) — no `div`.
- **CPI vs cycles:** the circular buffer and the `check_self` rewrite reduce
  *cycles* while CPI can nudge up (fewer, denser instructions). Cycles/move and
  cycles/iteration are the honest speed metrics — see the Part 2/3 docs.

## Remaining human (GUI) steps
1. **GUI-verify gameplay** (#9): bitmap + keyboard MMIO; test turning, eating
   (grow + score + speed-up), wall death, self death, `R` restart.
2. **Part 2 Q1–Q2, Q6** (#13): run Tools → Instruction Statistics ~30 s,
   screenshot into `docs/screenshots/`, fill the instruction-type table.
3. **Part 3 Ripes CPI** (#16): run both harnesses on the Ripes 5-stage CPU, read
   CPI from the stats panel, fill the `TODO` cells, screenshot.
4. **Tag versions** (README §7): `git tag v1.0-baseline` on the pre-circular
   commit, `v2.0-optimized` on the circular commit — Part 2 before/after come
   from these.
5. **Report** (#18): assemble `part2_analysis.md` + `part3_ripes.md` + screenshots
   into `docs/report/`, final review, submit.

## Test commands (reproducible)
```bash
JAR=/path/to/rars1_6.jar
java -jar "$JAR" a p ae2 nc src/main.asm                 # assemble whole game
java -jar "$JAR" p se3 nc 60000 ic src/main.asm          # bounded game run
java -jar "$JAR" a ae2 nc ripes/test_optimized.s         # assemble a harness
java -jar "$JAR" nc 2000 dec s1 s2 s3 ripes/test_baseline.s   # check results
```
