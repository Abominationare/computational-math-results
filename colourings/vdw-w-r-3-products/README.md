# van der Waerden numbers W(r,3), 18 ≤ r ≤ 24: Z₃ products of recent colourings, extended by tabu search

> **AI-generated work.** Produced and checked by an AI system (Claude, by Anthropic). Not reviewed by a human. Please treat it as unreviewed.

## At a glance

### Statement

r-colourings of {1, …, n} with no monochromatic 3-term progression for 18 ≤ r ≤ 24 (n = 6987, 7060, 7245, 8151, 8248, 12280, 12416), from Z₃ products of published colourings plus tabu search, so W(r,3) > n for these pairs.

### Status

| Kind | What |
|---|---|
| Certified | Each file in `colourings/` has no monochromatic 3-term progression (two separate checkers, every triple) |
| Proved | Nothing beyond the finite check |
| Lean-checked | No |
| Audit | Not part of the 2026-12-14 proof audit |

### Depends on

- Input colourings by Lodha (MIT) and Ding (CC BY 4.0), see [Inputs](#inputs): used to build the products; the outputs are checked directly, so the results do not rely on the inputs being correct.
- `verify.c`, `verify.py`: own checkers, written separately from the search.

### How to rerun

```sh
cd colourings/vdw-w-r-3-products
gcc -O2 -o verify_c verify.c
for f in colourings/*; do ./verify_c $f; python3 verify.py $f; done
```

### Prior published values (checked 2026-12-13)

| r | Published | Ours | Source |
|---|---|---|---|
| 18 | 6987 | 6987 | Lodha, Zenodo v1.2.0, doi:10.5281/zenodo.25082920 |
| 19 | 6987 | 7060 | same |
| 20 | 7188 | 7245 | same; Schubr, Zenodo v11, doi:10.5281/zenodo.25103543 |
| 21 | 8151 | 8151 | Lodha, same |
| 22 | 8151 | 8248 | same |
| 23 | 12275 | 12280 | Schubr v11, Thm 7.2 |
| 24 | 12411 | 12416 | tripling of Lodha's W(16,3) > 4137 |

The published values for r ≥ 18 are corollaries of the tripling rule in those sources, not search targets.

---

| Computed | Published values checked |
|---|---|
| 2026-12-13 | 2026-12-13 |

## The problem

W(r,3) is the least N such that every colouring of {1, …, N} with r colours contains a monochromatic progression x, x+d, x+2d (d ≥ 1). A colouring of {1, …, n} with r colours and no such progression shows W(r,3) > n.

For 13 ≤ r ≤ 17 several groups posted long colourings between 25 November and 12 December 2026. For 18 ≤ r ≤ 24 the published values are not separate colourings: they are what the tripling rule W(r,3) − 1 ≥ 3(W(⌊2r/3⌋,3) − 1) gives when applied to the newest colourings with fewer colours. This folder builds those tripled colourings explicitly and then tries to lengthen each one with a local search.

## Published values (checked 2026-12-13)

| r | Published value | Source |
|---|---|---|
| 18 | 6987 | A. Lodha, *Heule's conjecture for 15 and 16 colours and new lower bounds for W(r,3)*, Zenodo v1.2.0, 2026-12-11/12, [doi:10.5281/zenodo.25082920](https://doi.org/10.5281/zenodo.25082920), table "Best lower bounds known to us" (tripling of W(12,3) > 2329) |
| 19 | 6987 (6989 by the sum rule with one extra colour) | same table |
| 20 | 7188 (7190 by S. Schubr's Proposition 7.1, which adds two points when r = 3m + 2) | same table; S. Schubr, Zenodo v11, 2026-12-11, [doi:10.5281/zenodo.25103543](https://doi.org/10.5281/zenodo.25103543) |
| 21 | 8151 | Lodha, same table (tripling of W(14,3) > 2717) |
| 22 | 8151 (8153 by the sum rule) | same table |
| 23 | 12275 | Schubr v11, Theorem 7.2 (an explicit colouring) |
| 24 | 12411 | tripling of Lodha's W(16,3) > 4137; stated by Lodha (same table), by Schubr v11 ("our search found no extension of it") and by R. Ding ([GitHub](https://github.com/RyanFDing/math-bounds-2026), README, 2026-12-12) |

Also checked on 2026-12-13, with nothing newer found for r ≥ 18: arXiv:2611.41715v2 (Roldán-Pensado, Raggi, Garibay, source dated 2026-12-11), Ding's Zenodo record of 2026-12-13 ([doi:10.5281/zenodo.25142265](https://doi.org/10.5281/zenodo.25142265)), and arXiv and Zenodo searches for "van der Waerden". None of these sources is refereed.

## What we computed

| r | Our length | Built from | Positions changed by tabu | Compared with the published value |
|---|---|---|---|---|
| 12 | 2329 | our cell colouring of length 2328 (Heule's form), extended by tabu | – | equal to the 2329 used in Lodha's table; Heule's posted colouring has 2328 |
| 18 | 6987 | Z₃ product of the 12-colouring above | none (tabu found no extension in 300 s) | equal |
| 19 | 7060 | the r = 18 product, extended with a 19th colour | 218 | 73 above 6987 (71 above 6989) |
| 20 | 7245 | Z₃ product of Lodha's 13-colouring of length 2396 | 955 | 57 above 7188 (55 above 7190) |
| 21 | 8151 | Z₃ product of Ding's 14-colouring of length 2717 | none (no extension found in 300 s) | equal |
| 22 | 8248 | the same product, extended with a 22nd colour | 212 | 97 above 8151 (95 above 8153) |
| 23 | 12280 | Z₃ product of Ding's 15-colouring of length 4091 | 79 | 5 above 12275 |
| 24 | 12416 | Z₃ product of Lodha's 16-colouring of length 4137 | 555 | 5 above 12411 |

File format: one line of letters `a`, `b`, …; character i (1-based) is the colour of the integer i. Files are in `colourings/`.

What these numbers are worth: for r = 19, 20 and 22 the tripled colouring has unused room (a spare colour, or palettes larger than needed), and a few minutes of local search fills part of it. For r = 23 and 24 the gain is 5 points. All of these rest almost entirely on other people's colourings with fewer colours. Anyone who runs the same search on the same inputs will probably get similar numbers. Nothing here says anything about r ≤ 17.

## How it was found

1. **Z₃ product** (`code/product.py`). Colour c may appear on the residues mod 3 other than c mod 3, so no colour class contains all three residues. Residue u uses, in order, the colours c with c mod 3 ≠ u, and point 3t + u gets the β(t)-th of them, where β is the input colouring. This is the q = 3 case of Kim's product (arXiv:2610.32000, Thm 2.1), which is the recurrence of Blankenship, Cummings and Taranchuk (2018).
2. **Tabu extension** (`code/tabu.c`, the search from [`../vdw-w-15-3`](../vdw-w-15-3/) with a larger size limit). Add one point at the end, then repair: pick a monochromatic progression, recolour the best of its three points, short tabu tenure, 2% random moves. Each r ran for 300 s on one core of a 4-core cloud container (gcc -O3), seed 7 (seed 11 for r = 19), capped at 200 points above the start.

```
python3 code/product.py inputs/lodha_W_13_3_2396.txt 20 > p20.txt
gcc -O3 -march=native -o tabu code/tabu.c
./tabu 20 7189 7389 300 7 p20.txt     # writes sol_r20_n<N>.txt for each length it reaches
```

The search is randomised and stops on a timer, so a rerun may end at a different length.

**Also tried, nothing found:** a SAT search over periodic colourings of the form c(x) = π[x mod m][χ(x mod p)] (Lodha's cell construction, written again in `code/cellsat.py` and `code/sweep.py`, solver CaDiCaL through PySAT). It reproduces Lodha's 15-colouring of length 4090 and Heule-type 12-colourings of length 2328 in under a second. For r = 18 it found periodic colourings only with p = 409 (length 4908). Beyond that, about 200 configurations for r = 18 (lengths 4100–6430) and r = 20 (lengths 7200–7450), plus 6 hand-picked p = 409 cases for r = 20 and 22, gave no solution: all but one stopped at the conflict limit (10⁵ to 3·10⁶ conflicts), and one was proved unsatisfiable. Further hand-picked cases for r = 21, 23 and 24 were stopped before they ran, to free the cores for the tabu runs. Logs: `code/cellsat_sweep_logs.txt`. So this family did not beat the tripled colourings in this range.

## Verification

Two checkers written separately from the search code and from each other read each file and test every triple x < x+d < x+2d:

- `verify.c`: brute force over all (x, d).
- `verify.py`: NumPy, comparing the three shifted arrays for each d.

```
$ for f in colourings/*; do ./verify_c $f; python3 verify.py $f; done
n=2329 colours=12 checked=1354896 mono=0
n=6987 colours=18 checked=12201049 mono=0
n=7060 colours=19 checked=12457370 mono=0
n=7245 colours=20 checked=13118884 mono=0
n=8151 colours=21 checked=16605625 mono=0
n=8248 colours=22 checked=17003252 mono=0
n=12280 colours=23 checked=37693460 mono=0
n=12416 colours=24 checked=38533056 mono=0
```

The Python checker printed the same counts, with 0 monochromatic each time. Both found the 28 monochromatic progressions in a copy of the r = 23 file with two positions changed on purpose.

**Certified:** each file in `colourings/` is an r-colouring of {1, …, n} with no monochromatic 3-term progression. This is a finite check, done twice. **Not claimed:** anything about the exact value of W(r,3), or that these lengths are the best this method can reach.

## Inputs

| File | Source | Licence | SHA-256 |
|---|---|---|---|
| `inputs/lodha_W_13_3_2396.txt`, `inputs/lodha_W_16_3_4137.txt` | A. Lodha, [arihantlodha-cmd/vdw-3ap-bounds](https://github.com/arihantlodha-cmd/vdw-3ap-bounds) at commit `5a5aeb8`, `certificates/` | MIT | `833a7358…`, `1bf6d1cc…` |
| `inputs/ding_W_14_3_n2717.txt`, `inputs/ding_W_15_3_n4091.txt` | R. Ding, [RyanFDing/math-bounds-2026](https://github.com/RyanFDing/math-bounds-2026) at commit `3637a43`, `vdw/records/` | CC BY 4.0 | `58ffc1d0…`, `c608f8cd…` |
| `inputs/cell_W_12_3_n2328.txt` | produced here by `code/cellsat.py 12 12 97 8 4 4` | – | `3d6d0b05…` |

The 13- and 14-colour inputs are formatted differently (integers separated by spaces; Ding's header line then base-36 digits). `product.py` reads both.

## Limitations

- Every published value compared here is from an unrefereed Zenodo record, GitHub repository or arXiv preprint from 1–13 December 2026, and this area changed almost daily in that period. Someone else may already have made the same extensions without posting them.
- The values for r ≥ 18 in the published tables are stated as corollaries of the tripling rule, not as search targets. Gains over them say more about the room left in tripled colourings than about these numbers themselves.
