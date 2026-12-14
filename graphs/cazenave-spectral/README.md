# Counterexample search for four open spectral-graph conjectures (arXiv:2611.03879, §7)

> **AI-generated work.** The code, the computations and this README were produced by an AI system (Claude, by Anthropic) at the request of the repository owner (see the [top-level README](../../README.md)). The results were checked with independent AI-written code, described under [Verification](#verification). No human mathematician has reviewed them. Please treat them as unreviewed.

## At a glance

### Statement

Search for counterexamples to the four inequalities left open in §7 of Cazenave, [arXiv:2611.03879](https://arxiv.org/abs/2611.03879) v1: 6(ii) μ₂² ≥ 4λ₂ + 1, 6(iii) μ₁² ≥ 4λ₂ + 8, 6(iv-b) R ≥ (3/2)√rk(A) + 1 − 3√2/2, and 7 R ≥ rad + √2 − 3/2, over connected graphs. No counterexample was found.

### Status

| Kind | What |
|---|---|
| Checked | All connected graphs with n ≤ 11 (about 1.02 billion), connected subcubic graphs 11 ≤ n ≤ 16, sparse graphs n = 12–15, and clique/independent-set blow-up families: no violation (double precision, 1e−9 tolerance; tightest cases re-checked at 50 digits) |
| Certified | Nothing (floating point, no certificate) |
| Proved | The pruning reductions below (short arguments from cited bounds) |
| Lean-checked | No |
| Audit | Not part of the 2026-12-14 proof audit |

### Depends on

- Pruning bounds from the literature, not rechecked: μ₂ ≥ d₂ (Li and Pan, 2000); R ≥ rad for Δ ≤ 4 (Cygan, Pilipczuk and Škrekovski); Conjecture 7 for trees and cacti (arXiv:2309.11613); eigenvalue interlacing (standard).
- nauty `geng` for graph generation; its counts match OEIS A001349 for every n checked.
- LAPACK `dsyev` (C sweeps); `code/verify.py` (networkx, mpmath at 50 digits, sympy exact rank) as the independent re-check.

### How to rerun

See [Build and run](#build-and-run) below: needs gcc, LAPACK, nauty, Python 3 with numpy, networkx, mpmath, sympy. A quick test takes seconds; the full n = 11 sweep takes many hours.

### Prior published values (checked 2026-12-12)

| Value | Source |
|---|---|
| Exhaustive checks for n ≤ 9 (n ≤ 10 for Conjecture 7) | Cazenave, arXiv:2611.03879 v1 (November 2026) |
| A float screening found no counterexample | GitHub issue trureturing #29416 (2026-11-12) |

---

This folder holds a search for counterexamples to the four inequalities that are still open in §7 of

> Tristan Cazenave, *Lemmas and Conjectures in Spectral Graph Theory*, arXiv:[2611.03879](https://arxiv.org/abs/2611.03879) (v1, November 2026).

| Computed | Prior work checked |
|---|---|
| 2026-12-12 | 2026-12-12 |

**Result: no counterexample was found to any of the four conjectures.**

## The conjectures

The notation follows the paper. λ₁ ≥ … ≥ λₙ are the adjacency eigenvalues and μ₁ ≥ … ≥ μₙ = 0 are the Laplacian (D − A) eigenvalues. R = Σ_{uv∈E} (d_u d_v)^(-1/2) is the Randić index, rk is the rank of A, and rad is the radius. All graphs are connected.

| Label | Inequality | Known tight cases |
|---|---|---|
| 6(ii) | μ₂² ≥ 4λ₂ + 1 | equality for stars |
| 6(iii) | μ₁² ≥ 4λ₂ + 8 | asymptotically tight on paths |
| 6(iv-b) | R ≥ (3/2)√rk(A) + 1 − 3√2/2 | equality for K₂ |
| 7 | R ≥ rad + √2 − 3/2 | equality for even paths |

## What was checked

None of these searches found a violation.

| Search | Count |
|---|---|
| All connected graphs, n ≤ 10 | 12.0 million |
| **All connected graphs, n = 11** | 1,006,700,565 |
| All connected subcubic graphs, 11 ≤ n ≤ 16 | 5.5 million |
| Sparse connected graphs: n = 12 (m ≤ 18), n = 13 (m ≤ 17), n = 14 (m ≤ 17), n = 15 (m ≤ 18) | 89.9 million |
| Blow-ups (each vertex becomes a clique or an independent set) of all connected bases on 2–5 vertices, part sizes {1,2,3,4,6,10,20,50,150,1000} | 68 million configurations |
| Blow-ups of all 112 connected 6-vertex bases, part sizes {1,2,4,10,100,1000} (up to 6,000 vertices) | 334 million configurations |

The number of connected graphs that nauty `geng -c` produced matches OEIS [A001349](https://oeis.org/A001349) (number of simple connected graphs on n unlabeled nodes) for every n checked, including a(10) = 11,716,571 and a(11) = 1,006,700,565.

The paper reports exhaustive checks for n ≤ 9, and for n = 10 for Conjecture 7. A float screening reported in trureturing issue #29416 (2026-11-12) also found no counterexample. Both were checked on 2026-12-12.

### Reductions used to skip eigenvalue computations

Each reduction proves the inequality for the graphs it skips. Together they also show what any counterexample would have to look like.

- **6(ii):** if the second-largest degree d₂ is at least 5, the inequality holds. This uses μ₂ ≥ d₂ (Li and Pan, 2000), λ₂ ≤ λ₁(G − v_max) ≤ d₂ by interlacing, and d₂² ≥ 4d₂ + 1 for d₂ ≥ 5.
- **6(iii):** if Δ ≥ 4, the inequality holds, since μ₁ ≥ Δ + 1 and λ₂ < Δ give Δ² − 2Δ − 7 > 0. If Δ ≤ 2 the graph is a path or a cycle. So a counterexample needs Δ = 3, and it also needs λ₂ > 2.
- **6(iv-b):** if R ≥ (3/2)√n + 1 − 3√2/2, the inequality holds, since rk(A) ≤ n.
- **7:** every graph is computed exactly. From the literature, R ≥ rad holds when Δ ≤ 4 (Cygan, Pilipczuk and Škrekovski), and the conjecture is proved for trees and cacti (arXiv:2309.11613). So a counterexample needs Δ ≥ 5 and must not be a cactus.

### Tightest cases (slack = LHS − RHS)

- **6(ii):** equality only at stars. The next case is a star with one subdivided edge, with slack 1.775 at n = 10 and 1.789 at n = 11.
- **6(iii):** paths tend to 0 (slack ≈ 0.23 at n = 16). Among graphs with λ₂ > 2, the minimum is two triangles joined by a long path, with slack 1.077, 1.048 and 1.030 at n = 14, 15 and 16. Its limit is exactly 1, because λ₂ → √5 and μ₁ → 2 + √5.
- **6(iv-b):** tight only on very small graphs (equality at K₂, slack 0.015 at n = 4).
- **7:** equality at even paths, and slack (1 − 1/√2)² ≈ 0.0858 at even cycles.

## Files

| File | Purpose |
|---|---|
| `code/sweep.c` | Reads graph6 lines on stdin and computes all four slacks with LAPACK `dsyev` |
| `code/sweep2.c` | Same, with the pruning above (used for n = 11 and the sparse sweeps) |
| `code/run.sh`, `code/run2.sh` | Split a `nauty-geng` run into 4 parallel parts and merge the summaries. `run2.sh` takes the program name from the `SW` variable |
| `code/blowup.c` | Clique and independent-set blow-ups of base graphs, using equitable-partition quotient matrices |
| `code/blow_explicit.py` | Builds one blow-up explicitly, to cross-check `blowup.c` |
| `code/gadget.py` | For 6(iii): attaches a long path to small subcubic gadgets and reports the limiting slack |
| `code/verify.py` | Independent re-check: networkx, 50-digit mpmath eigenvalues and exact sympy rank. It shares no code with the C programs |

## Build and run

Tested on Ubuntu 24.04.

```sh
sudo apt-get install build-essential liblapack-dev nauty
pip install numpy networkx mpmath sympy
cd graphs/cazenave-spectral/code   # from the repository root
gcc -O3 -march=native -o sweep  sweep.c  -llapack -lm
gcc -O3 -march=native -o sweep2 sweep2.c -llapack -lm
gcc -O3 -march=native -o blowup blowup.c -llapack -lm
```

Debian and Ubuntu install geng as `nauty-geng`. If yours is called `geng`, change the name in `run.sh`, `run2.sh` and `verify.py`.

**Quick test (takes seconds):**

```sh
nauty-geng -cq 7 | ./sweep2      # graphs=853 (A001349(7)), viol=0 for all four
```

**Full n = 11 sweep (expect many hours):**

```sh
SW=sweep2 ./run2.sh n11 -c 11
```

This prints the graph count, the number of `VIOL` lines (expected: 0) and the minimum slack for each conjecture. Per-part output goes to `code/out/n11_*.txt` (ignored by git). To use more cores, change the 4-way res/mod split in `run2.sh`.

**Other sweeps:**

```sh
SW=sweep2 ./run2.sh n10   -c 10            # all connected graphs, n = 10
SW=sweep2 ./run2.sh cub16 -c -D3 16        # connected subcubic graphs, n = 16
SW=sweep2 ./run2.sh sp12  -c 12 11:18      # n = 12 with 11 ≤ m ≤ 18
nauty-geng -cq 5 | ./blowup 1 2 3 4 6 10 20 50 150 1000
nauty-geng -cq 6 | ./blowup 1 2 4 10 100 1000
nauty-geng -c 6 -D3 | python3 gadget.py 60
```

## Verification

Run these from `code/`.

```sh
python3 verify.py all 8            # minimum slacks for every connected graph, n = 2..8, at 50 digits
python3 verify.py one <g6> ...     # re-evaluate specific graphs at 50 digits
```

The minima from `verify.py all 8` match the C sweeps to every printed digit. The near-tight graphs listed above were re-evaluated at 50 digits and their slacks are positive. `blowup.c` was checked against explicit graphs built by `blow_explicit.py`.

## Limitations

- The C sweeps use double precision with a 1e−9 tolerance. A clean run is strong evidence, not a proof.
- The pruning depends on the published bounds cited above.
- The full n = 12 case (about 1.64 × 10¹¹ graphs, A001349(12)) and dense graphs with n ≥ 12 outside the blow-up families were not covered.
