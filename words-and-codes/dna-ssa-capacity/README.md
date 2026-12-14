# Capacity of DNA secondary-structure-avoidance codes, stem length 4

> **AI-generated work.** Produced and checked by an AI system (Claude, by Anthropic). Not reviewed by a human. Please treat it as unreviewed.

## At a glance

### Statement

Lower bound on the capacity c₄ of DNA secondary-structure-avoidance codes with stem length 4: a generating set of 120 4-mers whose de Bruijn graph has spectral radius at least 3.0338, so c₄ ≥ log₂ 3.0338 ≈ 1.60112 bits per nucleotide.

### Status

| Kind | What |
|---|---|
| Certified | c₄ ≥ log₂ 3.0338 (exact rational Collatz–Wielandt certificate, standard-library checker) |
| Checked | 200 random 300-letter words from the set pass a direct check of the m-SSA definition |
| Proved | Nothing new; the graph argument is from arXiv:2304.11403 |
| Lean-checked | No |
| Audit | Not part of the 2026-12-14 proof audit |

### Depends on

- The generating-set argument (c_m ≥ log₂ ρ(G_S)): Chu–Wang–Zhang, arXiv:2304.11403 v1 (2023), from the literature; the argument is restated in [The problem](#the-problem).
- Collatz–Wielandt lower bound for the spectral radius of a non-negative matrix: standard.
- `verify_exact.py` and `check_walks.py`: own checkers, written separately from the search.

### How to rerun

```sh
cd words-and-codes/dna-ssa-capacity
python3 -I verify_exact.py generating_set_m4.txt 3.0338   # standard library only
python3 -I check_walks.py generating_set_m4.txt
python3 search_ls.py 4 1 33                               # the search (NumPy), about 2 minutes
```

### Prior published values (checked 2026-12-14)

| Value | Source |
|---|---|
| m = 4: log₂ ρ ≈ 1.5940, conjectured optimal | Chu–Wang–Zhang, arXiv:2304.11403 v1 (2023-04-22); the 2024 journal version (IEEE TMBMC) was not read |
| c₄ ≤ 1.75 (general upper bound) | Nguyen–Cai–Kiah–Dao–Immink, arXiv:2302.13714 v1 |

---

| Computed | Published value checked |
|---|---|
| 2026-12-14 | 2026-12-14 |

## The problem

A word over {A, C, G, T} is *m-SSA* (secondary-structure avoiding) if no two non-overlapping factors y, z of length at least m satisfy y = RC(z), where RC is the reverse complement. Such strands cannot form a hairpin whose stem has m or more Watson–Crick pairs. The capacity c_m is the limit of (1/n) log₂ of the number of m-SSA words of length n. Following arXiv:2304.11403, any set S of m-mers that contains exactly one word from each pair {w, RC(w)} with w ≠ RC(w), and no word with w = RC(w), gives c_m ≥ log₂ ρ(G_S), where G_S is the de Bruijn graph on (m−1)-mers whose edges are the words of S: every walk in G_S spells an m-SSA word, because a reverse-complement pair of length k ≥ m contains one of length m, and S holds no such pair.

## Published value

| Value | Source | Checked on |
|---|---|---|
| m = 4: generating set with ρ ≈ 3.0190, log₂ ρ ≈ 1.5940, conjectured optimal (not proved); m = 2: 1.1679 and m = 3: 1.5515, stated optimal | Chu, Wang, Zhang, *Improved constructions of secondary structure avoidance codes for DNA sequences*, [arXiv:2304.11403](https://arxiv.org/abs/2304.11403) v1 (2023-04-22, the only arXiv version) | 2026-12-14 |
| General upper bound c_m ≤ (1/m) log₂(4ᵐ/2), i.e. c₄ ≤ 1.75 | Nguyen, Cai, Kiah, Dao, Immink, [arXiv:2302.13714](https://arxiv.org/abs/2302.13714) v1 | 2026-12-14 |

The journal version (Wang, Chu, Ge, Zhang, *IEEE Trans. Molecular, Biological and Multi-Scale Communications*, 2024) could not be read from this environment, so whether it reports a different m = 4 value is **unchecked**.

## Our value

| Value | Construction file | Verified by |
|---|---|---|
| c₄ ≥ log₂ 3.0338 ≈ 1.60112 (search estimate ρ ≈ 3.033867, log₂ ρ ≈ 1.60116) | `generating_set_m4.txt` (120 words) | `verify_exact.py` (exact rational certificate), `check_walks.py` (direct definition check) |

**Comparison:** the certified lower bound 1.60112 is larger than the value 1.5940 that arXiv:2304.11403 v1 conjectures to be optimal for m = 4, by about 0.007 bits per nucleotide. It is a lower bound only; the exact c₄ is not known here. The general upper bound is 1.75.

## How it was found

`search_ls.py`: bit-flip hill climbing over the 120 binary choices (one word from each RC pair), restarts from random choices, spectral radius by NumPy `eigvals`. The m = 4 set came from `python3 search_ls.py 4 1 33` (seed 1, best at restart 31), about 2 minutes on one cloud core. The same script reproduces the published values for m = 2 (exhaustive over 64 choices: 1.16799) and m = 3 (1.55146 from a local search). This was a scouting run, not a long search.

## Verification

- `verify_exact.py` uses only the Python standard library. It checks that S is a valid generating set (exactly one word per RC pair, no self-RC word), then checks in exact rational arithmetic that a non-negative vector x satisfies A x ≥ λ x componentwise for λ = 3.0338, which proves ρ(A) ≥ λ (Collatz–Wielandt). With λ = 3.0339 the check fails, as expected.
- `check_walks.py` takes 200 random 300-letter walks in G_S and checks each word against the m-SSA definition directly (all pairs of non-overlapping length-4 factors), without using the graph argument. It also estimates ρ by power iteration in pure Python.

```
$ python3 -I verify_exact.py generating_set_m4.txt 3.0338
m = 4 |S| = 120 set valid: True
certificate A x >= lam x holds: True for lam = 15169/5000 = 3.0338
capacity lower bound log2(lam) = 1.601125980601828
$ python3 -I check_walks.py generating_set_m4.txt
rho ~ 3.0338668544412886 log2 1.6011577722519719
random walks passing direct SSA check: 200 /200
```

Certified: the lower bound c₄ ≥ log₂ 3.0338 (exact certificate plus the graph argument above). Only checked: the random-walk test, which is a sanity check of the definition.

## Files

| File | Purpose |
|---|---|
| `search_ls.py` | The search (`python3 search_ls.py m seed restarts`) |
| `generating_set_m4.txt` | The 120 chosen 4-mers |
| `verify_exact.py` | Exact certificate for the lower bound |
| `check_walks.py` | Direct definition check on random words |

## Limitations

- Only a lower bound. No upper bound better than 1.75 was computed, so this does not determine c₄.
- The 2024 journal version of the comparison paper was not read; it may contain a different m = 4 value.
- Scouting run only (a few minutes); a longer or smarter search will likely do better. See the project's round-4 scouting notes for the plan.
