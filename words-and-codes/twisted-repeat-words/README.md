# Words avoiding a block followed by a twisted copy, x·σ(x)

> **AI-generated and AI-verified.** Everything here (code, numbers, proofs, matching, write-up) was produced by an AI system (Claude, by Anthropic) and checked by separately written AI code. No human has reviewed it.

## At a glance

### Statement

Counts of words over k letters with no factor x·σ(x), |x| ≥ m, for reversed twists σ(x) = π(xᴿ) (proved rational generating functions in 41 settings) and letterwise twists σ(x) = π(x) (13 tables with proved growth upper bounds); the ternary (0 1) twist with m = 1 equals self-avoiding walks on the ladder (A038577).

### Status

| Kind | What | |
|---|---|---|
| Proved | Section 1 generating functions (computer proof: automaton plus exact recurrence check), the involution statement, the ladder identity, the section 3 growth upper bounds (exact Collatz–Wielandt inequality) | Audited 2026-12-14: passed |
| Lean-checked | The nesting lemma, the involution statement, and the ladder identity (counts equal A038577 for every n) | See [lean/](../../lean/README.md); statement review 2026-12-14 passed |
| Conjectured | Closed forms for reversal with m = 2, 3 and all k (proved for k ≤ 6) | |
| Checked | Section 3 counts by two programs on the ranges in [Verification](#verification); terms beyond rest on one program | |

Audit (2026-12-14, passed): a separate AI session re-derived the nesting lemma, the recurrence-check argument, the involution bijection and the ladder bijection, and found no gap. An independent transfer-matrix count confirms all 41 generating functions (exactly for 39, modulo a prime for k = 5, 6 with m = 3), and the growth-bound method was checked. Its three minor notes (range of the ladder closed form, number of stored terms, the last-ratio column) are fixed in this README. Details: [audit report](../../audits/2026-12-14-adversarial/README.md). The audit is AI work and has not been reviewed by a person.

### Depends on

- Nesting lemma, recurrence-check argument, involution and ladder bijections (own proofs): audited 2026-12-14; nesting, involution and ladder Lean-checked.
- Automaton construction code (`code/autom.py`, `code/regular.py`): cross-checked by two independent counters, not formally verified.
- Collatz–Wielandt bound for non-negative matrices: standard.
- Zeilberger, arXiv:math/9506214 (1995), closed form for A038577: literature, used only as a cross-check.
- OEIS comparison: OEIS snapshot of 2026-12-13 and the matcher in [permutation-counts/oeis-scouting-2026-12](../../permutation-counts/oeis-scouting-2026-12/).

### How to rerun

```sh
cd words-and-codes/twisted-repeat-words
./run_all.sh     # gcc with OpenMP, Python 3 with numpy, scipy, sympy; about 70 minutes on 4 cores
```

### Prior published values (checked 2026-12-13)

| Value | Source |
|---|---|
| Binary reversal m = 2 counts (from n = 3) | OEIS A245989 |
| Ladder self-avoiding walks | OEIS A038577; Zeilberger, arXiv:math/9506214 |
| Binary antisquares m = 2 | OEIS A307732; arXiv:2209.09223 |
| No count tables for the other settings | arXiv:1911.11704, 1911.12464, 1904.09157, 2209.09223; OEIS snapshot 2026-12-13 |

---

Computed 2026-12-13. Follow-up to family 3 of the [OEIS scouting folder](../../permutation-counts/oeis-scouting-2026-12/), where 19 of the 28 non-trivial settings were not found in the OEIS.

## The question

Fix an alphabet {0, …, k−1}, a minimum length m and a twist σ. Count the words of length n that contain no factor x·σ(x) with |x| ≥ m. Two kinds of twist are used:

- **Reversed twists**: σ(x) = π(xᴿ), the reversal of x with a letter permutation π applied to every letter. π = identity gives even palindromes, π = complement (k = 2) gives antipalindromes, π = +1 mod k is the "shifted reversal" of the scouting run.
- **Letterwise twists**: σ(x) = π(x). π = identity gives squares, π = complement (k = 2) gives antisquares, π = +1 mod 3 is the "shift" of the scouting run. The transposition (0 1) on three letters is added here as a further twist.

## Summary

| Part | What is shown | Status |
|---|---|---|
| All reversed twists, k = 2..4, m ≤ 4 (k = 2 also m = 5; reversal for k = 5, 6, m = 2, 3) | Exact rational generating function, recurrence, growth rate (41 settings, 31 of them with m ≥ 2) | **Proved** (computer proof: finite automaton plus an exact recurrence check, see below) |
| Reversed twist with π an involution | Same counts as plain reversal | **Proved** (short bijection, below), and machine-checked in Lean 4 (2026-12-14, [lean/](../../lean/README.md)) |
| Reversal, m = 2 and m = 3, general k | Closed forms for the denominator | Proved for each k = 2..6; **conjectured** for all k |
| Transposition (0 1) on 3 letters, m = 1 | Equal to self-avoiding walks on the ladder Z × {0, 1}, [A038577](https://oeis.org/A038577) | **Proved** (bijection, below), and machine-checked in Lean 4 (2026-12-14, [lean/](../../lean/README.md)); also checked to n = 44 |
| Letterwise twists, 13 settings | Tables to n = 22–62, certified upper bounds on the growth rate | Counts **checked** by two independent programs; bounds **proved** by an exact eigenvector inequality; no recurrence found |

All reversed and letterwise sequences of this folder with m ≥ 2 were **not found in the OEIS** snapshot of 2026-12-13, apart from the cases listed under "OEIS comparison". That is a statement about the snapshot only.

## Prior work checked (2026-12-13)

- Rampersad and Shallit and coauthors study avoidance of x·xᴿ and related patterns. [Words avoiding reversed factors, revisited](https://arxiv.org/abs/1911.11704) (Lucas Mol, Rampersad, Shallit) counts words that avoid *all* reversed factors of length ≥ ℓ (not only adjacent x·xᴿ), e.g. 6F_{n+1} for ternary ℓ = 3. [Words with few palindromes, revisited](https://arxiv.org/abs/1911.12464) counts words with both even palindromes of length > ℓ and odd ones of length > m excluded; it never leaves the odd ones free, which is the case here. Neither has the tables here.
- [New results on pseudosquare avoidance](https://arxiv.org/abs/1904.09157) (Ng, Ochem, Rampersad, Shallit) proves existence results for x·p(x), x·t(x) and morphic images, and gives longest-word lengths, but no counts.
- [Antisquares and critical exponents](https://arxiv.org/abs/2209.09223) (Baranwal, Currie, Mol, Ochem, Rampersad, Shallit, DMTCS 2023) counts binary words whose only antisquares are 01 and 10 (Θ(ψⁿ), ψ ≈ 1.46557), which is the m = 2 antisquare case, already in the OEIS as A307732. The m = 3 and m = 4 antisquare counts here were not found there.
- Ternary words avoiding squares of period ≥ 2, 3, 4: no counts found in the square-free growth literature (e.g. [arXiv:2012.03926](https://arxiv.org/abs/2012.03926), Shur's growth-rate surveys).
- Self-avoiding walks on the ladder: [A038577](https://oeis.org/A038577) and D. Zeilberger, [Self avoiding walks, the language of science and Fibonacci numbers](https://arxiv.org/abs/math/9506214) (1995), which gives 8F(n) − n (n even), 8F(n) − 4 (n odd), for n ≥ 2.

## 1. Reversed twists are regular: proved generating functions

**Nesting lemma.** If w = x·π(xᴿ) with |x| = L > m, write x = a·x′. Then w = a·x′·π(x′ᴿ)·π(a), so w contains x′·π(x′ᴿ) with |x′| = L − 1. Hence avoiding |x| ≥ m is the same as avoiding |x| = m: a finite set of k^m forbidden factors of length 2m, so the language is regular.

**Method** (`code/autom.py`, `code/regular.py`). Aho–Corasick automaton of the forbidden factors, Moore minimisation, counts a(n) = e·Aⁿ·1 from the minimal automaton with M states. A recurrence is found by Berlekamp–Massey modulo four primes and lifted to integers, then checked **exactly over the integers** on every n ≤ N with N ≥ L + M − 1 (L = recurrence order). This is a proof: b(j) = a(j+L) − Σ cᵢ a(j+L−i) equals e·Aʲ·R(A)·1, so it satisfies the minimal polynomial of A (degree ≤ M); being zero for M consecutive j it is zero for all j. The generating function is then the reduced fraction, and the growth rate is the spectral radius of A (computed in floating point; it is the reciprocal of the least positive root of the denominator).

Full numerators, denominators, recurrences and 49 to 61 terms of each (depending on the setting) are in [data/regular_results.json](data/regular_results.json).

| k | twist σ(x) = π(xᴿ) | m | a(0), a(1), … | min. DFA states | recurrence order | GF denominator degree | growth rate |
|---|---|---|---|---|---|---|---|
| 2 | reversal (= complement-reversal) | 2 | 1, 2, 4, 8, 12, 18, 26, 38, 56, 82, 120, 176, … | 11 | 6 | 3 | 1.465571232 |
| 2 | reversal (= complement-reversal) | 3 | 1, 2, 4, 8, 16, 32, 56, 98, 170, 294, 508, 878, … | 31 | 13 | 8 | 1.729831483 |
| 2 | reversal (= complement-reversal) | 4 | 1, 2, 4, 8, 16, 32, 64, 128, 240, 450, 842, 1574, … | 79 | 27 | 20 | 1.868544366 |
| 2 | reversal (= complement-reversal) | 5 | 1, 2, 4, …, 512, 992, 1922, 3722, 7206, … | 191 | 59 | 50 | 1.935489290 |
| 3 | reversal (= reversal then (0 1)) | 2 | 1, 3, 9, 27, 72, 192, 510, 1356, 3606, 9588, … | 22 | 6 | 3 | 2.658967082 |
| 3 | reversal then +1 mod 3 | 2 | 1, 3, 9, 27, 72, 192, 513, 1371, 3666, 9804, … | 22 | 8 | 5 | 2.674545971 |
| 3 | reversal (= reversal then (0 1)) | 3 | 1, 3, 9, 27, 81, 243, 702, 2028, 5856, 16908, … | 94 | 13 | 8 | 2.887203138 |
| 3 | reversal then +1 mod 3 | 3 | 1, 3, 9, 27, 81, 243, 702, 2028, 5859, 16923, … | 94 | 26 | 21 | 2.888697954 |
| 3 | reversal (= reversal then (0 1)) | 4 | 1, 3, 9, …, 2187, 6480, 19200, 56886, 168540, … | 364 | 31 | 24 | 2.962732239 |
| 3 | reversal then +1 mod 3 | 4 | 1, 3, 9, …, 2187, 6480, 19200, 56889, 168561, … | 364 | 85 | 77 | 2.963010396 |
| 4 | reversal (= then (0 1), = then (0 1)(2 3)) | 2 | 1, 4, 16, 64, 240, 900, 3372, 12636, 47352, … | 37 | 6 | 3 | 3.747346540 |
| 4 | reversal then (0 1 2) | 2 | 1, 4, 16, 64, 240, 900, 3375, 12657, 47469, … | 37 | 13 | 10 | 3.750439197 |
| 4 | reversal then +1 mod 4 | 2 | 1, 4, 16, 64, 240, 900, 3376, 12664, 47508, … | 37 | 8 | 5 | 3.751464841 |
| 4 | reversal (= then (0 1), = then (0 1)(2 3)) | 3 | 1, 4, 16, 64, 256, 1024, 4032, 15876, 62508, … | 213 | 13 | 8 | 3.937202576 |
| 4 | reversal then (0 1 2) | 3 | 1, 4, 16, 64, 256, 1024, 4032, 15876, 62511, … | 213 | 44 | 39 | 3.937388451 |
| 4 | reversal then +1 mod 4 | 3 | 1, 4, 16, 64, 256, 1024, 4032, 15876, 62512, … | 213 | 26 | 21 | 3.937451408 |

m = 1 is trivial for every reversed twist: it only forbids the k factors a·π(a), one forbidden follower per letter, so the count is k(k−1)^{n−1} for n ≥ 1.

Examples of the proved generating functions:

- k = 2, reversal, m = 2: (1 + x + 2x² + 3x³ + 2x⁴ + 2x⁵) / (1 − x − x³), so a(n) = a(n−1) + a(n−3) for n ≥ 6. This proves the recurrence behind the scouting observation that the counts equal [A245989](https://oeis.org/A245989) from n = 3 on (A245989 has the same denominator, Barker 2018).
- k = 2, reversal, m = 3: denominator 1 − x − x³ − 2x⁵ − 2x⁶ − 2x⁸.
- k = 3, reversal, m = 2: (1 + x + 2x² + 4x³ + 3x⁴ + 3x⁵) / (1 − 2x − x² − 2x³).

**Involutions give the same counts as plain reversal (proved).** If π² = id, map w to w′ with w′ᵢ = πⁱ(wᵢ) (π applied at odd positions). This is a bijection on words of each length. In a factor x·π(xᴿ) starting at position s, the letters xⱼ and π(xⱼ) sit at positions s + j and s + 2L − 1 − j, whose difference 2L − 1 − 2j is odd; after the map both become π^{s+j}(xⱼ), so the factor becomes an even palindrome of the same length, and conversely. Hence every involution π (complement for k = 2, (0 1) for k = 3, (0 1) and (0 1)(2 3) for k = 4) gives exactly the reversal counts, matching the table. Twists by 3-cycles and 4-cycles give different counts.

**Pattern for plain reversal in general k (conjecture).** The proved denominators for k = 2, 3, 4, 5, 6 all fit

- m = 2: 1 − (k−1)x − (k−2)x² − (k−1)x³, numerator 1 + x + 2x² + (k+1)x³ + kx⁴ + kx⁵;
- m = 3: 1 − (k−1)x − (k−2)x² − (2k−3)x³ − (k−2)x⁴ − (k²−2)x⁵ − k(k−1)x⁶ − k(k−2)x⁷ − k(k−1)x⁸.

Each of the five cases is proved by the automaton; the formulas for all k are a conjecture.

## 2. The ladder: transposition (0 1) on three letters, m = 1

For σ(x) = π(x) with π = (0 1), letter 2 fixed, and m = 1, the counts are 1, 3, 6, 12, 20, 36, 58, 100, 160, 268, … They equal [A038577](https://oeis.org/A038577), self-avoiding walks of length n on the ladder Z × {0, 1}, and the matcher found this on all 37 terms listed in the snapshot. **Proof of equality for all n:** read 0 as a step right, 1 as a step left and 2 as a step to the other row. Every word is a walk from the origin, and every walk arises once. A factor x·π(x) is a closed sub-walk, because π(x) undoes the horizontal displacement of x and repeats its vertical steps (an even total). Conversely, a walk that revisits a point contains a shortest closed sub-walk, which is a simple cycle of the ladder: a step and its reverse (01, 10, 22), or the boundary of a 2 × (r+1) rectangle, whose words are the rotations of 0ʳ2 1ʳ2. Each of these has the form y·π(y): for 0ʳ2·1ʳ2 take y = 0ʳ2, and a rotation of y·π(y) by j letters is y′·π(y′) with y′ = y[j:]·π(y[:j]) because π² = id. So the word avoids x·π(x) exactly when the walk is self-avoiding. Consequently a(n) = 8F(n) − n for even n ≥ 2 and 8F(n) − 4 for odd n ≥ 3 (Zeilberger; OEIS A038577; at n = 1 the odd formula gives 4, while a(1) = 3). This agrees with the 43 computed terms for 2 ≤ n ≤ 44 (`code/ladder.py`, which also enumerates the walks directly for n ≤ 30; its output line says "all 45 table terms", the length of the table n = 0..44, but the check starts at n = 2).

The same reading on Z² (k = 4, π = (0 1)(2 3)) gives 1, 4, 12, 36, 100, 284, 780, 2172, 5980, …: equal to self-avoiding walks on the square lattice ([A001411](https://oeis.org/A001411)) up to n = 7 and different from n = 8 on (5980 against 5916), because the L-tromino boundary (length 8) is the first simple cycle that is not of the form y·π(y). Checked, not part of the main tables.

## 3. Letterwise twists: longer tables and growth bounds

These languages are not shown to be regular, and no linear recurrence was found (Berlekamp–Massey needs order about half the number of terms, the usual sign of no short recurrence), except for the ladder case above.

**Counts.** `code/runs.c`: depth-first search keeping, for every L, the length r[L] of the current run of positions with wᵢ = π(w_{i−L}); the word ends in x·π(x) with |x| = L exactly when r[L] ≥ L. OpenMP over prefixes, last level counted without recursion. Runs of 2–6 minutes each on 4 cloud cores (`data/tables/run_log.txt`).

**Growth upper bounds (proved).** The language is contained in the regular language that forbids only m ≤ |x| ≤ M, so its growth rate is at most the spectral radius of that automaton. `code/upper.py` builds the minimal automaton and, for each strongly connected component, takes a numerical Perron vector v > 0 and evaluates max (Av)ᵢ/vᵢ in exact rational arithmetic, which bounds the spectral radius from above (Collatz–Wielandt). The bound printed is rounded up.

| k | twist π (σ(x) = π(x)) | m | terms up to n | last three terms | a(n)/a(n−1) at the end | proved upper bound on growth rate |
|---|---|---|---|---|---|---|
| 2 | complement (antisquares) | 3 | 41 | 4178516430, 7200568614, 12408310106 | 1.72324 | 1.723255542 (\|x\| ≤ 18) |
| 2 | complement (antisquares) | 4 | 36 | 2886887606, 5388640726, 10058324726 | 1.86658 | 1.866585441 (\|x\| ≤ 18) |
| 3 | +1 mod 3 | 1 | 62 | 756460644, 935593698, 1155327984 | 1.23486 | 1.341225373 (\|x\| ≤ 11) |
| 3 | identity (squares) | 2 | 24 | 2205262218, 5713990614, 14805269430 | 2.59106 | 2.591072530 (\|x\| ≤ 11) |
| 3 | (0 1) | 2 | 24 | 2575618668, 6738666300, 17630472208 | 2.61631 | 2.616330013 (\|x\| ≤ 11) |
| 3 | +1 mod 3 | 2 | 24 | 2782415412, 7313835336, 19224983742 | 2.62858 | 2.628593093 (\|x\| ≤ 11) |
| 3 | identity (squares) | 3 | 23 | 5602834266, 16139031276, 46488780504 | 2.88052 | 2.880518624 (\|x\| ≤ 11) |
| 3 | (0 1) | 3 | 23 | 5643844770, 16266126588, 46880715496 | 2.88211 | 2.882106888 (\|x\| ≤ 11) |
| 3 | +1 mod 3 | 3 | 23 | 5663358192, 16326625266, 47067358839 | 2.88286 | 2.882859105 (\|x\| ≤ 11) |
| 3 | identity (squares) | 4 | 22 | 2973472470, 8806958958, 26084676006 | 2.96183 | 2.961831335 (\|x\| ≤ 11) |
| 3 | (0 1) | 4 | 22 | 2975627474, 8813955744, 26107220318 | 2.96203 | 2.962037874 (\|x\| ≤ 11) |
| 3 | +1 mod 3 | 4 | 22 | 2976743865, 8817581226, 26118902658 | 2.96214 | 2.962144878 (\|x\| ≤ 11) |
| 3 | (0 1) | 1 | 44 | (the ladder, section 2) | 1.61803 | 1.618063782 (\|x\| ≤ 11); exact value (1+√5)/2 |

Full tables: [data/tables/](data/tables/) (`runs_<k>_<m>_<π>.txt`, terms from n = 0). The ratio at the end can sit slightly above the true growth rate; no lower bounds on growth rates are proved here (apart from the ladder), so the last ratio is only an estimate. It is not a lower estimate either: for ternary squares and for the (0 1) twist with m = 3 the last ratio (2.88052, 2.88211) is slightly above the proved upper bound (2.880518624, 2.882106888). That is consistent, because ratios of consecutive terms need not approach the growth rate from below.

## Verification

| What | Method 1 | Method 2 (independent) | Agreement |
|---|---|---|---|
| Reversed twists (41 settings, incl. m = 1) | Minimal automaton counts | `code/dfs.c`: plain backtracking, letter-by-letter comparison of every new suffix; and `code/verify.py`: Python brute force over all kⁿ words, all factors | dfs: n ≤ 30, 17, 13, 10, 9 for k = 2, 3, 4, 5, 6; brute force: n ≤ 14, 9, 7, 6, 5. All agree ([data/verify_output.txt](data/verify_output.txt)) |
| Letterwise twists (13 settings) | `code/runs.c` | `code/dfs.c` and Python brute force | dfs: antisquares to n = 36 and 34, ternary +1 m = 1 to n = 50, ladder to n = 36, other ternary to n = 20; brute force: binary n ≤ 14, ternary n ≤ 9. All agree ([data/verify_output.txt](data/verify_output.txt), [data/verify_long_output.txt](data/verify_long_output.txt)) |
| Ladder | `runs.c` | Direct enumeration of self-avoiding walks (`code/ladder.py`) to n = 30; Zeilberger's closed form for the 43 terms with 2 ≤ n ≤ 44 | Agree |
| Earlier scouting tables | | `../../permutation-counts/oeis-scouting-2026-12/words/words.c` | The 25 settings in common agree on the whole scouting range (`code/compare_scouting.py`) |

So: the generating functions and recurrences of section 1, the involution statement and the ladder identity are **proved** (the nesting lemma, the involution statement and the ladder identity are also machine-checked in Lean 4, AI-written, see [lean/](../../lean/README.md); the automaton proofs are not) (section 1 by computer, the others by the arguments given); the growth upper bounds in section 3 are **proved** by an exact inequality; the terms in section 3 beyond the method-2 ranges rest on one program and are **checked**, not proved.

## OEIS comparison (snapshot 2026-12-13)

Snapshot: [oeis/oeisdata](https://github.com/oeis/oeisdata), shallow clone of 2026-12-13 (`time.txt` 2026-12-13T03:00:23-05:00), 402,718 entries, matched with the scouting matcher (8-term windows; identity, partial sums, differences, binomial, inverse binomial, Euler, inverse Euler, halving), applied to the full table, the table with its leading kⁿ terms removed, and the table divided by k and by the number of letter permutations commuting with π (`code/match.py`, results in [data/match_results.json](data/match_results.json)).

- Found: k = 2 reversal m = 2 (A245989 from n = 3 on; now explained by the proved recurrence and three initial terms), and the ladder (A038577, explained in section 2). Also the known m = 1 trivial cases.
- Spurious hits only (they match the leading 2ⁿ block or fewer than 12 terms): k = 2 reversal m = 4 and m = 5 (A343844, A123464, A232089), antisquares m = 4 (A343844 on 8 terms).
- Not found: every other setting with m ≥ 2, i.e. all reversed twists for k = 3, 4, 5, 6 and binary m = 3, 4, 5; antisquares m = 3, 4; all ternary letterwise twists with m ≥ 2; ternary +1 mod 3 with m = 1.

"Not found in the OEIS" means only that, as of 2026-12-13, the matcher found no entry. It does not mean these counts are new: they may be in papers, theses or tables outside the OEIS.

## Rerunning

```
./run_all.sh            # needs gcc with OpenMP, Python 3 with numpy, scipy, sympy
```

`run_all.sh` rebuilds the regular results (seconds), the 13 letterwise tables (about 50 minutes on 4 cores; lower the n in `code/jobs_final.txt` for a quick run), both verifications (about 10 minutes), the growth bounds (about 7 minutes with 3 in parallel; the largest automata have about 2.3 million states) and the ladder check. The OEIS match needs the snapshot: build it as in [../oeis-scouting-2026-12](../../permutation-counts/oeis-scouting-2026-12/#rerunning), then `cd data && python3 ../code/match.py <oeis-local dir>`.

## Limitations

- The automaton proofs trust the code that builds the automaton (Aho–Corasick, minimisation); that code is cross-checked by two independent counters on the ranges above, not formally verified.
- For letterwise twists, nothing is proved about exact growth rates or regularity, except the ladder.
- The OEIS check has the matcher's blind spots (subsequences, tables read by antidiagonals, agreements shorter than 8 terms).
- Larger alphabets for letterwise twists, and m ≥ 5 for k ≥ 3, were not computed.
