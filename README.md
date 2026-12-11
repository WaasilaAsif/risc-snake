# Snake in RISC-V Assembly (CS-339 Semester Project)

A Snake game written in RV32I assembly for the **RARS** simulator, plus the pipeline
analysis (Part 2) and **Ripes** engine-routine optimization (Part 3) required by the
CS-339 Computer Architecture semester project.

| Member | Reg. No | Role in Team |
|---|---|---|
| Waasila Asif | _CMS ID_ | Game engine (snake body, collision, food, main loop), hot-loop CPI + optimization, Part 3 optimization, final report |
| Farida | _CMS ID_ | Display + input + score/restart, Instruction Statistics, Ripes test harness, report write-up |

**Deadline:** 25 Dec 2026 · **Submitted by:** one member · **Deliverables:** report + code files

---

## 1. Game rules (must-have features)

- Snake moves on a 32 × 32 grid; **WASD** controls; cannot reverse into itself.
- Food appears at a **random position** (LFSR), never on the snake's body.
- Eating food: snake grows by 1, score +1, game speeds up slightly.
- **Game over** on hitting a wall (grid edge) or the snake's own body.
- Game-over screen shows the score; press **R** to restart.

## 2. Project requirements → where they live

| Requirement (from brief) | Where |
|---|---|
| Main loop: read input → update → draw → wait (`ecall 32`) | `src/main.asm` → `game_loop` |
| ≥ 4 procedures with `jal`/`ret`, ≥ 1 saves registers on stack | All `src/*.asm`; stack saves in `move_snake`, `spawn_food`, `game_loop` helpers |
| ≥ 1 array in memory | `snake_body` in `src/snake.asm` (cell indices) |
| Random behaviour (LFSR) | `lfsr_next` in `src/food.asm` |
| Score, game over, restart | `src/score.asm`, `src/main.asm` |
| Header comment per procedure (inputs / outputs / registers changed) | Every procedure — see template in §6 |
| Part 2: Instruction Statistics, hot-loop CPI, optimize, % gain | `docs/part2_analysis.md` |
| Part 3: two engine routines in Ripes, CPI before/after | `ripes/`, `docs/part3_ripes.md` |

## 3. Repo structure

```
snake-riscv/
├── README.md
├── ISSUES.md                  # task plan: who does what, dependencies
├── .gitattributes             # forces LF line endings (Windows + Linux team)
├── .gitignore
├── src/                       # RARS game — ONLY .asm files for the game go here
│   ├── main.asm               # main, game_loop, game_over, restart
│   ├── display.asm            # draw_pixel, clear_screen, draw_snake, draw_food
│   ├── input.asm              # read_key, update_direction
│   ├── snake.asm              # snake_body array, init_snake, move_snake, grow
│   ├── collision.asm          # check_wall, check_self
│   ├── food.asm               # lfsr_next, spawn_food
│   └── score.asm              # draw_score, score_to_digits
├── ripes/                     # Part 3 — standalone test programs (no ecall/mul/div)
│   ├── test_baseline.s
│   └── test_optimized.s
├── docs/
│   ├── part2_analysis.md      # stats, hot loop, hazards, CPI before/after
│   ├── part3_ripes.md         # engine routines, theoretical + Ripes CPI
│   ├── screenshots/           # gameplay, Instruction Statistics, Ripes
│   └── report/                # final report (docx/pdf)
└── scripts/
    └── create_issues.sh       # creates the GitHub issues with gh CLI
```

Ripes files use `.s` and live outside `src/` on purpose: RARS's *Assemble all files in
directory* would otherwise pull them into the game.

## 4. Windows or Linux?

**Both work — use whichever you like.** RARS is a Java `.jar`, so it behaves the same on
both; Ripes runs in the browser. Instruction counts and CPI don't depend on the OS.

| | Windows | Linux |
|---|---|---|
| Install | Java 11+ (Temurin), then double-click `rars1_6.jar` or `java -jar rars1_6.jar` | `sudo apt install default-jre` then `java -jar rars1_6.jar` |
| Known issue | — | On HiDPI screens windows are tiny: `java -Dsun.java2d.uiScale=2 -jar rars1_6.jar` |
| Git | Git for Windows — `.gitattributes` keeps line endings LF | — |

Rule: **don't commit the jar**; each person downloads v1.6 from
https://github.com/TheThirdOne/rars/releases/tag/v1.6

## 5. How to run the game in RARS

1. Open RARS, **File → Open** `src/main.asm`.
2. **Settings** → tick **Assemble all files in directory** and
   **Initialize Program Counter to global 'main' if defined**.
3. **Tools → Bitmap Display**:
   unit width = **8**, unit height = **8**, display width = **256**, height = **256**,
   base address = **0x10040000 (heap)** → click **Connect to Program**.
4. **Tools → Keyboard and Display MMIO Simulator** → **Connect to Program**.
5. **Run → Assemble** (F3), then **Run** (F5). Set the speed slider to **max**.
6. Click inside the **lower (keyboard) text box** of the MMIO window and play with
   **W A S D**. Press **R** after game over to restart.

If keys do nothing: the MMIO window isn't connected or the keyboard box isn't focused.

## 6. Coding conventions (agree before coding)

**Grid / memory**
- Cell index = `y * 32 + x` (0–1023). Pixel address = `DISPLAY + index * 4`.
- `snake_body`: array of 1024 words (cell indices), head at index 0 (baseline version).
- Colours: background `0x00000000`, snake `0x0000FF00`, head `0x00FFFF00`, food `0x00FF0000`.

**Registers** (keep game state in memory, not in registers, so procedures can't clobber it)
- Arguments `a0–a2`, return value `a0`.
- `t0–t6` scratch — never assumed to survive a `jal`.
- `s0–s11` must be saved on the stack by any procedure that uses them.
- Shared state lives in `.data` labels exported with `.globl`:
  `snake_len`, `snake_dir`, `food_cell`, `score`, `lfsr_state`, `frame_delay`.

**Procedure header template**
```asm
# ------------------------------------------------------------
# move_snake: shift body one step in snake_dir, write new head
# Inputs : none (reads snake_body, snake_len, snake_dir)
# Outputs: a0 = new head cell index
# Changes: t0-t3, a0; saves/restores ra, s0 on stack
# ------------------------------------------------------------
```

`.eqv` constants are per-file in RARS, so each `.asm` file repeats the ones it needs.

## 7. Git workflow

- `main` = always assembles and runs. Work on branches named `issue-<n>-short-name`.
- Commit message references the issue: `display: add clear_screen (#3)`.
- Open a PR, the other member runs it in RARS once, then merge.
- After the game is complete, tag the unoptimized version: `git tag v1.0-baseline`.
  The optimized version is tagged `v2.0-optimized`. Part 2 "before/after" code comes
  from these two tags.

## 8. Part 2 / Part 3 quick reference

```
CPI = 1 + (fraction of loads followed by a dependent instruction) × 1
        + (fraction of taken branches and jumps) × (branch penalty = 2)
% improvement = (CPI_before − CPI_after) / CPI_before × 100
```
- Instruction Statistics: **Tools → Instruction Statistics → Connect**, play ~30 s, screenshot.
- Ripes: choose the **5-stage processor**, paste `ripes/test_*.s`, run, read **CPI** from the stats panel.
