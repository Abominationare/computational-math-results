# Capacity of DNA secondary-structure-avoidance codes, stem length 4

> **AI-generated work.** Produced and checked by an AI system (Claude, by Anthropic). Not reviewed by a human. Please treat it as unreviewed.

## At a glance

### Statement

Lower bound on the capacity c₄ of DNA secondary-structure-avoidance codes with stem length 4: a generating set of 120 4-mers whose de Bruijn graph has spectral radius at least 3.036861, so c₄ ≥ log₂ 3.036861 ≈ 1.602581 bits per nucleotide.

### Status

| Kind | What |
|---|---|
| Certified | c₄ ≥ log₂ 3.036861 (exact rational Collatz–Wielandt certificate, standard-library checker, together with the generating-set argument of arXiv:2304.11403) |
| Checked | Every word of length 14 spelled by the set (8,313,061 words) passes a direct check of the 4-SSA definition (C program); 200 random 300-letter words pass the same check in Python. 38 of 38 annealing runs end at the same set up to symmetry (ρ ≈ 3.0368616899, a root of an irreducible degree-23 factor of the characteristic polynomial) |
| Not shown | That this set is optimal. No upper bound better than 1.75 was computed; see [Upper bound: scoping only](#upper-bound-scoping-only) |
| Proved | Nothing new; the graph argument is from arXiv:2304.11403 |
| Lean-checked | No |
| Audit | Not audited |

### Depends on

- The generating-set argument (c_m ≥ log₂ ρ(G_S)): Chu–Wang–Zhang, arXiv:2304.11403 v1 (2023), from the literature; restated in [The problem](#the-problem), short enough to check by hand.
- The statement that c_m *equals* the maximum of log₂ ρ(G_S) over generating sets: Wang–Chu–Ge–Zhang, IEEE TMBMC 10(2), 2024 (abstract read; the full text was not readable here, so this is taken from the literature unchecked). It is only needed to read the annealing result as evidence about c₄ itself; the lower bound does not use it.
- Collatz–Wielandt lower bound for the spectral radius of a non-negative matrix: standard.
- `verify_exact.py`, `check_walks.py` (from the first PR, unchanged) and `verify_direct.c` (new): own checkers, written separately from the searches.

### How to rerun

```sh
cd words-and-codes/dna-ssa-capacity
./run_all.sh        # everything below, about 3 minutes on 4 cores
# or individually:
python3 -I verify_exact.py generating_set_m4_anneal.txt 3.036861   # exact certificate, standard library only
gcc -O2 -o verify_direct verify_direct.c && ./verify_direct generating_set_m4_anneal.txt 14
gcc -O3 -o search_sa search_sa.c -lm && ./search_sa 3000000 100 0.03 0.0003   # one annealing run, about 10 s
```

### Prior published values (checked 2026-12-14)

| Value | Source |
|---|---|
| m = 4: log₂ ρ ≈ 1.5940, conjectured optimal | Chu–Wang–Zhang, arXiv:2304.11403 v1 (2023-04-22, still the only arXiv version on 2026-12-14) |
| m = 2: 1.1679, m = 3: 1.5515, stated optimal; abstract gives no m = 4 value | Wang–Chu–Ge–Zhang, IEEE TMBMC 10(2):359–367, 2024, doi:10.1109/TMBMC.2024.3396404 (full text paywalled, not read) |
| c₄ ≤ 1.75 (general upper bound) | Nguyen–Cai–Kiah–Dao–Immink, arXiv:2302.13714 v1 |

---

| Computed | Published value checked |
|---|---|
| 2026-12-14 (scouting hill climb, then annealing in C the same day) | 2026-12-14 |

## The problem

A word over {A, C, G, T} is *m-SSA* (secondary-structure avoiding) if no two non-overlapping factors y, z of length at least m satisfy y = RC(z), where RC is the reverse complement. Such strands cannot form a hairpin whose stem has m or more Watson–Crick pairs. The capacity c_m is the limit of (1/n) log₂ of the number of m-SSA words of length n. Following arXiv:2304.11403, any set S of m-mers that contains exactly one word from each pair {w, RC(w)} with w ≠ RC(w), and no word with w = RC(w), gives c_m ≥ log₂ ρ(G_S), where G_S is the de Bruijn graph on (m−1)-mers whose edges are the words of S: every walk in G_S spells an m-SSA word, because a reverse-complement pair of length k ≥ m contains one of length m, and S holds no such pair. For m = 4 there are 120 such pairs, so 2¹²⁰ generating sets.

## Published values and later work (checked 2026-12-14)

| Value | Source | Checked on |
|---|---|---|
| m = 4: generating set with ρ ≈ 3.0190, log₂ ρ ≈ 1.5940, conjectured optimal (not proved); m = 2: 1.1679 and m = 3: 1.5515, stated optimal | Chu, Wang, Zhang, *Improved constructions of secondary structure avoidance codes for DNA sequences*, [arXiv:2304.11403](https://arxiv.org/abs/2304.11403) v1 (2023-04-22, the only arXiv version); also ISTC 2023 | 2026-12-14 |
| Journal version: capacity characterised as a constrained system; m = 2, 3 optimal; generating-set strategy for even m ≥ 4 (Section V) | Wang, Chu, Ge, Zhang, *The Capacity of Secondary Structure Avoidance Codes for DNA Sequences*, IEEE TMBMC 10(2):359–367 (published 2024-05-03), [doi:10.1109/TMBMC.2024.3396404](https://doi.org/10.1109/TMBMC.2024.3396404) | 2026-12-14, abstract and section list only (full text paywalled) |
| Generalisation to (m, d)-SSA (stems with up to d mismatches) | Ma, Zhang, *The Capacity of (m,d)-Secondary Structure Avoidance Systems*, ISIT 2026, [doi:10.1109/ISIT62367.2026.11653698](https://doi.org/10.1109/ISIT62367.2026.11653698) | 2026-12-14, abstract only; it gives no m = 4 value for the plain (d = 0) case |
| General upper bound c_m ≤ (1/m) log₂(4ᵐ/2), i.e. c₄ ≤ 1.75 | Nguyen, Cai, Kiah, Dao, Immink, [arXiv:2302.13714](https://arxiv.org/abs/2302.13714) v1 | 2026-12-14 |

Searches on 2026-12-14 (arXiv, IEEE Xplore citations of the journal version, GitHub, Zenodo) found no other m = 4 value. Because the journal and ISIT full texts were not read, a better m = 4 value printed in them cannot be ruled out.

## Our values

| Date | Value | Construction file | Verified by |
|---|---|---|---|
| 2026-12-14 (annealing) | c₄ ≥ log₂ 3.036861 ≈ 1.602581 (search value ρ ≈ 3.0368616899, log₂ ρ ≈ 1.6025812) | `generating_set_m4_anneal.txt` | `verify_exact.py` (exact certificate), `verify_direct.c` (exhaustive direct check to length 14), `check_walks.py` (random words) |
| 2026-12-14 (scouting hill climb, first PR) | c₄ ≥ log₂ 3.0338 ≈ 1.60112 | `generating_set_m4.txt` | `verify_exact.py`, `check_walks.py` |

**Comparison:** the certified lower bound 1.602581 is larger than the value 1.5940 that arXiv:2304.11403 v1 conjectures to be optimal for m = 4, by about 0.0086 bits per nucleotide, and larger than the scouting value 1.60112 by about 0.0015. It is a lower bound only. The general upper bound is 1.75.

## How it was found

**Method selection** (about 15 minutes, 2 formulations). Baseline: the scouting NumPy bit-flip hill climb (`search_ls.py`), ρ ≈ 3.03387 after about 2 minutes. Formulation 2: simulated annealing in C (`search_sa.c`) over the 120 binary choices, one random flip per step, ρ by power iteration on A + I warm-started from the previous vector. One 200,000-step run (0.7 s) reached ρ ≈ 3.03686, so the annealing search was scaled and no third formulation was tried.

**Runs** (`runs/anneal_runs_2026-12-14.txt`): 6 runs of 300,000 steps and 32 runs of 3,000,000 steps with four starting temperatures (0.03–0.2), about 7 CPU-minutes in all. All 38 runs ended at ρ = 3.0368616899. `orbits.py` shows that the 38 final sets are one orbit of size 8 under the 16 symmetries that preserve reverse-complement pairs (letter permutations commuting with the complement, with or without reversing the words). In the set found, each of the 120 single flips lowers ρ by at least 0.0017, so it is a strict local maximum. The characteristic polynomial is x⁴¹ times an irreducible factor of degree 23 whose largest real root is ρ.

This repeated convergence is evidence, not proof, that the set is optimal.

## Verification

- `verify_exact.py` (unchanged from the first PR; standard library only) checks that S is a valid generating set, then checks in exact rational arithmetic that a non-negative vector x satisfies A x ≥ λ x componentwise for λ = 3.036861, which proves ρ(A) ≥ λ. With λ = 3.036862 the check fails.
- `verify_direct.c` (new, written separately from the search) checks set validity again and then enumerates **every** word of length 14 all of whose 4-mers lie in S (8,313,061 words), testing each against the 4-SSA definition directly: no positions i, j with |i − j| ≥ 4 and factor j equal to the reverse complement of factor i. None fail. As a control, run on all 256 4-mers it reports 3,060 violating words of length 9, and the set check rejects it. It also prints exact word counts, whose ratios approach ρ (3.0375 at n = 14).
- `check_walks.py` (unchanged) tests 200 random 300-letter words in the same way and estimates ρ by power iteration in pure Python.

```
$ python3 -I verify_exact.py generating_set_m4_anneal.txt 3.036861
m = 4 |S| = 120 set valid: True
certificate A x >= lam x holds: True for lam = 3036861/1000000 = 3.036861
capacity lower bound log2(lam) = 1.602580876500123
$ ./verify_direct generating_set_m4_anneal.txt 14 | tail -1
words of length 14 checked exhaustively: 8313061, violating 4-SSA: 0
$ python3 -I check_walks.py generating_set_m4_anneal.txt
rho ~ 3.0368616899419507 log2 1.6025812042647847
random walks passing direct SSA check: 200 /200
```

Certified: the lower bound c₄ ≥ log₂ 3.036861. Only checked: the direct-definition tests (finite length) and the repeated convergence of the search.

## Upper bound: scoping only

No upper bound was attempted. Two cheap scoping steps were run to size the job:

1. **Windowed relaxation** (`scope_window.c`): forbid a 4-mer and its reverse complement only when they start between 4 and D positions apart. Every 4-SSA word satisfies this, so its capacity bounds c₄ from above (up to floating point). For D = 4, 5, 6, 7 it gives log₂ 1.9943, 1.9887, 1.9844, 1.9802: much weaker than 1.75 and improving very slowly, so this route is not useful.
2. **Branch and bound over the 120 pairs** (`scope_bb.c`): at each node, the fixed pairs keep their chosen word and every free pair keeps both words, which bounds ρ of every completion from above; prune when the bound is at most 3.0368616899. A Knuth random-probe estimate (500–1,000 probes, three branching rules) puts the tree at about 3–6 × 10¹¹ nodes (mean depth about 36), at about 70,000 nodes per second per core in the current code. That is roughly 50–80 core-days before using the order-16 symmetry or warm starts. A proof would also need rigorous (exact or interval) bounds at every pruned node, and would rest on the journal theorem that c₄ equals the maximum over generating sets.

## Files

| File | Purpose |
|---|---|
| `search_ls.py` | Scouting hill climb (NumPy), first PR |
| `search_sa.c` | Simulated annealing (`./search_sa steps seed T0 T1 [start_set]`) |
| `generating_set_m4.txt` | Scouting set, ρ ≥ 3.0338 |
| `generating_set_m4_anneal.txt` | Annealing set, ρ ≥ 3.036861 |
| `runs/anneal_runs_2026-12-14.txt` | ρ and final set of each of the 38 annealing runs |
| `orbits.py` | Groups sets into symmetry orbits |
| `verify_exact.py` | Exact certificate for the lower bound |
| `verify_direct.c` | Exhaustive direct definition check to a given length |
| `check_walks.py` | Direct definition check on random words |
| `scope_window.c`, `scope_bb.c` | Upper-bound scoping (relaxation; branch-and-bound size estimate) |
| `run_all.sh` | Reruns all of the above |

## Limitations

- Only a lower bound; c₄ is not determined. The upper bound is still 1.75.
- The journal and ISIT 2026 full texts were not read, so a better published m = 4 value cannot be ruled out.
- The scoping numbers are floating-point estimates for planning, not bounds (except the windowed relaxation, which is a valid but weak bound up to rounding).
- The RNA variant with G·U pairs was not attempted.
