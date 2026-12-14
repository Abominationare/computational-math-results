# Pairs (x, y) with xᵃ = yᵇ in S_n, A_n, B_n, D_n and Z_r ≀ S_n

> **AI-generated and AI-verified.** Code, numbers, proofs and write-up were produced by an AI system (Claude, by Anthropic) and checked by separately written AI code and by GAP. No human has reviewed them.

## At a glance

### Statement

Counts N_H(a, b) = #{(x, y) ∈ H² : xᵃ = yᵇ} for H = S_n, A_n, B_n, D_n, Z₃ ≀ S_n, Z₄ ≀ S_n and 2 ≤ a ≤ b ≤ 10 (540 sequences to n = 100), with three proved statements: a product formula over cycle types (Result 1), N(2,2)/|H| = number of real classes (Result 2), and when the normalized B_n and D_n counts agree (Result 3).

### Status

| Kind | What | |
|---|---|---|
| Proved | Results 1, 2 and 3 (odd-exponent theorem, small-n zeros, x² = y²), integrality of N/\|H\| | Audited 2026-12-14: passed |
| Lean-checked | Step 1 of Result 3, and N_D/\|D_n\| = N_B/\|B_n\| for a odd and n odd (all of Result 3 when a and b are both odd) | See [lean/](../../lean/README.md); statement review 2026-12-14 passed |
| Checked | Four methods agree on 2,640 values; two exact methods on 8,745 values; B_n ≠ D_n for both exponents even, n ≤ 200 (not proved except x² = y²) | |
| One method only | The remaining terms to n = 100 (from the proved formula, exact arithmetic) | |

Audit (2026-12-14, passed): a separate AI session re-derived the product formula, Result 2 with the A002513, A029863 and A234254 links, and all three parts of Result 3, and found no gap. Its own re-implementation of the formula matches all 27,270 normalized values (n ≤ 100), its own brute force matches 2,070 values, and its own computation of Δ(n) to n = 200 reproduces every Result 3 claim. Its two minor notes (citation version of arXiv:2312.08904, and the reason for integrality) are fixed in this README. Details: [audit report](../../audits/2026-12-14-adversarial/README.md). The audit is AI work and has not been reviewed by a person.

### Depends on

- Own lemmas (power map, merging) and the theorem of Result 1: audited 2026-12-14.
- Frobenius–Schur indicators and Brauer's permutation lemma (Result 2): standard textbook results (for example Isaacs, *Character Theory of Finite Groups*), not rechecked.
- Adams operations are virtual characters (integrality of N/|H|): standard, not rechecked.
- Result 3, Step 1 and the odd-n case: Lean-checked ([lean/CmrLean/SignedPerm.lean](../../lean/CmrLean/SignedPerm.lean)).
- GAP character tables (method 4): GAP 4 from the Ubuntu package `gap-core`.
- OEIS matching: the OEIS snapshot of 2026-12-13 and the matcher in [../oeis-scouting-2026-12/matcher](../oeis-scouting-2026-12/).

### How to rerun

```sh
cd permutation-counts/power-equation-family
./run_all.sh        # gcc, Python 3, GAP; about 3 minutes on 4 cores
```

### Prior published values (checked 2026-12-13)

| Value | Source |
|---|---|
| S_n pair counts with a, b ≤ 4 | OEIS A239836–A239841, A255515, A255516, A232207, A232219 |
| x² = y² counts that are real-class counts | OEIS A000041, A053529, A000712, A234254, A002513, A029863 |
| Root enumerators of B_n, D_n are characters; no pair counts | Adin–Hegedüs–Roichman, arXiv:2312.08904 v2 (2024-10-30) |
| No pair-count tables for A_n, D_n, Z_r ≀ S_n found | arXiv:1907.00548; arXiv:2611.38356 v2 (2026-12-10); OEIS snapshot 2026-12-13 |

---

Computed 2026-12-13. This extends the S_n and B_n part of the [OEIS scouting run](../oeis-scouting-2026-12/) (exponents up to 8, n ≤ 30 and n ≤ 18) and the [A232219 folder](../a232219-x4-y4/).

## What is counted

For a finite group H and integers a, b ≥ 1,

  N_H(a, b) = #{(x, y) ∈ H × H : xᵃ = yᵇ} = Σ_{g ∈ H} r_a(g) r_b(g),  r_a(g) = #{x ∈ H : xᵃ = g}.

The groups, all as families in n:

| Name | Group | Order |
|---|---|---|
| S | symmetric group S_n | n! |
| A | alternating group A_n | n!/2 (n ≥ 2) |
| B | hyperoctahedral group B_n = Z₂ ≀ S_n (signed permutations) | 2ⁿ n! |
| D | Weyl group D_n (signed permutations with an even number of sign changes) | 2ⁿ⁻¹ n! (n ≥ 1) |
| G3 | Z₃ ≀ S_n = G(3,1,n) | 3ⁿ n! |
| G4 | Z₄ ≀ S_n = G(4,1,n) | 4ⁿ n! |

Each (group, a, b) with 2 ≤ a ≤ b ≤ 10 gives two sequences: N_H(a, b) (the "raw" count) and N_H(a, b)/|H| (the "normalized" count). The normalized count is always an integer, because N_H(a,b)/|H| = Σ_χ ν_a(χ) · conj(ν_b(χ)) over the irreducible characters, where ν_a(χ) = (1/|H|) Σ_x χ(xᵃ) = ⟨ψᵃχ, 1_H⟩. The function ψᵃχ: x ↦ χ(xᵃ) (the Adams operation) is a virtual character, that is a ℤ-combination of irreducible characters, so its inner product with the trivial character is an integer. Hence every ν_a(χ) is an integer and so is the sum.

So there are 6 × 45 × 2 = 540 sequences. Of these, 112 (S and B with a, b ≤ 8) were already in the scouting run; formula.py reproduces all 112 exactly.

## Result 1: a product formula for every group in the family (proved)

Write G = Z_r ≀ S_n. Its elements act on {1..n} × Z_r; a conjugacy class is a multiset of coloured cycles (L, e) with L ≥ 1 and e ∈ Z_r (e is the sum of the colours along the cycle), and its centralizer has order ∏ (rL)^c c!, the product over cycle types (L, e) occurring c times.

**Lemma (power map).** If x has a coloured cycle (L, e), then in xᵃ that cycle becomes g = gcd(L, a) cycles of type (L/g, e·a/g mod r).
*Proof.* As for permutations, an L-cycle raised to the a-th power splits into g cycles of length L/g. Going once around a new cycle takes (L/g)·a steps of x, which is a/g full turns of the old cycle, so its colour is e·a/g. ∎

**Lemma (merging).** Fix d cycles of type (m, s) on given points. The number of single cycles x of type (dm, e) on those points with xᵃ equal to the given d cycles is (d − 1)! (rm)^{d−1} if gcd(dm, a) = d and e·(a/d) ≡ s (mod r), and 0 otherwise.
*Proof.* By the power-map lemma every cycle of type (dm, e) with gcd(dm,a) = d and e·a/d ≡ s has an a-th power of type d × (m, s), and conjugation permutes these fibres transitively, so each fibre has the same size, namely the ratio of the class sizes in G(r,1,dm): (r^{dm-1}(dm−1)!) / (r^{dm}(dm)!/(d!(rm)^d)) = (d−1)!(rm)^{d−1}. ∎

**Theorem.** Let R^{(a)}_{m,s}(c) be the number of a-th roots, on the same points, of c disjoint cycles of type (m, s). Then R^{(a)}_{m,s}(c) is given by the recurrence over the block containing the last cycle,

  R(0) = 1,  R(k) = Σ_d C(k−1, d−1) · w_d · R(k − d),  w_d = (d−1)!(rm)^{d−1} · #{e ∈ Z_r : e·a/d ≡ s}, summed over d with d | a and gcd(dm, a) = d,

and

  N_G(a, b)/|G| = [tⁿ] ∏_{m ≥ 1} ∏_{s ∈ Z_r} Σ_{c ≥ 0} R^{(a)}_{m,s}(c) R^{(b)}_{m,s}(c) t^{mc} / ((rm)^c c!).

*Proof.* The roots of g split cycle type by cycle type of g: a cycle of a root x produces cycles of one type only (power-map lemma), so a root is the same thing as a choice, for each type (m,s), of a set partition of the c cycles of that type into blocks, each block merged into one cycle (merging lemma). That gives the recurrence and r_a(g) = ∏_{(m,s)} R^{(a)}_{m,s}(c_{m,s}(g)). Summing r_a(g) r_b(g) over g class by class, with |class| = |G| / ∏ (rm)^c c!, gives the product. ∎

For r = 1 this is the formula used in the scouting run and (for a = b = 4) the formula (s44) of Ben Geloun–Ramgoolam; root-counting generating functions on S_n are classical (see Glebsky–Licón–Rivera below and the references there). Nothing here is a new method; the point is that it covers all six groups at once and makes long tables cheap.

**Subgroups (A_n, D_n, and in general G(r,p,n), with or without the even-permutation condition).** H = {x ∈ G : colour sum ≡ 0 mod p, and the underlying permutation is even if required} is a union of G-classes, normal in G. A root of g lies in H according to the sign and colour sum of its cycles, which are additive over the merged blocks (a cycle (dm, e) has sign (−1)^{dm−1} and colour e). So formula.py runs the same recurrence with weights in the group ring of Z₂ × Z_p, and the same product in the group ring of (Z₂ × Z_p)² for the pair (x, y), and reads off the coefficient of the identity element; multiplied by |G| this is Σ_g r^H_a(g) r^H_b(g) = N_H(a, b). The proof is the same, since the sign and colour sum of a root are the sums over its merged blocks.

Running time: under a second per sequence for n ≤ 100 in plain Python with exact rationals; [tables.py](tables.py) writes all 540 sequences to n = 100 in 35 s.

## Result 2: x² = y² counts real conjugacy classes (proved), and the OEIS matches it explains

For every finite group H, N_H(2,2)/|H| is the number of real conjugacy classes of H (classes with g ~ g⁻¹).
*Proof.* ν₂(χ) is the Frobenius–Schur indicator, which is ±1 for real-valued χ and 0 otherwise, so Σ_χ |ν₂(χ)|² is the number of real-valued irreducible characters, and that equals the number of real classes (Brauer's permutation lemma). ∎

The real classes of Z_r ≀ S_n are the multisets of coloured cycles invariant under (L, e) ↦ (L, −e). That gives a product generating function, and this explains five of the OEIS hits below:

| Group | N(2,2)/\|H\| | OEIS entry (snapshot 2026-12-13) | Why |
|---|---|---|---|
| S_n | p(n) | [A000041](https://oeis.org/A000041) | all classes real |
| B_n | bipartitions | [A000712](https://oeis.org/A000712) | all classes real (already noted in the scouting run) |
| D_n | classes of D_n | [A234254](https://oeis.org/A234254) "Number of conjugacy classes in Weyl group of type D_n" | all classes real |
| Z₃ ≀ S_n | 1, 3, 4, 9, 12, 23, … | [A002513](https://oeis.org/A002513) "cubic partitions", ∏ 1/((1−x^{2k})²(1−x^{2k−1})) | real classes: (L,0) free, (L,1) and (L,2) paired, so ∏ 1/((1−x^k)(1−x^{2k})), which is the same product |
| Z₄ ≀ S_n | 2, 6, 12, 27, 50, … | [A029863](https://oeis.org/A029863) "∏ 1/(1−x^k)^{c(k)}, c = 2,3,2,3,…" | (L,0), (L,2) free, (L,1) and (L,3) paired: ∏ 1/((1−x^k)²(1−x^{2k})), which is that product |

Neither A002513 nor A029863 mentions wreath products or real classes; the identities above are short consequences of standard facts, so they are explanations, not discoveries.

**A_n.** The same count for A_n is 1, 1, 1, 2, 5, 7, 7, 10, 16, 24, 29, 37, 51, 72, 92, … (n = 1, 2, …), the number of real conjugacy classes (equivalently of real-valued irreducible characters) of A_n. It was **not found in the OEIS snapshot**, nor under the matcher's transforms, nor was the number of non-real classes (A000702 minus it, 0, 0, 2, 2, 0, 0, 2, 4, 2, 0, 2, 6, …). [real_classes.py](real_classes.py) checks it independently from the classical rule (an even cycle type with distinct odd parts splits into two A_n-classes, which are real iff (n − #parts)/2 is even) for n ≤ 60.

## Result 3: when the B_n and D_n counts agree (proved)

Notation: B = B_n, D = D_n = ker δ, where δ(x) ∈ {±1} is the product of all the signs of x (that is, (−1)^(number of negative cycles)). Write v₂ for the exponent of 2, and n ≥ 1.

**Theorem.** Let a be odd and b ≥ 1 arbitrary, and let k = v₂(b) = v₂(ab). Then

  N_D(a,b,n)/|D_n| − N_B(a,b,n)/|B_n| = Δ(n) := (1/|B_n|) Σ_{(x,y) ∈ B_n², xᵃ = yᵇ} δ(y),

and Δ(n) = 0 unless 2^{k+1} divides n. Since N(a,b) = N(b,a), the same holds when b is odd.

*Proof.* Write r_a(g) = #{x ∈ B : xᵃ = g} and R_b(g) = Σ_{y ∈ B, yᵇ = g} δ(y), so that #{y ∈ D : yᵇ = g} = (r_b(g) + R_b(g))/2.

Step 1, reduction to Δ. Because a is odd, δ(x) = δ(x)ᵃ = δ(xᵃ). So x ∈ D exactly when g = xᵃ ∈ D, and

  N_D = Σ_{g ∈ D} r_a(g)(r_b(g) + R_b(g))/2.

- If b is odd, the same argument gives R_b(g) = δ(g) r_b(g). Then 2N_D/|B| − N_B/|B| = (1/|B|)(Σ_{g∈D} 2r_a r_b − Σ_{g∈B} r_a r_b) = (1/|B|) Σ_g δ(g) r_a(g) r_b(g) = (1/|B|) Σ_g r_a(g) R_b(g).
- If b is even, then δ(yᵇ) = 1, so r_b and R_b vanish off D. Then 2N_D/|B| − N_B/|B| = (1/|B|)(Σ_{g∈D} r_a(r_b + R_b) − Σ_{g∈D} r_a r_b) = (1/|B|) Σ_g r_a(g) R_b(g).

Since |D_n| = |B_n|/2 for n ≥ 1, in both cases the difference is (1/|B|) Σ_g r_a(g) R_b(g), which is Δ(n).

Step 2, a product for Δ. Δ(n) is the same class sum as in the theorem of Result 1, with R_b in place of r_b, so it is enough to compute R_b on a class. A root y of g is built from blocks: d cycles of g of type (m, s) are merged into one cycle (dm, e) of y. The merge needs gcd(dm, b) = d and e·(b/d) ≡ s (mod 2), and each allowed e gives (d−1)!(2m)^{d−1} ways. The factor δ(y) multiplies (−1)^e over the cycles of y.
- If b/d is even, then s must be 0 and e is free, so the two choices contribute (+1) + (−1) = 0. Such blocks drop out.
- If b/d is odd, then e = s, and the block contributes (−1)^s.

So R_b(g) = ∏_{(m,s)} P_{m,s}(c_{m,s}), where P_{m,s}(c) is the sum over set partitions of the c cycles of type (m,s) into blocks of sizes d with d | b, v₂(d) = k and gcd(dm,b) = d, each block weighted (d−1)!(2m)^{d−1}(−1)^s. Every block size is 2^k times an odd number, so P_{m,s}(c) = 0 unless 2^k | c, and then the number of blocks has the parity of c/2^k. Hence

  P_{m,1}(c) = (−1)^{c/2^k} P_{m,0}(c).

For a odd the a-th root counts do not depend on s: every merge has e = s and the same weight. Write A_m(c) for this common value.

Step 3, parity. As in Result 1,

  Δ(n) = [tⁿ] ∏_m F_m(t^{m2^k}) · F_m(−t^{m2^k}),  F_m(w) = Σ_j A_m(2^k j) P_{m,0}(2^k j) w^j / ((2m)^{2^k j} (2^k j)!).

The two factors come from the types (m, +) and (m, −). Each product F_m(w)F_m(−w) is an even function of w, so it is a power series in t^{m·2^{k+1}}. Hence [tⁿ] = 0 unless 2^{k+1} | n. ∎

**What the theorem does not give.** It is not an "if and only if". At some multiples of 2^{k+1}, Δ(n) is still 0. In the computed range (n ≤ 200, all 30 pairs) this happens only at small n:

| (a,b) | n with Δ(n) = 0 although 2^{v₂(ab)+1} \| n |
|---|---|
| (3,3), (3,9), (9,9) | 2 |
| (3,5), (5,5), (5,9) | 2, 4 |
| (3,7), (5,7), (7,7), (7,9) | 2, 4, 6 |
| (2,5), (2,7), (5,6), (5,10), (6,7), (7,10) | 4 |

Every other multiple of 2^{v₂(ab)+1} up to 200 has Δ(n) ≠ 0. The next paragraph explains these exceptions.

**The small extra zeros (proved 2026-12-13).** Let p(x) be the least prime factor of x. Suppose a is odd. Then Δ(n) = 0 whenever n < p(a), and also whenever b is odd and n < p(b).

*Proof.* Use the product from Step 3. Suppose n < p(a). Every divisor d > 1 of a is at least p(a) > n, so for 0 < c ≤ n/m the a-th roots of c cycles of length m admit only blocks of size 1. Hence A_m(c) is 1 if gcd(m, a) = 1, and 0 otherwise.

- If A_m(c) = 0, then F_m = 1 up to degree n.
- If A_m(c) = 1, then F_m is, up to degree n, the exponential generating function of the weighted set partitions counted by P_{m,0}. Writing w = y^{2^k}, that is exp(Σ_d y^d / (2md)), where d runs over the allowed block sizes. Every such d is 2^k times an odd number, so the exponent is an odd polynomial in w.

In both cases F_m(w)·F_m(−w) ≡ 1 up to degree n, so [tⁿ] of the product is 0 for n ≥ 1. If b is also odd, the expression (1/|B|) Σ_g δ(g) r_a(g) r_b(g) from Step 1 is symmetric in a and b, so the same argument applies with the roles of a and b swapped. ∎

For n ≤ 200, this rule predicts exactly the extra zeros listed in the table above, with none missing and none extra ([bd_extra.py](bd_extra.py), output in [check/bd_extra.txt](check/bd_extra.txt)). That the zeros stop there for every n > 200 is checked only up to n = 200, not proved.

**Both exponents even.** Here the difference Δ(n) = N_D/|D_n| − N_B/|B_n| is nonzero for every n from 1 to 200 and every one of the 15 even pairs (checked). Its sign is not constant: it is negative except for (a, b) = (10, 10) at n = 20, where it is positive. So no argument based on the sign alone can work in general, and no proof is given for general even a, b. One case is proved:

- *(a, b) = (2, 2): Δ(n) < 0 for every n ≥ 1.* By Result 2, N(2,2)/|H| is the number of real classes. In Weyl groups every class is real, so Δ(n) = #classes(D_n) − #classes(B_n). The classes of B_n are the bipartitions (λ, μ) of n, where μ holds the negative cycles. A class lies in D_n when ℓ(μ) is even, and it splits into two D_n-classes exactly when μ = ∅ and all parts of λ are even. So #classes(B_n) − #classes(D_n) = #{(λ, μ) : ℓ(μ) odd} − #{λ ⊢ n with all parts even}. The second set maps injectively into the first by λ ↦ (λ without its last part, (last part)). The first set also contains ((n − 1), (1)) when n is even, and (∅, (n)) when n is odd, and neither of these is in the image. So the difference is at least 1. ∎

**Check.** [bd_difference.py](bd_difference.py) computes Δ(n) from the product in Step 3. That code was written separately from formula.py. Results ([check/bd_difference.txt](check/bd_difference.txt)):
- Δ(n) equals the D_n minus B_n difference in the tables for all 30 pairs and 1 ≤ n ≤ 100. Those table values agree with brute force and GAP for n ≤ 8, and with the class sums for n ≤ 22.
- Δ(n) = 0 whenever 2^{v₂(ab)+1} ∤ n, for n ≤ 200.

**Lean (2026-12-14).** Part of this theorem is machine-checked in Lean 4 + Mathlib: Step 1, and the case n odd (all b), which is the whole theorem when a and b are both odd. The Lean proof of the odd-n case uses the central sign swap instead of the product. The case b even, n even is not formalised. Details: [lean/README.md](../../lean/README.md).

**Literature (2026-12-13).** Adin–Hegedüs–Roichman ([arXiv:2312.08904](https://arxiv.org/abs/2312.08904), v2 2024-10-30, latest; cited as v3 before 2026-12-14) is still the only paper found on root enumeration in types B and D. A recheck of arXiv for roots or power maps in hyperoctahedral, signed-permutation and type-D groups turned up nothing newer. The theorem above is an elementary consequence of the standard root-counting product and was not found stated anywhere. That only means it was not found, and it is not claimed to be new.

## Matches with the OEIS

Snapshot: [oeis/oeisdata](https://github.com/oeis/oeisdata), shallow clone of 2026-12-13 (402,718 entries), with the matcher from the scouting run (8 consecutive terms, at least 6 distinct values, up to 4 leading terms dropped, seven transforms). Terms from n = 1 to 30 were matched.

| | Raw, not found | Raw, in OEIS | Normalized, not found | Normalized, in OEIS |
|---|---|---|---|---|
| S | 41 | 4 | 40 | 5 |
| A | 45 | 0 | 45 | 0 |
| B | 45 | 0 | 44 | 1 |
| D | 45 | 0 | 44 | 1 |
| G3 | 45 | 0 | 44 | 1 |
| G4 | 45 | 0 | 44 | 1 |

All 13 hits: the five x² = y² cases in the table above, A053529 (n!·p(n), the raw S_n x² = y² count), and the S_n cases already in the scouting run (A239837, A239838, A239839, A255515, A255516, A232207, A232219). No hit was to an entry outside these explanations. 527 sequences were not found in the snapshot; they are listed in [data/not_found.tsv](data/not_found.tsv), and all match details are in [data/match_results.json](data/match_results.json). "Not found" means not found in that snapshot by that matcher, as of 2026-12-13; it does not mean the sequence is new.

**B_n versus D_n (proved 2026-12-13; see [Result 3](#result-3-when-the-b_n-and-d_n-counts-agree-proved)).** For every pair with a or b odd, the normalized B_n and D_n counts agree unless n is a multiple of 2^{v₂(ab)+1}. For example, for x³ = y⁸ they differ exactly at n = 16, 32, 48, …. When a and b are both even, they differ for every n with 1 ≤ n ≤ 200 (checked; proved only for x² = y²).

## Verification

Four separately written methods. [compare.py](compare.py) checks them against each other:

```
formula vs brute force: 2640 values, n <= S 10, A 10, B 8, D 8, G3 6, G4 6; mismatches: 0
formula vs GAP characters: 2640 values, n <= S 10, A 10, B 8, D 8, G3 6, G4 6; mismatches: 0
formula vs class sums: 8745 values, n <= S 45, A 45, B 22, D 22, G3 14, G4 11; mismatches: 0
orders |H| = N(1,1): ok for n = 2..45
```

(all 1 ≤ a ≤ b ≤ 10 in each range).

| Method | File | Idea |
|---|---|---|
| 1. Product formula | [formula.py](formula.py) | The theorem above, exact rationals; every term checked to be an integer |
| 2. Class sums | [classes.py](classes.py) | Enumerate the classes of Z_r ≀ S_n, class sizes, power map on classes; N_H = Σ_C A_a(C) A_b(C)/\|C\| with A_a(C) = Σ \|D\| over classes D ⊆ H with Dᵃ = C. No root counting |
| 3. Brute force | [brute.c](brute.c) | Every element of H as (permutation, colours), powers by repeated composition, tally of xᵃ for each a, then Σ_g cnt_a(g) cnt_b(g). No cycle types |
| 4. GAP characters | [gapcheck.g](gapcheck.g) | H built as a permutation group on rn points, GAP's CharacterTable, PowerMap and Irr; N_H = \|H\| Σ_χ ν_a(χ) conj(ν_b(χ)). Uses GAP 4 (Ubuntu package gap-core) |

Also: formula.py reproduces all 112 S_n and B_n sequences of the scouting run (written separately, a, b ≤ 8), and real_classes.py confirms N(2,2)/|H| = number of real classes from cycle types (A n ≤ 60, S n ≤ 40, B n ≤ 22, G3 n ≤ 14, G4 n ≤ 11).

## What is proved and what is only checked

- **Proved** (short proofs above, standard material): the product formula for Z_r ≀ S_n and its group-ring version for A_n, D_n and G(r,p,n); integrality of N/|H|; N(2,2)/|H| = number of real classes; the five explanations of OEIS hits in the table of Result 2.
- **Checked by four methods:** all 2640 values in the brute-force range above. **By two exact methods** (formula and class sums): n ≤ 45 for S and A, ≤ 22 for B and D, ≤ 14 for G3, ≤ 11 for G4.
- **One method only:** the remaining terms up to n = 100 in data/, from formula.py. The formula is proved and the arithmetic is exact, but these values rest on one implementation.
- **Proved:** for a or b odd, the normalized B_n and D_n counts agree unless 2^{v₂(ab)+1} divides n (Result 3).
- **Proved:** the small extra zeros, that is Δ(n) = 0 when n < p(a) for an odd exponent a, and that Δ(n) < 0 for x² = y² and every n ≥ 1.
- **Checked, not proved:** that B_n and D_n differ for every n ≤ 200 when a and b are both even (except for x² = y², where it is proved), and that the vanishing rule above accounts for all zeros of Δ(n) with n ≤ 200.
- **Machine-checked in Lean 4 (2026-12-14, AI-written, see [lean/](../../lean/README.md)):** Step 1 of the Result 3 proof, and N_D/\|D_n\| = N_B/\|B_n\| for a odd and n odd. That covers Result 3 completely when a and b are both odd, and its odd-n part when b is even. The rest of Result 3 (b even, n even), Results 1 and 2, and the other proofs here are not formally certified.

## Files

- `data/<group>_normalized.txt`: N/|H| for n = 0..100, one line `a b: terms` per pair 2 ≤ a ≤ b ≤ 10. `data/<group>_raw.txt`: N for n = 0..30.
- `data/all_sequences.json`, `data/match_results.json`, `data/not_found.tsv`: matcher input and output.
- `check/brute.txt`, `check/gap.txt`: outputs of methods 3 and 4.

## Rerunning

```
./run_all.sh        # gcc, Python 3, GAP; about 3 minutes on 4 cores
# OEIS matching (needs the snapshot and index built as in ../oeis-scouting-2026-12):
OEIS_DIR=oeis-local python3 ../oeis-scouting-2026-12/matcher/match_all.py data/all_sequences.json data/match_results.json
```

## Prior work checked (2026-12-13)

- Adin, Hegedüs, Roichman, *Higher Lie characters and root enumeration in classical Weyl groups*, [arXiv:2312.08904](https://arxiv.org/abs/2312.08904) (v2, 2024-10-30, the latest version; cited as v3 before 2026-12-14; to appear in J. Algebra): root enumerators of B_n and D_n are characters. No pair counts or tables.
- Glebsky, Licón, Rivera, *On the number of even roots of permutations*, [arXiv:1907.00548](https://arxiv.org/abs/1907.00548) (Australas. J. Combin. 86, 2023): generating functions for even and odd k-th roots in S_n (the A_n ingredient).
- Rivera, *On the parity of kth roots of permutations*, [arXiv:2611.38356](https://arxiv.org/abs/2611.38356) (v2, 2026-12-10): when even and odd roots are equinumerous; k-th powers in A_n. No pair counts.
- Panja, Singh, *A survey on power maps in groups*, [arXiv:2411.07017](https://arxiv.org/abs/2411.07017) (2024).
- OEIS: S_n cases with a, b ≤ 4 (A239836–A239841, A255515, A255516, A232207, A232219). Nothing for A_n, D_n or Z_r ≀ S_n pair counts was found by the matcher.
- A web search for the A_n real-class sequence found no table of it.

## Limitations

- The matcher misses entries that agree on fewer than 8 terms, scaled versions other than halving, sub-samplings, and table rows read by antidiagonals.
- Only Z₃ and Z₄ wreath products and the two subgroups A_n, D_n were tabulated; formula.py handles any G(r,p,n) with or without the even-permutation condition (arguments `a b nmax r p [even]`).
