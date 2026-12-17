# Part 3 — Engine routines in Ripes

Two pure routines (no `ecall`/`mul`/`div`) are measured standalone on the Ripes
**5-stage** processor. Harnesses: [`ripes/test_baseline.s`](../ripes/test_baseline.s)
and [`ripes/test_optimized.s`](../ripes/test_optimized.s). Both use the same fixed
inputs (`snake_len = 10`, a miss then a hit, 8 LFSR steps) and were verified to
produce identical results (`s1=49860`, miss→0, hit→1).

Cost model: cycles = instructions + load-use stalls + 2×(taken control transfers);
`CPI = cycles / instructions`.

| Routine | Theoretical CPI (before) | Ripes CPI (before) | Theoretical CPI (after) | Ripes CPI (after) |
|---|---|---|---|---|
| check_self (per loop iter) | 10/7 ≈ **1.43** | _TODO_ | 6/4 = **1.50** | _TODO_ |
| lfsr_next (per call, avg) | 8/5 = **1.60** | _TODO_ | 9/7 ≈ **1.29** | _TODO_ |

> Ripes columns: run each harness, read **CPI** from the stats panel after it
> reaches `end`, and screenshot into `docs/screenshots/`.

## What was optimized and why

### check_self — strength reduction + hidden load-use (clear win)
Baseline recomputes the address every iteration (`slli`,`add`) and closes the
loop with a separate taken `j`. Optimized walks a pointer, uses a bottom-tested
loop (one branch, no `j`), and places the pointer bump **between the load and its
use** so the load-use stall is hidden.

| | Instr/iter | Load-use | Taken/iter | **Cycles/iter** |
|---|---|---|---|---|
| Baseline | 7 | 1 | 1 (`j`) | **10** |
| Optimized | 4 | 0 | 1 (`blt`) | **6** |

**≈ 40% fewer cycles per element.** CPI *rises* slightly (1.43 → 1.50) because the
cheap ALU instructions were removed and the one branch is now a larger fraction —
so **cycles, not CPI, is the honest speed metric** here.

### lfsr_next — branchless tap application
Baseline has a data-dependent branch (`beqz`, taken ~50%). Optimized builds the
tap mask with `neg`/`and` and applies it unconditionally.

| | Instr | Taken | **Cycles** |
|---|---|---|---|
| Baseline (avg) | 5 | ~1.5 | **8** |
| Optimized | 7 | 1 (`ret`) | **9** |

Under the fixed "taken costs 2" model this is a slight *loss* (+1 cycle) but a CPI
*gain* (1.60 → 1.29). The real trade-off is branch (mis)prediction: a 50/50
data-dependent branch mispredicts about half the time on a predicted pipeline,
where branchless wins. **The Ripes 5-stage measurement decides it** — record both
numbers above and discuss which model Ripes implements.

## Improvement observed
- `check_self`: _TODO_ (expect Ripes to confirm the ~40% cycle drop).
- `lfsr_next`: _TODO_ (expect CPI down; cycle direction depends on Ripes' branch handling).
