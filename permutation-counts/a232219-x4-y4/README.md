# OEIS A232219 and pairs of permutations with x⁴ = y⁴

> **AI-generated and AI-verified.** Code, numbers and write-up were produced by an AI system (Claude, by Anthropic) and checked by separately written AI code. No human has reviewed them.

## At a glance

### Statement

[OEIS A232219](https://oeis.org/A232219)(n) = #{(x, y) ∈ S_n² : x⁴ = y⁴} / n! for all n. This is the definition of the sequence in its source paper (arXiv:1307.6490 v1, App. B), so it is a restatement, not a new identity. Terms are computed for n ≤ 200.

### Status

| Kind | What | |
|---|---|---|
| Proved | The identity, by a one-line bijection from the paper's definition | Audited 2026-12-14: passed |
| Checked | n ≤ 11 by three methods, n ≤ 32 by two exact methods | |
| One method only | 33 ≤ n ≤ 200, cycle-type formula (exact arithmetic) | |
| Lean-checked | No | |

Audit (2026-12-14, passed): a separate AI session read the definition in arXiv:1307.6490 v1 (§5.2 and Appendix B), checked the bijection, and recomputed all 200 terms of the b-file with its own code (brute force agrees for n ≤ 9). No issue found. Details: [audit report](../../audits/2026-12-14-adversarial/README.md). The audit is AI work and has not been reviewed by a person.

### Depends on

- Ben Geloun and Ramgoolam, arXiv:1307.6490 v1 (2013), §5.2 and Appendix B: the definition of the sequence and formula (s44). Literature; re-read in the 2026-12-14 audit.
- The cycle-type formula for counting 4th roots in S_n: standard, implemented in `gf.py`.

### How to rerun

```sh
cd permutation-counts/a232219-x4-y4
./run_all.sh        # Python 3 and gcc; about 8 minutes
```

### Prior published values (checked 2026-12-13)

| Value | Source |
|---|---|
| 13 terms (n = 1..13), no formula in the entry | OEIS A232219; arXiv:1307.6490 v1, App. B |

---

## Question

The [OEIS scouting run](../oeis-scouting-2026-12/) found that all 13 listed terms of [A232219](https://oeis.org/A232219) ("Arises from color-symmetrized counting of tensor invariants", keyword "more") equal

  a(n) = #{(x, y) ∈ S_n × S_n : x⁴ = y⁴} / n!.

The OEIS entry does not state this. This folder checks where A232219 comes from, whether the equality is known, and computes more terms.

## Answer: the equality holds by definition, and is in the source paper

A232219 points to Ben Geloun and Ramgoolam, *Counting tensor model observables and branched covers of the 2-sphere*, [arXiv:1307.6490](https://arxiv.org/abs/1307.6490) (v1, 2013-07-24, the only version on 2026-12-13; published in Ann. Inst. Henri Poincaré D, 2014), §5.2 and Appendix B. There the sequence is the term S⁽⁴⁾₍₄₎(n) of the rank-4 colour-symmetrized count Z₄;col(n), and Appendix B defines it as

  S⁽⁴⁾₍₄₎(n) = (1/n!) Σ_{σ, γ ∈ S_n} δ(γ⁴ σ⁴),

then prints exactly the 13 terms that make up the OEIS entry. (In §5.2 the same term is written (1/4n!) Σ δ(σ⁴γ⁴), the 1/4 being the weight of the 4-cycle class of S₄ in Z₄;col.)

**Proof of the equality.** δ(γ⁴σ⁴) = 1 exactly when σ⁴ = γ⁻⁴ = (γ⁻¹)⁴. The map (σ, γ) ↦ (x, y) = (σ, γ⁻¹) is a bijection of S_n × S_n, so the double sum is #{(x, y) : x⁴ = y⁴}. ∎

So the identity is **known**: it is the paper's own definition of the sequence. It is only missing from the OEIS entry's text. The match is not a link between two unrelated areas; the "tensor invariant" side is this permutation count. The paper's formula (s44) for computing it is the cycle-type formula used in [gf.py](gf.py). The same holds for the cube case: A232207 is S⁽³⁾₍₃₎(n) = (1/n!) Σ δ(γ³σ³) in the same appendix, and the OEIS already relates it to A239838.

Other places checked on 2026-12-13 for anything further on A232219: the OEIS entry (13 terms, b-file n = 1..13, A232212 is a dead duplicate), GitHub code search (only the jOEIS stub for the duplicate A232212), Zenodo (no hits).

## Three ways of computing a(n)

| Method | File | Range | Idea |
|---|---|---|---|
| Cycle-type formula | [gf.py](gf.py) | n ≤ 200, under a second | a(n) = Σ_{cycle types p} r(p)² / z_p, with r(p) the number of 4th roots of a permutation of type p, from a product over cycle lengths. Exact rational arithmetic; every coefficient is checked to be an integer |
| Characters | [chars.py](chars.py) | n ≤ 32, about 7 minutes | a(n) = Σ_λ ν₄(λ)², with ν₄(λ) = (1/n!) Σ_x χ^λ(x⁴) computed from the power map on cycle types and the Murnaghan–Nakayama rule. It uses no root counting. (Valid because r = Σ_λ ν₄(λ) χ^λ and the characters of S_n are real and orthonormal.) |
| Brute force | [brute.c](brute.c) | n ≤ 11, about 10 seconds | Computes x⁴ for all n! permutations x, tallies how often each permutation is hit, sums the squares and divides by n! (exactness checked) |

[compare.py](compare.py) checks them against each other and against the 13 printed terms ([paper_terms.txt](paper_terms.txt)):

```
cycle-type formula vs characters: n = 1..32, mismatches: none
cycle-type formula vs brute force: n = 1..11, mismatches: none
cycle-type formula vs paper/OEIS: n = 1..13, mismatches: none
```

The cycle-type formula also agrees with `perm/roots_gf.py` from the scouting folder (written separately) for n ≤ 30.

Rerun everything with `./run_all.sh` (Python 3 and gcc).

## Terms

n = 14..20: 3796411, 15246106, 77046299, 340211329, 1779783923, 8146220990, 44463738801. The full list for n = 1..200 is in [a232219_gf_1_200.txt](a232219_gf_1_200.txt), in OEIS b-file format (n, a(n)).

## What is certified and what is only checked

- **Proved:** A232219(n) = #{(x, y) ∈ S_n² : x⁴ = y⁴} / n! for all n, by the bijection above, taking the paper's definition of the sequence. This is a restatement of the source, not a new result.
- **Checked by three independent methods:** n ≤ 11.
- **Checked by two independent exact methods:** n ≤ 32.
- **One method only:** 33 ≤ n ≤ 200, from the cycle-type formula. The formula is standard (it is the paper's (s44)) and the arithmetic is exact, but these values rest on one implementation.

## Possible OEIS edit (not submitted)

The entry has keyword "more" and no formula. A suggested edit would add the formula a(n) = #{(x,y) ∈ S_n² : x⁴ = y⁴}/n! = Σ_λ ν₄(λ)², the b-file for n = 1..200, and a cross-reference to the x⁴ = y⁴ count. Nothing has been submitted.
