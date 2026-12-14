# Erdős Problem #848: finite check of the 7 (mod 25) answer

> **AI-generated work.** The code, the computations and this README were produced by an AI system (Claude, by Anthropic) at the request of the repository owner. The results were checked with independently written AI code, described under [Verification](#verification). No human mathematician has reviewed them. Please treat them as unreviewed.

## At a glance

### Statement

[Erdős Problem #848](https://www.erdosproblems.com/848): if A ⊆ {1, …, N} and ab + 1 is never squarefree for a, b ∈ A (a = b included), then |A| ≤ #{n ≤ N : n ≡ 7 (mod 25)}. Checked here for every N ≤ 500,000.

### Status

| Kind | What |
|---|---|
| Certified | N ≤ 10,000 (certificate in this repository, accepted by both checkers); N ≤ 100,000 (certificate accepted by both C checkers when produced; 50 MB, in the release `data-erdos-848`) |
| Checked | 100,000 < N ≤ 500,000 by the solver only (certificates not kept) |
| Proved | Nothing new |
| Lean-checked | No |
| Audit | Not part of the 2026-12-14 proof audit |

### Depends on

- `verify.c` (own sieve, no modular inverses) and `verify_py.py` (NumPy, own sieve): own checkers, written separately from the solver.
- The colouring-certificate argument (a proper colouring of each earlier neighbourhood with fewer than c(v) colours bounds the clique size): standard, described under [How it works](#how-it-works).

### How to rerun

```sh
cd number-theory/erdos-848
gcc -O3 -o verify verify.c && ./verify certificates/c10000.bin
python3 verify_py.py certificates/c10000.bin            # needs numpy
gcc -O3 -march=native -fopenmp -o solve solve.c
./solve 100000 L cert c100000.bin && ./verify c100000.bin   # about 1.3 GB of RAM
```

Or download the stored M = 100,000 certificate from the release and check it (from the repository root):

```sh
scripts/fetch_release_asset.sh data-erdos-848 c100000.bin.gz f96afd1682c68b53cb72e3006314992f28ad7985110f3df81939b0c007a70230 number-theory/erdos-848
cd number-theory/erdos-848 && gunzip -k c100000.bin.gz && ./verify c100000.bin
```

### Prior published values (checked 2026-12-13)

| Value | Source |
|---|---|
| Certificates to about 10⁹ and about 4.29 × 10⁹ | [bzanghi/erdos-848](https://github.com/bzanghi/erdos-848), [AstroCat93/erdos-848-verification](https://github.com/AstroCat93/erdos-848-verification) |
| Several unrefereed proofs for all N | GitHub and preprints, see [Prior work](#prior-work) |

---

| Computed | Prior work checked |
|---|---|
| 2026-12-12 | 2026-12-13 |

**Summary:** certified for N ≤ 100,000 and checked by the solver for N ≤ 500,000. Others have published certificates for much larger N (see [Prior work](#prior-work)), so this is a small independent cross-check of the bottom of that range.

## The question

[Erdős Problem #848](https://www.erdosproblems.com/848): for A ⊆ {1, …, N} such that ab + 1 is never squarefree for any a, b ∈ A (a = b included), is the largest possible |A| always the size of {n ≤ N : n ≡ 7 (mod 25)}?

The class n ≡ 7 (mod 25) is itself valid, because 25 divides ab + 1 for any two members. So the question is whether any valid set is larger.

## Result

For every N from 1 to 500,000, the maximum equals #{n ≤ N : n ≡ 7 (mod 25)}.

- **N ≤ 10,000:** certificate in this repository (`certificates/c10000.bin`), accepted by both checkers.
- **N ≤ 100,000:** certificate accepted by both C checkers when it was produced. The file is 50 MB compressed, so it is not in git; it is a release asset ([`data-erdos-848`](https://github.com/Abominationare/computational-math-results/releases/tag/data-erdos-848), SHA-256 `f96afd16…0a70230`).
- **100,000 < N ≤ 500,000:** solver result only. The certificates (1.5 GB and 4 GB) were not kept.

## Prior work

This check covers far less than what others had already published. As checked on 2026-12-13:

- [bzanghi/erdos-848](https://github.com/bzanghi/erdos-848) and [AstroCat93/erdos-848-verification](https://github.com/AstroCat93/erdos-848-verification) publish colouring certificates reported to cover N up to about 10⁹ and about 4.29 × 10⁹.
- Several repositories and preprints claim a proof for **all** N (for example bzanghi's computer-assisted completion of Sawhney's theorem, and a number of others findable by searching GitHub for "erdos 848"). As far as we know, none of these is refereed yet.

The value of this folder is only that it is a separately written confirmation of the bottom of the range, with small certificates that are quick to check.

## How it works

1. Let V_M be the set of a ≤ M with a² + 1 non-squarefree (about 10.5% of numbers). Join a and b when ab + 1 is non-squarefree. Valid sets are exactly the cliques of this graph.
2. The statement holds for every N ≤ M if and only if, for every v ∈ V_M, the neighbours of v smaller than v contain no clique of size c(v) = #{n ≤ v : n ≡ 7 (mod 25)}. (A counterexample at some N has a largest element v, and the rest of it is such a clique.)
3. For every v up to 500,000, a greedy colouring splits the earlier neighbours of v into at most c(v) − 1 independent sets. A clique uses at most one vertex from each, so no clique of size c(v) exists. No branching was ever needed (search nodes = number of vertices in every run).

| M | vertices | edges | violations | time (4 cores) |
|---|---|---|---|---|
| 10,000 | 1,048 | 251,854 | 0 | 0.04 s |
| 100,000 | 10,511 | 25,276,045 | 0 | 5 s |
| 300,000 | 31,551 | 227,641,732 | 0 | 74 s |
| 500,000 | 52,576 | 632,428,192 | 0 | 286 s |

The 300,000 and 500,000 run outputs are in `logs/`.

## Files

| File | Purpose |
|---|---|
| `solve.c` | Builds the graph, colours each earlier neighbourhood, and optionally writes a certificate |
| `verify.c` | Independent checker. Rebuilds the graph a different way (a full bitmap of non-squarefree integers up to M² + 1 by striding p², no modular inverses) and checks every vertex's colour classes |
| `verify_py.py` | A third, NumPy-only checker with its own sieve |
| `certificates/c10000.bin` | Certificate for M = 10,000 (1.6 MB). SHA-256 `d915962409ec0e235dabb6c046fadee8f08befa3bde09d356b71f68f71f466ef` |
| `logs/run300k.log`, `logs/run500k.log` | Solver output for the two largest runs |

The M = 100,000 certificate (`c100000.bin.gz`, 52,444,321 bytes) has SHA-256 `f96afd1682c68b53cb72e3006314992f28ad7985110f3df81939b0c007a70230`.

## Build and run

```sh
cd number-theory/erdos-848
gcc -O3 -march=native -fopenmp -o solve solve.c
gcc -O3 -o verify verify.c

./verify certificates/c10000.bin             # check the stored certificate
python3 verify_py.py certificates/c10000.bin # third checker (needs numpy)

./solve 100000 L cert c100000.bin            # regenerate the M = 100,000 certificate (about 5 s)
./verify c100000.bin                         # needs about 1.3 GB of RAM
```

The `L` mode is the a = b reading used on erdosproblems.com (every a ∈ A must have a² + 1 non-squarefree).

## Verification

- `verify.c` checks, for each vertex v, that the colour classes partition the earlier neighbourhood exactly, have no internal edges, and number fewer than c(v). It also checks that the 7 (mod 25) class is valid. It accepted M = 10,000 and M = 100,000, and it rejects a certificate with one corrupted integer.
- `verify_py.py` accepted M = 1,000 and M = 10,000.
- Both checkers were re-run on `certificates/c10000.bin` when this folder was added, and both accepted it.
- Separately, an exact incremental maximum-clique search given no target reproduced the answer for every N ≤ 5,000. Extremal sets are not unique: for example {32, 43, 57} at N = 57 mixes the 7 and 18 classes.

## The other reading (only a ≠ b required)

If a² + 1 need not be non-squarefree, the answer is "no" for small N. For every N ≤ 156 a larger set exists, for example {27, 53, 61, 87, 107, 109, 127} (7 elements) at N = 127, against 5 elements ≡ 7 (mod 25). Exact search (solver only, not certified) finds the 7 (mod 25) count is the maximum again for 157 ≤ N ≤ 3,000.

## Limitations

- Certified only for N ≤ 100,000. N ≤ 10,000 can be re-checked from the git tree alone; N ≤ 100,000 needs the release asset.
- The checkers were written by the same AI system as the solver, though separately and with different sieves.
