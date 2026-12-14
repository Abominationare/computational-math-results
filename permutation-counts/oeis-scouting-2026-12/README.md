# Counting sequences checked against the OEIS (scouting, 2026-12-13)

> **AI-generated and AI-verified.** Everything here (code, numbers, matching, write-up) was produced by an AI system (Claude, by Anthropic) and checked by separately written AI code. No human has reviewed it.

## At a glance

### Statement

A scouting pass: 408 counting sequences in four families (xᵃ = yᵇ in S_n and in B_n, words avoiding x·σ(x), elementary cellular automata on C_n), each compared with an OEIS snapshot of 2026-12-13. This folder sits under permutation counts because two of its four families are, and the later [power-equation-family](../power-equation-family/) and [a232219-x4-y4](../a232219-x4-y4/) folders grew out of it; the words family was followed up in [words-and-codes/twisted-repeat-words](../../words-and-codes/twisted-repeat-words/).

### Status

| Kind | What |
|---|---|
| Checked | Each family by two separately written methods, on the ranges in the table under [Methods and verification](#methods-and-verification); terms beyond those ranges rest on one method |
| Proved | Nothing here (the A232219 identity is settled in [../a232219-x4-y4](../a232219-x4-y4/)) |
| Lean-checked | No |
| Audit | Not part of the 2026-12-14 proof audit (no proof here) |

### Depends on

- The OEIS data repository [oeis/oeisdata](https://github.com/oeis/oeisdata), shallow clone of 2026-12-13, and our own matcher (`matcher/`): "not found" is a statement about that snapshot and matcher only.
- Second methods: `perm/verify_all.py`, `signed/verify_all.py`, `words/verify_all.sh`, `eca/eca_check.py` (own code, written separately from the first methods).

### How to rerun

See [Rerunning](#rerunning) below (needs gcc, Python 3 with NumPy, and about 1 GB for the OEIS snapshot). Run the commands from `permutation-counts/oeis-scouting-2026-12/`.

### Prior published values (checked 2026-12-13)

| Value | Source |
|---|---|
| 9 of 56 S_n sequences, 1 of 56 B_n sequences, 9 of 32 word sequences, 67 of 264 ECA sequences found in the OEIS | OEIS snapshot 2026-12-13 |
| ECA cycle lists for n = 13..24 are public | Zhu–Richard, arXiv:2610.10967 (2026-10-09) |
| Pseudosquare-avoidance literature may hold word counts | arXiv:1904.09157, arXiv:1911.11704 |

---

## What this is

A first scouting pass for a sprint on integer sequences: compute counting sequences for four families of structures, then compare each one with a local copy of the OEIS and with each other. The aim is to find well-defined sequences that are not in the OEIS, and any case where two unrelated structures give the same numbers.

"Not found in the OEIS" below means: no OEIS entry contains the sequence as a run of at least 8 consecutive terms (with at least 6 distinct values), after dropping up to 4 leading terms, and the same holds after each of these transforms: partial sums, first differences, binomial, inverse binomial, Euler, inverse Euler, halving. It is a statement about the OEIS snapshot described below, as of 2026-12-13, and nothing more. It does not mean a sequence is new: it may be in a paper, a table or a repository that is not in the OEIS.

## OEIS snapshot

The OEIS site itself was not reachable from the cloud machine, so the data came from the OEIS's official data repository, [oeis/oeisdata](https://github.com/oeis/oeisdata), shallow clone of 2026-12-13 (its `time.txt` reads 2026-12-13T03:00:23-05:00): 402,718 entries. `matcher/build_stripped.py` turns it into `stripped.gz` and `names.gz` in the usual OEIS format (signed data from `%V/%W/%X` where present, else `%S/%T/%U`). The matcher indexes every window of 8 consecutive terms (15.1 million windows).

## The four families

| Family | Sequences computed | Not found in the OEIS | In the OEIS | Trivial (fewer than 6 distinct values) |
|---|---|---|---|---|
| Pairs (x, y) in the symmetric group S_n with xᵃ = yᵇ, 2 ≤ a ≤ b ≤ 8, raw count and count / n! | 56 | 47 | 9 | 0 |
| The same in the hyperoctahedral group B_n (signed permutations), raw count and count / (2ⁿ n!) | 56 | 55 | 1 | 0 |
| Words over 2 or 3 letters with no factor x·σ(x), \|x\| ≥ m, m = 1..4, σ = identity (squares), reversal, letter shift (+1 mod k), shifted reversal | 32 | 19 | 9 | 4 |
| Elementary cellular automata on the cycle C_n, n = 1..22, all 88 inequivalent rules: periodic configurations, number of cycles, Garden-of-Eden configurations | 264 | 179 | 67 (60 directly, 7 only after a transform) | 18 |

All 301 sequences not found are listed with their terms in [data/not_found.tsv](data/not_found.tsv); everything, with the OEIS hits, is in [data/match_results.json](data/match_results.json).

### Matches worth noting

1. **A232219 and x⁴ = y⁴ in S_n.** [A232219](https://oeis.org/A232219) ("Arises from color-symmetrized counting of tensor invariants", Geloun–Ramgoolam) lists 13 terms and carries the keyword "more". All 13 equal #{(x, y) ∈ S_n² : x⁴ = y⁴} / n! for n = 1..13. The entry does not mention this. The cube case is already noted in the OEIS ([A232207](https://oeis.org/A232207) × n! = [A239838](https://oeis.org/A239838)). Agreement on 13 terms is checked, not proved; if the identity holds, the formula here gives further terms (n = 14..19: 3796411, 15246106, 77046299, 340211329, 1779783923, 8146220990). *Update 2026-12-13:* the source paper (arXiv:1307.6490, App. B) defines the sequence as (1/n!) Σ δ(γ⁴σ⁴), so the identity holds by definition; see [../a232219-x4-y4](../a232219-x4-y4/).
2. **Words with no even palindrome of length ≥ 4.** Binary words with no factor x·reverse(x), \|x\| ≥ 2, are counted by 1, 2, 4, 8, 12, 18, 26, 38, 56, … This is not in the OEIS as such, but from n = 3 on it equals [A245989](https://oeis.org/A245989) (length-n ternary arrays with no pair in any three consecutive terms summing to 2), whose first terms differ (1, 3, 6, 8, …). Both satisfy a(n) = a(n−1) + a(n−3) (checked here for n = 6..40), so the agreement is most likely explained by that recurrence. The same counts arise with σ = shifted reversal, by the bijection that complements every second letter.
3. **Known identities found again by the matcher** (sanity checks): x² = y³ and x² = y⁴ in S_n match [A239837](https://oeis.org/A239837) and [A239839](https://oeis.org/A239839), which are stated as f² = gfg and f³ = gfg; substituting y = gf turns those into x³ = y² and x⁴ = y². x² = y² in B_n divided by 2ⁿ n! is [A000712](https://oeis.org/A000712) (bipartitions), as expected because every irreducible character of B_n is real. ECA rule 90 cycle counts match [A083843](https://oeis.org/A083843).

No match was found between sequences of different families.

## Methods and verification

Each family has a second, separately written computation. What is checked by both and what rests on one method:

| Family | Method 1 (terms reported) | Method 2 (independent) | Range where both agree |
|---|---|---|---|
| S_n, xᵃ = yᵇ | `perm/roots_gf.py`: sum over cycle types λ of \|C_λ\| r_a(λ) r_b(λ), where r_a counts a-th roots cycle-length by cycle-length (exact rationals), n ≤ 30 | `perm/roots_brute.py`, `perm/verify_all.py`: enumerate S_n, histogram of xᵃ | all 1 ≤ a ≤ b ≤ 8, n ≤ 9 |
| B_n, xᵃ = yᵇ | `signed/bn_classes.py`: signed cycle types, power map on classes, N = Σ_C A_a(C) A_b(C) / \|C\|, n ≤ 18 | `signed/verify_all.py`: enumerate B_n as permutations of ±1..±n | all 1 ≤ a ≤ b ≤ 8, n ≤ 6 |
| Words | `words/words.c`: depth-first backtracking, checks suffixes only | `words/words_brute.py`, `words/verify_all.sh`: all kⁿ words, all factors | all 32 settings, binary n ≤ 14, ternary n ≤ 9 |
| ECA | `eca/eca.c`: functional graph of the global map, cycle walk with colouring, n ≤ 22 | `eca/eca_check.py` (run inside `eca/`): NumPy, eventual image by repeated application, cycles by min-label propagation with pointer doubling, preimage marking for Garden of Eden | all 88 rules, n ≤ 18 |

So: terms inside the "both agree" ranges are checked by two methods. Terms beyond them rest on one method (for S_n and B_n a closed formula; for words and ECA an exhaustive count). None of it is formally certified.

## Rerunning

```
# OEIS snapshot and index (about 1 GB of git data)
git clone --depth 1 https://github.com/oeis/oeisdata
mkdir oeis-local && python3 matcher/build_stripped.py oeisdata oeis-local
python3 matcher/oeismatch.py build oeis-local/stripped.gz oeis-local
# sequences
gcc -O3 -o eca/eca eca/eca.c      # then: for r in $(cat eca/rules88.txt); do eca/eca $r 22; done > eca/all.txt
gcc -O3 -o words/words words/words.c
python3 matcher/collect.py        # writes data/all_sequences.json
OEIS_DIR=oeis-local python3 matcher/match_all.py data/all_sequences.json data/match_results.json
# second methods
python3 perm/verify_all.py 9; python3 signed/verify_all.py 6; words/verify_all.sh; (cd eca && python3 eca_check.py 18)
```

The cloud runs took a few minutes in total on 4 cores.

## Prior work checked (2026-12-13)

- **S_n and B_n.** Root enumerators ρ_k(g) = #{h : hᵏ = g} in B_n and D_n are studied by Adin, Hegedüs and Roichman, "Higher Lie characters and root enumeration in classical Weyl groups" ([arXiv:2312.08904](https://arxiv.org/abs/2312.08904)). Pair counts Σ_g ρ_a(g) ρ_b(g) follow from such formulas; no table of them was found. The OEIS has the S_n cases a, b ≤ 4 listed above (A239836–A239841, A255515, A255516, 2014–2015).
- **Words.** Avoidance of x·θ(x) for an antimorphism θ ("pseudosquares") is an active topic (e.g. Shallit and coauthors, [New results on pseudosquare avoidance](https://arxiv.org/abs/1904.09157); [Words avoiding reversed factors, revisited](https://arxiv.org/abs/1911.11704)). Counts may exist in those papers even where the OEIS has none.
- **ECA.** Zhu and Richard ([arXiv:2610.10967](https://arxiv.org/abs/2610.10967), 2026-10-09) give the full cycle lists of every rule on C_n for n = 13..24 in a linked GitHub repository, so the periodic-point and cycle counts here can probably be read off public data, though they are not in the OEIS. The OEIS is actively adding cyclic-universe ECA entries (e.g. A399055, rule 30 terminal loops up to rotation and reflection).

## Limitations

- "Not found in the OEIS" depends on the matcher. It does not catch an entry that is a sub-sampling, a scaled version (other than halving), a row of a table read by antidiagonals, or one that agrees only on fewer than 8 terms.
- The ECA counts treat rotated configurations as distinct. Several OEIS entries count up to rotation and reflection instead; those were not computed.
- The words family includes trivial bijections (σ = reversal and σ = shifted reversal give the same binary counts).
