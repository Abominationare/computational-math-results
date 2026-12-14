# Adversarial audit of the proofs in this repository, 2026-12-14

> **AI-generated and AI-verified.** This audit was carried out by an AI system (Claude, by Anthropic) in a separate session that had not seen the reasoning behind the audited results. It read each claim, its definitions and its verifiers from the repository, re-derived the proofs, and wrote its own code for the checks below. No human has reviewed the audit. An audit that finds no error is not a proof that none exists.

Audited on 2026-12-14, against `main` at commit `9d3968a`. The audit changed nothing in the audited results. It only adds this folder and an "Audit" note in each audited README and in the catalogue.

## Outcome per claim

| Claim | Source | Kind of audit | Outcome |
|---|---|---|---|
| Dic₄ₘ (m odd ≥ 3) is DR-sequenceable, by an explicit construction and the paper's Lemma 3.5 and Corollary 3.6 | [group-sequencings/javaheri-dicyclic-dr](../../group-sequencings/javaheri-dicyclic-dr/) (PR 23) | Full | **Passed**, with two minor notes on the code comments and the rerun script |
| Product formula over cycle types for N_H(a,b) in Z_r ≀ S_n and its subgroups A_n, D_n, G(r,p,n) | [permutation-counts/power-equation-family](../../permutation-counts/power-equation-family/) (PR 18) | Full | **Passed**, with one note on how integrality is justified and one citation version |
| N(2,2)/\|H\| = number of real classes, and the links to A002513 (cubic partitions), A029863, A234254 | same (PR 18) | Full | **Passed** |
| B_n/D_n: for a odd, the ratios agree unless 2^{v₂(ab)+1} divides n | same, Result 3 (PR 19) | Full | **Passed** |
| B_n/D_n: Δ(n) = 0 when n is below the least prime factor of an odd exponent | same (PR 20) | Full | **Passed** |
| B_n/D_n: Δ(n) < 0 for x² = y² and every n ≥ 1 | same (PR 20) | Full | **Passed** |
| Reversed twists: nesting lemma, 41 rational generating functions, involution bijection | [words-and-codes/twisted-repeat-words](../../words-and-codes/twisted-repeat-words/) (PR 21) | Full | **Passed** |
| Ladder words = self-avoiding ladder walks (A038577) | same (PR 21) | Full | **Passed**; one wording issue in the closed form quoted from Zeilberger (wrong at n = 1) |
| Letterwise twists: growth-rate upper bounds by Collatz–Wielandt | same (PR 21) | Full | **Passed** |
| A232219(n) = #{(x, y) ∈ S_n² : x⁴ = y⁴}/n!, and the terms to n = 200 | [permutation-counts/a232219-x4-y4](../../permutation-counts/a232219-x4-y4/) (PR 17) | Full | **Passed** |
| Lean statements in [lean/](../../lean/) (PR 24) | | Light statement review | **Passed**: each Lean statement and its definitions say what the English claim says |

No proof gap, definition mismatch or verifier bug was found. The issues found are wording, comments and one citation version. They are listed under [Issues found](#issues-found) and are left for the owning work to fix.

## 1. Dic₄ₘ DR-sequenceability (PR 23)

**Statement and definitions.** The paper's source for arXiv:2511.19285 **v2** (still the latest on 2026-12-14) was downloaded and read. Def. 1.1(ii) (DR-sequenceable: a sequence in P₂(G∖{1}) whose cyclic quotients gᵢ₋₁⁻¹gᵢ are again in P₂(G∖{1})) matches the README's paraphrase. The theorem counter is shared and numbered within sections, so the README's numbers are right: Lemma 3.5 is the Doubling lemma, Corollary 3.6 the binary version, Proposition 3.9 the table for m ≤ 13, Question 3.10 the question, Proposition 5.1 the small-group check (which includes Dic₁₂, Dic₂₀, Dic₂₈, Dic₃₆).

**The paper's lemmas.** The proofs of Lemma 3.5 and Corollary 3.6 were re-checked line by line: φ(x) = x z^{χ(x)} is an automorphism because z is central of order 2 and χ(z) = 0; φ(b₁) = b_{N−1}b₁ and φ(b_{N−1}b₁) = b₁ when b_{N−1} = z and χ(b₁) = 1; the two join quotients are c₁ and φ(c₁). χ(a) = 0, χ(b) = 1 respects all three defining relations of Dic₄ₘ. No gap.

**The construction (Steps 1–4).** Each step was re-derived by hand:
- the multiplication and quotient table of D₂ₘ (from bab⁻¹ = a⁻¹);
- the terrace: the 2m terms are distinct (rotations 0, ±1, …, ±k; reflections 2·{−k, …, k} = Z_m), the four step types give exactly the quotients claimed, every reflection occurs once, and every pair ±x of non-zero rotations occurs twice (the odd numbers 1, 3, …, m − 2 lie in distinct classes because m is odd, and multiplication by −2 permutes the classes). The 2-sequencing definition also needs the identity once among the quotients; it is t₀;
- the lift: (aⁱb)⁻¹ = aⁱ⁺ᵐb, so the pairs {aⁱb, aⁱ⁺ᵐb} contain one even exponent each; the pairs {aⁱ, a⁻ⁱ} are indexed by class and parity; the counts m + 2k = 2m − 1 match;
- the symmetric sequencing: b_{n+j} = zβ_{n−1−j} uses that z is central; b₁ = b (the even representative of 0 is 0) and b_{4m−1} = zβ₀ = z.

The README's m = 3 example agrees with `construct.py 3`. The Remark on the general part of Question 3.10 (lifting a terrace of G/⟨z⟩) was also checked and is correct as stated; it is a remark, not a claim of the folder.

**Independent computation.** [dicyclic/check_dic_independent.py](dicyclic/check_dic_independent.py) builds the sequence again from the README text alone, in a faithful 2 × 2 monomial-matrix representation of Dic₄ₘ (a = diag(ω, ω⁻¹), b = [[0, −1], [1, 0]], ω = e^{πi/m}, exact exponent arithmetic). It checks the terrace, the lift, the sequencing (b₁ = b, b_{4m−1} = z) and the DR condition, and compares with the output of `construct.py`. Result: all odd m from 3 to 401 pass, and `construct.py` produces exactly the same sequence for all 200 of them ([logs/dic_independent.txt](logs/dic_independent.txt)).

**Verifiers.** With GAP 4.12.1 and SmallGrp 1.5.3, `export_dic.g` and `make_certs.py` rebuild the stored certificates for m ≤ 21 byte for byte. Both unchanged verifiers (`verify.g`, `verify_py.py`) accept those 10 and reject all 41 corrupted variants made by [dicyclic/make_corrupt.py](dicyclic/make_corrupt.py) (a duplicated entry, a shortened sequence with matching length field, the identity inserted, the label changed to DS, and the order-12 certificate attributed to SmallGroup(12, 2)). They accept the 10 cyclic rotations, which are valid DR-sequences ([logs/dicyclic_verifier_tests.txt](logs/dicyclic_verifier_tests.txt)). The identification of SmallGroup(4m, i) with Dic₄ₘ rests on `export_dic.g`, whose test (elements a, b with a²ᵐ = 1, b² = aᵐ, b⁻¹ab = a⁻¹ generating a group of order 4m) is sufficient.

## 2. Product formula, real classes and the OEIS links (PR 18)

**Proofs.** Re-derived: the power-map lemma (colour of a new cycle is e·a/g), the merging lemma (fibre size by transitivity of conjugation; the class-size ratio (d − 1)!(rm)^{d−1} was recomputed), the decomposition of a root into blocks of cycles of one type, the class sum, and the group-ring version for subgroups defined by sign and colour sum (both additive over merged blocks; H is normal in G, so r^H is constant on G-classes). The integrality of N/\|H\| is true; see the note under Issues. Result 2 (Frobenius–Schur indicators and Brauer's permutation lemma) and the real-class description of Z_r ≀ S_n (a coloured cycle (L, e) inverts to (L, −e)) were checked.

**OEIS links.** The entries were read from the oeisdata repository on 2026-12-14. A002513 is "cubic partitions", ∏ 1/((1 − x^{2k})²(1 − x^{2k−1})), and its entry also gives ∏ 1/((1 − xᵏ)(1 − x^{2k})), which is the real-class product for Z₃ ≀ S_n. A029863 (exponents 2, 3, 2, 3, …) equals ∏ 1/((1 − xᵏ)²(1 − x^{2k})). A234254 starts at n = 2 with 4, 5, 13, 18, …, matching the D_n row. Neither A002513 nor A029863 mentions wreath products or real classes (searched for "wreath", "conjugacy", "real").

**Independent computation.**
- [power-equation/formula_reimpl.py](power-equation/formula_reimpl.py) is a new implementation of the theorem, written from the README text: all 27,270 normalized values (6 groups, 45 pairs, n = 0..100) equal `data/*_normalized.txt` ([logs/power_formula_vs_data.txt](logs/power_formula_vs_data.txt)).
- [power-equation/brute.c](power-equation/brute.c) is a new brute force (all elements, powers by composition): 2,070 values agree, for S n ≤ 9, A n ≤ 10, B n ≤ 7, D n ≤ 8, Z₃ ≀ S_n and Z₄ ≀ S_n n ≤ 6 ([logs/power_brute_vs_data.txt](logs/power_brute_vs_data.txt)).
- `data/*_raw.txt` equals normalized × \|H\| for all 8,370 values ([logs/power_raw_vs_normalized.txt](logs/power_raw_vs_normalized.txt)).
- The A_n real-class sequence 1, 1, 1, 2, 5, 7, 7, 10, 16, 24, 29, 37, 51, 72, 92 is reproduced.

## 3. B_n/D_n rules (PRs 19–20)

**Proofs.** Step 1 (both b odd and b even), Step 2 (blocks with b/d even cancel in pairs; P_{m,1}(c) = (−1)^{c/2^k} P_{m,0}(c) because each block size is 2^k times an odd number), Step 3 (F(w)F(−w) is even in w), the small-extra-zeros rule (for n < p(a) only blocks of size 1 occur, and the remaining exponential is odd in w), and the x² = y² case (class counts of B_n and D_n; the injection λ ↦ (λ minus its last part, (last part)) and the element it misses) were each re-derived. No gap. The x² = y² argument also holds at n = 1 (B₁ has 2 classes, D₁ has 1).

**Independent computation.** [power-equation/bd_difference_200.py](power-equation/bd_difference_200.py) computes Δ(n) = N_D/\|D_n\| − N_B/\|B_n\| for all 45 pairs and n ≤ 200 with the audit's own formula code, not from the folder's Step 3 product. [Result](logs/bd_difference_n200.txt): Δ(n) = 0 whenever 2^{v₂(ab)+1} ∤ n (30 pairs with an odd exponent); the extra zeros are exactly the 16 rows of the README table and are exactly those predicted by the least-prime-factor rule; for the 15 even pairs Δ(n) ≠ 0 for every n ≤ 200, and it is positive only for (10, 10) at n = 20.

## 4. Twisted-repeat words (PR 21)

**Proofs.** The nesting lemma, the recurrence-check argument (b(j) = e·Aʲ·R(A)·1 satisfies the minimal polynomial of A, so M consecutive zeros force all zeros; this holds also when A is singular), the involution bijection (the two letters of a mirrored pair sit at positions of different parity, and π² = id), and the ladder bijection (closed sub-walks; shortest closed sub-walks are back-and-forth steps or rectangle boundaries, all of the form y·π(y), also after rotation) were re-derived. No gap.

**Independent computation.**
- [twisted-words/transfer_matrix_gf.py](twisted-words/transfer_matrix_gf.py) counts the words with a transfer matrix on the last 2m − 1 letters (no automaton minimisation, no Berlekamp–Massey) and compares with the power series of each stored generating function. All 41 settings agree, and the stored terms agree ([logs/twisted_transfer_matrix.txt](logs/twisted_transfer_matrix.txt)). For 39 settings the comparison is exact over the integers and long enough (n ≥ number of states + both degrees) that the same Cayley–Hamilton argument makes it a second proof of the generating function. For k = 5 and 6 with m = 3 (3,906 and 9,331 states) it was done modulo the prime 2147483629 only.
- The conjectured general-k denominators (m = 2 and 3) and numerators (m = 2) match the stored results for k = 2..6.
- [twisted-words/letterwise_dfs.py](twisted-words/letterwise_dfs.py), a new backtracking count, agrees with 8 of the letterwise tables to n = 13–30.
- Growth bounds: `upper.py` was read. Collatz–Wielandt (ρ(A) ≤ max (Av)ᵢ/vᵢ for any v > 0) is applied per strongly connected component in exact rationals, multi-edges are counted, removing redundant patterns does not change the language, and the bound is rounded up. Rerunning it reproduces the two small bounds (1.618063782 and 1.341225373). [twisted-words/upper_dfa_counts.py](twisted-words/upper_dfa_counts.py) checks that the automaton behind two of the large bounds accepts exactly the tabulated counts for n ≤ 23.

## 5. A232219 (PR 17)

The source of arXiv:1307.6490 (v1, the only version; Ann. Inst. Henri Poincaré D 1 (2014) 77–138) was read: Appendix B defines S⁽⁴⁾₍₄₎(n) = (1/n!) Σ_{σ,γ} δ(γ⁴σ⁴), §5.2 has the term (1/4n!) Σ δ(σ⁴γ⁴) with the 4-cycle weight 1/4, and the 13 printed terms are those of the OEIS entry. The bijection (σ, γ) ↦ (σ, γ⁻¹) is correct. [a232219/check_terms.py](a232219/check_terms.py) recomputes n ≤ 200 with the audit's formula code: all 200 terms of the b-file agree, and the first 13 equal the OEIS terms ([logs/a232219_terms.txt](logs/a232219_terms.txt)). The audit's brute force gives the same values for n ≤ 9. A232212 is indeed a dead duplicate.

## 6. Lean statements (PR 24, light review)

The definitions in `SignedPerm.lean`, `TwistedWords.lean` and `Ladder.lean` were read against the English claims:
- `B n` (permutations of Fin n × Bool commuting with the sign swap) is the hyperoctahedral group; `D n` (even number of i with σ(i, +) negative) is the Weyl group D_n; `N S a b` counts pairs in S × S. `step1`, `ratio_eq_of_odd_n` and `ratio_eq_of_odd_odd` state exactly Step 1, the odd-n case, and the both-odd case, with the hypotheses n ≥ 1 and a odd where the English has them.
- `HasTwist σ m w` (some factor x ++ σ x with \|x\| ≥ m), `revTwist π x = (xᴿ).map π`, and `countAvoid` over vectors of length n match the word definitions. `hasRevTwist_iff_length_eq` is the nesting lemma; `card_avoid_involution` compares with plain reversal.
- `step` (0 ↦ (1, 0), 1 ↦ (−1, 0), 2 ↦ (0, 1) in ℤ × ZMod 2), `pos`, `SelfAvoiding` (positions 0..n distinct) and `countSAW` match self-avoiding walks on the ladder from a fixed start, which is what A038577 counts.
- `Axioms.lean` pins the axiom list with `#guard_msgs`; the workflow rejects `sorry`, `admit`, `native_decide` and `axiom`. The Lean workflow run on `main` at `9d3968a` succeeded. The audit did not rebuild the Lean project itself.

No mismatch found.

## Issues found

None of these affects a proof or a computed value.

1. `group-sequencings/javaheri-dicyclic-dr/construct.py`, docstring: "the doubling of Lemma 3.8 / Cor. 3.9 of the paper". In v2 these are Lemma 3.5 and Corollary 3.6 (the README has the right numbers).
2. `group-sequencings/javaheri-dicyclic-dr/README.md` says `check_formula.py` was run for odd m from 3 to 9999; `run_all.sh` runs 3 to 3001. The 9999 range is not reproduced by the rerun script (the audit did not rerun it either; its own check covers m ≤ 401).
3. `permutation-counts/power-equation-family/README.md` cites Adin–Hegedüs–Roichman, arXiv:2312.08904, as "v3, 2024-10-30, latest" (twice), and the catalogue row for the xᵃ = yᵇ family says v3 as well. The arXiv API lists v2 (2024-10-30) as the latest version on 2026-12-14.
4. Same README: "N_H(a,b)/\|H\| is an integer because ν_a(χ) is an algebraic integer" gives no reason for that step. It holds because x ↦ χ(xᵃ) is a virtual character (Adams operation), so ν_a(χ) is even a rational integer. The claim is true; the justification is incomplete.
5. `words-and-codes/twisted-repeat-words/README.md`, section 2: "a(n) = 8F(n) − n for even n ≥ 2 and 8F(n) − 4 for odd n … which agrees with all 45 computed terms". The odd formula fails at n = 1 (8F(1) − 4 = 4, but a(1) = 3), and `ladder.py` checks the formula only for 2 ≤ n ≤ 44 (43 terms). Correct wording: for n ≥ 2.
6. Same README, section 1: "61 terms of each" in `data/regular_results.json`; the stored lists have 49, 51, 53 or 61 terms.
7. Same README, section 3, observation: for ternary squares and the (0 1) twist with m = 3, the last ratio a(23)/a(22) (2.8805186451 and 2.8821068890) is slightly above the proved upper bound (2.880518624 and 2.882106888). This is consistent (finite-n ratios of these languages can exceed the growth rate, and the README says so), but it means the "ratio at the end" column is not a lower estimate.

## What the audit did not do

- It did not rebuild the Lean project or recheck the Lean proofs themselves (the kernel does that in CI).
- It did not recheck the literature searches beyond the papers and OEIS entries named above. It noted that Rivera, arXiv:2611.38356 v2 (2026-12-10), now states a theorem of Curtis and Lidón Murcia on the parity of k-th roots; this does not touch the pair counts.
- It did not rerun the 2-plex cross-check search for Dic₄ₘ, the check to m = 9999, or the GAP character method of PR 18.

## Depends on

| Item | Status |
|---|---|
| arXiv:2511.19285 v2, Def. 1.1, Lemma 3.5, Corollary 3.6 | Literature; proofs re-checked by this audit |
| Frobenius–Schur indicator theorem and Brauer's permutation lemma (Result 2) | Literature, standard, not re-proved |
| Adams operations: x ↦ χ(xᵃ) is a virtual character (integrality, issue 4) | Literature, standard, not re-proved |
| Class splitting rule for D_n (x² = y² case) and for A_n (real classes) | Literature, standard, not re-proved |
| arXiv:1307.6490 v1, §5.2 and Appendix B | Literature, read by this audit |
| OEIS entries A002513, A029863, A234254, A038577, A232219, A232212 | Read from github.com/oeis/oeisdata on 2026-12-14 |
| The audit's own scripts in this folder | AI-written, not independently reviewed |
| GAP 4.12.1, SmallGrp 1.5.3, Python 3.13, NumPy 2.5, gcc 13.3 | Tools |

## Rerunning

```
./run_all.sh     # about 15 minutes on 4 cores; needs Python 3 + NumPy + SciPy, gcc, GAP 4.12 with SmallGrp
```

Outputs of the audit run are in [logs/](logs/); [logs/run_all.txt](logs/run_all.txt) is the output of one complete rerun of `run_all.sh` (2026-12-14, 4-core cloud container).
