# Part 2 — Optimization and Analysis (RARS)

Cost model (from README §8):
`CPI = 1 + (loads-followed-by-dependent fraction)×1 + (taken branch/jump fraction)×2`.
Equivalently, cycles = instructions + load-use stalls + 2×(taken control transfers).

> **Measured-in-GUI items are marked TODO.** The numbers in Q3–Q5 are derived
> statically from the instruction sequences and are reproducible by hand; the
> Instruction Statistics counts (Q1–Q2) come from a live RARS run.

## Q1. Instruction Statistics (~30 s of play)
Tools → Instruction Statistics → Connect, play ~30 s, screenshot.

| Type | Count | % |
|---|---|---|
| ALU | _TODO_ | |
| Load | _TODO_ | |
| Store | _TODO_ | |
| Branch | _TODO_ | |
| Jump | _TODO_ | |

![stats](screenshots/instruction_stats.png) <!-- TODO: add screenshot -->

## Q2. Highest percentage and why
_TODO after Q1._ Expected: **ALU** dominates — every per-cell address
calculation (`slli`/`add`), index arithmetic, and the draw loops are ALU-heavy,
and `clear_screen` alone issues ~1024 store+ALU sequences per frame.

## Q3. Hot loop + baseline CPI

**Hot loop:** the body shift inside `move_snake` (v1.0-baseline). It runs
`len − 1` times **every frame**, so its cost grows with the snake — the defining
property of a hot loop.

```asm
ms_shift:                  # per-iteration cost
    blez t1, ms_newhead    # branch, not taken in-loop      (0 penalty)
    slli t2, t1, 2         # ALU
    add  t3, s0, t2        # ALU
    lw   t4, -4(t3)        # LOAD  ─┐ load-use hazard
    sw   t4, 0(t3)         # STORE ─┘ (sw consumes t4)       (+1 stall)
    addi t1, t1, -1        # ALU
    j    ms_shift          # jump, taken                     (+2 penalty)
```

- Instructions per iteration: **7**
- Load-use hazards: **1** (`lw t4` → `sw t4`)
- Taken branches/jumps: **1** (`j`)
- **CPI_baseline = 1 + 1/7 + (1/7)×2 = 1 + 3/7 ≈ 1.43**
- Cycles per iteration = 7 + 1 + 2 = **10**
- Cycles per move = **10 × (len − 1)**  → O(len), grows as the snake eats.

## Q4. Hazards marked + optimized code + new CPI

**Optimization: circular buffer (issue #14, v2.0-optimized).** Instead of
shifting every element, keep a `snake_head` slot pointer; a move advances it by
one and writes a single cell. **The hot loop is removed entirely** — `move_snake`
becomes straight-line and O(1), independent of length.

```asm
move_snake:                # no loop — executed once per move
    ...                    # read head slot + head cell
    add  t4, t4, t6        # new head cell = old + direction delta
    addi t1, t1, 1         # head slot + 1
    andi t1, t1, 1023      # wrap (mod 1024, a mask — no div)
    sw   t1, 0(t0)         # store head slot
    slli t3, t1, 2
    add  t3, t2, t3
    sw   t4, 0(t3)         # write the one new head cell
    ...                    # return index/x/y
```

Growth also became free: incrementing `snake_len` keeps one extra slot, so the
old `lw`/`sw` tail-copy in `main.asm` was deleted too (one fewer load-use site
per eat).

## Q5. % improvement

The right metric here is **cycles per move**, because the optimization changes
the instruction *count* (not just the per-instruction cost):

| | Baseline (shift) | Optimized (circular) |
|---|---|---|
| Structure | loop, `len−1` iters | straight-line, 1 pass |
| Cycles per iteration | 10 | — (no loop) |
| Cycles per move | 10 × (len−1) | ~constant (≈30) |
| Complexity | O(len) | O(1) |

- At **len = 10**: baseline ≈ 10×9 = **90 cycles/move** vs optimized ≈ **30** →
  **≈ 67% fewer cycles per move**, and the gap widens as the snake grows.
- Formula check for the loop body alone (per README):
  `% = (CPI_before − CPI_after)/CPI_before`. Note the loop's **CPI is not the
  honest headline** here: removing the loop removes the instructions, so the win
  shows up as fewer *cycles*, not a lower CPI. This CPI-vs-cycles distinction is
  itself a reportable finding.

## Q6. Most common instruction type and its purpose
_TODO after Q1._ Expected **ALU (`add`/`slli`/`addi`)** — used for every
cell-index → byte-address conversion (`index*4`) and all loop/index arithmetic.
