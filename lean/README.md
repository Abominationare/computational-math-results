# Lean 4 formalisations of proofs in this repository

> **AI-generated and AI-verified (machine-checked by Lean).** The Lean statements and proofs were written by an AI system (Claude, by Anthropic). The Lean 4 kernel checks the proofs. No human has reviewed whether the Lean statements say the same thing as the English ones; the side-by-side statements and the evaluation checks below are there so that a reader can check this.

## At a glance

### Statement

Lean 4 + Mathlib proofs of seven theorems from [permutation-counts/power-equation-family](../permutation-counts/power-equation-family/) (Result 3, Step 1 and the odd-n case) and [words-and-codes/twisted-repeat-words](../words-and-codes/twisted-repeat-words/) (nesting lemma, involution statement, ladder identity with A038577), and of the full result of [group-sequencings/javaheri-dicyclic-dr](../group-sequencings/javaheri-dicyclic-dr/): Dic₄ₘ is DR-sequenceable for every odd m, including the paper's Lemma 3.5 and Corollary 3.6 (section 4). They are listed side by side with their English statements below.

### Status

| Kind | What |
|---|---|
| Lean-checked | The seven theorems of sections 1–3 and the four of section 4; no `sorry`, no `native_decide`, only `propext`, `Classical.choice`, `Quot.sound` (enforced in the build) |
| Checked | `#guard` evaluations that the Lean definitions reproduce the repository tables for small n, and accept the paper's own sequencings (Table 3) and the repository's DR-sequence for m = 3 |
| Audit | Statement review 2026-12-14 of sections 1–3: passed. Section 4: separate statement review 2026-12-14, passed ([report](../audits/2026-12-14-dic4m-lean-statements/README.md)) |

Statement review (2026-12-14, passed): a separate AI session compared each Lean statement and its definitions (`B`, `D`, `N`, `HasTwist`, `revTwist`, `countAvoid`, `step`, `SelfAvoiding`, `countSAW`) with the English claims in the table below and found no mismatch. It did not rebuild the project; the Lean workflow on `main` at `9d3968a` passed. Details: [audit report](../audits/2026-12-14-adversarial/README.md#6-lean-statements-pr-24-light-review). The review is AI work and has not been reviewed by a person.

### Depends on

- Lean `leanprover/lean4:v4.36.0` and Mathlib `v4.36.0` (commit `fc4f59e5…`), pinned in [lean-toolchain](lean-toolchain) and [lake-manifest.json](lake-manifest.json): trusted, not checked here.
- The repository tables used in the `#guard` checks: [power-equation-family/data](../permutation-counts/power-equation-family/data/) and [twisted-repeat-words/data](../words-and-codes/twisted-repeat-words/data/); for section 4, Table 3 of arXiv:2511.19285 v2 and the output of [construct.py](../group-sequencings/javaheri-dicyclic-dr/construct.py).

### How to rerun

```sh
cd lean
lake exe cache get && lake build   # about 2 minutes after the cache
```

The GitHub Action [lean.yml](../.github/workflows/lean.yml) runs the same build on every push and pull request.

### Prior published values

Not applicable: these are formal proofs of the repository's own statements. A038577 and Zeilberger's closed form (arXiv:math/9506214) are the published side of the ladder identity.

---

Written 2026-12-14. Toolchain `leanprover/lean4:v4.36.0` ([lean-toolchain](lean-toolchain)); Mathlib tag `v4.36.0`, commit `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` ([lake-manifest.json](lake-manifest.json)).

## What is certified and what is only checked

| Status | What |
|---|---|
| **Certified** (kernel-checked proof, no `sorry`, no `native_decide`, only the standard axioms) | The eleven theorems listed below |
| **Checked** (Lean evaluates the definitions by compiled code with `#guard`; not a proof) | That the definitions reproduce the repository tables for small n: B_n and D_n counts for n ≤ 3 (all 45 pairs 2 ≤ a ≤ b ≤ 10) and n = 4 (6 pairs); word counts for 6 settings; A038577 to n = 12. For section 4: see its statement checks |
| **Not formalised** | See [Skipped](#skipped-and-why) |

The axiom audit is part of the build: [CmrLean/Axioms.lean](CmrLean/Axioms.lean) uses `#guard_msgs` on `#print axioms`, so the build fails unless each main theorem depends only on `propext`, `Classical.choice` and `Quot.sound` (one of them needs only `propext` and `Quot.sound`). The GitHub Action [lean.yml](../.github/workflows/lean.yml) runs `lake build` on every push and pull request, and also rejects the words `sorry`, `admit` and `native_decide` in the sources.

What the certificate does not cover: that Lean, Mathlib and the compiler are correct, and that the Lean definitions mean what the English says. For the second point, read the definitions below; they are short and use only plain Mathlib notions (permutations, finite sets, lists, sums).

## 1. B_n and D_n: pairs with xᵃ = yᵇ (from PRs 19–20)

Source: [permutation-counts/power-equation-family](../permutation-counts/power-equation-family/README.md), Result 3. File: [CmrLean/SignedPerm.lean](CmrLean/SignedPerm.lean).

**Definitions.** A signed permutation of {1..n} is a permutation of `Fin n × Bool` (`(i, false)` = +i, `(i, true)` = −i) that commutes with the sign swap. D_n is the set of those with an even number of i sent to a negative value. N_S(a, b) = #{(x, y) ∈ S × S : xᵃ = yᵇ}.

```lean
def flip (n : ℕ) : Equiv.Perm (Fin n × Bool)          -- (i, s) ↦ (i, !s)
def B (n : ℕ) : Finset (Equiv.Perm (Fin n × Bool)) :=
  univ.filter fun σ => σ * flip n = flip n * σ
def negCount (σ : Equiv.Perm (Fin n × Bool)) : ℕ :=
  (univ.filter fun i : Fin n => (σ (i, false)).2 = true).card
def D (n : ℕ) := (B n).filter fun σ => Even (negCount σ)
def N (S : Finset G) (a b : ℕ) : ℕ := ((S ×ˢ S).filter fun p => p.1 ^ a = p.2 ^ b).card
def δ (σ) : ℤ := (-1) ^ negCount σ
def sols (n a b) := (B n ×ˢ B n).filter fun p => p.1 ^ a = p.2 ^ b
```

| English | Lean |
|---|---|
| Step 1 of the repository proof. For odd a and n ≥ 1, N_D(a,b)/\|D_n\| − N_B(a,b)/\|B_n\| = (1/\|B_n\|) Σ_{(x,y) ∈ B_n², xᵃ = yᵇ} δ(y). | `theorem step1 (n a b : ℕ) (hn : 0 < n) (ha : Odd a) : (N (D n) a b : ℚ) / (D n).card - (N (B n) a b : ℚ) / (B n).card = ((∑ p ∈ sols n a b, δ p.2 : ℤ) : ℚ) / (B n).card` |
| For odd a, every b, and odd n: N_D(a,b)/\|D_n\| = N_B(a,b)/\|B_n\|. | `theorem ratio_eq_of_odd_n (n a b : ℕ) (ha : Odd a) (hn : Odd n) : (N (D n) a b : ℚ) / (D n).card = (N (B n) a b : ℚ) / (B n).card` |
| The repository theorem when a and b are both odd (there k = v₂(b) = 0): the two ratios agree unless 2 divides n. | `theorem ratio_eq_of_odd_odd (n a b : ℕ) (ha : Odd a) (_hb : Odd b) (hn : ¬ 2 ∣ n) : (N (D n) a b : ℚ) / (D n).card = (N (B n) a b : ℚ) / (B n).card` |

**How much of Result 3 this is.** The repository theorem says: for a odd and k = v₂(b), the ratios agree unless 2^{k+1} divides n. The Lean file proves it completely for b odd (k = 0), and for b even it proves the odd-n part. The cases with b even, n even and 2^{k+1} ∤ n (for example x³ = y² at n = 2, 6, 10, …) are **not** formalised: the repository proof of those uses the cycle-type product for root counts in B_n, which would first need signed cycle types and the root-counting product formula in Lean (see Skipped).

**Proof used.** Not the repository's generating-function argument. The sign swap z is central in B_n and δ(z) = (−1)ⁿ. For a odd, every solution has δ(x) = δ(y)ᵇ, so the solutions with δ(y) = 1 are exactly the pairs in D_n². For odd n, (x, y) ↦ (x zᵇ, y z) is an involution on the solutions that changes δ(y), so the signed sum is 0. |B_n| = 2|D_n| comes from multiplying by a single sign change.

**Statement checks** ([CmrLean/SignedPermCheck.lean](CmrLean/SignedPermCheck.lean)): Lean computes N_B/|B_n| and N_D/|D_n| from these definitions and matches `data/B_normalized.txt` and `data/D_normalized.txt` for n = 1, 2, 3 (all 45 pairs) and n = 4 (pairs (2,2), (2,3), (3,3), (3,4), (3,8), (5,6)), plus |B_n| = 2, 8, 48, 384 and |D_n| = 1, 4, 24, 192.

## 2. Ladder words and A038577 (from PR 21)

Source: [words-and-codes/twisted-repeat-words](../words-and-codes/twisted-repeat-words/README.md), section 2. File: [CmrLean/Ladder.lean](CmrLean/Ladder.lean).

**Definitions.** Letters 0, 1, 2 are steps right, left, and to the other row of the ladder ℤ × ZMod 2. π swaps 0 and 1 and fixes 2. A word *has a twist* if some factor (contiguous block) is x ++ π(x) with |x| ≥ m.

```lean
def HasTwist (σ : List α → List α) (m : ℕ) (w : List α) : Prop :=
  ∃ x : List α, m ≤ x.length ∧ x ++ σ x <:+: w          -- <:+: is "is a factor of"
def step : Fin 3 → ℤ × ZMod 2 | 0 => (1, 0) | 1 => (-1, 0) | 2 => (0, 1)
def swap01 : Fin 3 → Fin 3 | 0 => 1 | 1 => 0 | 2 => 2
def ladderTwist (x : List (Fin 3)) : List (Fin 3) := x.map swap01
def pos (w : List (Fin 3)) (i : ℕ) : ℤ × ZMod 2 := ((w.take i).map step).sum
def SelfAvoiding (w : List (Fin 3)) : Prop :=
  ((List.range (w.length + 1)).map (pos w)).Nodup
def countAvoid (k n : ℕ) (σ) (m : ℕ) : ℕ :=
  (univ.filter fun w : List.Vector (Fin k) n => ¬ HasTwist σ m w.toList).card
def countSAW (n : ℕ) : ℕ :=
  (univ.filter fun w : List.Vector (Fin 3) n => SelfAvoiding w.toList).card
```

| English | Lean |
|---|---|
| A word over {0, 1, 2} contains no factor x·π(x) with x nonempty if and only if its walk on the ladder never revisits a point. | `theorem avoid_iff_selfAvoiding (w : List (Fin 3)) : ¬ HasTwist ladderTwist 1 w ↔ SelfAvoiding w` |
| For every n, the number of such words of length n equals the number of n-step self-avoiding walks on the ladder (A038577; a walk is determined by its steps). | `theorem count_eq (n : ℕ) : countAvoid 3 n ladderTwist 1 = countSAW n` |

**Proof used.** The repository's bijection, with the step "a shortest closed sub-walk is a rectangle boundary" done by a word argument instead of geometry: take a closed sub-walk of least length L and extend its letters with period L. Then a window has zero displacement exactly when its length is a multiple of L. For L ≥ 3 there are no backtracks 01, 10, 22, so a pattern 0 2 1 occurs; growing it to 0ʲ 2 1ʲ until it stops gives a closed window 2 0ʲ 2 1ʲ or 0ʲ 2 1ʲ 2, so L = 2j + 2 and the sub-walk is y·π(y). L = 1 and L = 2 are checked directly.

**Statement checks** ([CmrLean/WordsCheck.lean](CmrLean/WordsCheck.lean)): `countAvoid 3 n ladderTwist 1` for n ≤ 8 and `countSAW n` for n ≤ 12 equal 1, 3, 6, 12, 20, 36, 58, 100, 160, 268, 430, 708, 1140 (A038577 and `data/tables/runs_3_1_102.txt`). Zeilberger's closed form 8F(n) − n / 8F(n) − 4 is not formalised.

## 3. Reversed twists: nesting lemma and involutions (from PR 21)

Source: [words-and-codes/twisted-repeat-words](../words-and-codes/twisted-repeat-words/README.md), section 1. File: [CmrLean/TwistedWords.lean](CmrLean/TwistedWords.lean).

```lean
def revTwist (π : α → α) (x : List α) : List α := (x.reverse).map π     -- σ(x) = π(xᴿ)
```

| English | Lean |
|---|---|
| Nesting lemma: a word contains some x·π(xᴿ) with \|x\| ≥ m if and only if it contains one with \|x\| = m (so the language is regular). | `theorem hasRevTwist_iff_length_eq (π : α → α) (m : ℕ) (w : List α) : HasTwist (revTwist π) m w ↔ ∃ x : List α, x.length = m ∧ x ++ revTwist π x <:+: w` |
| If π is an involution, then for all n and m, the number of words of length n over k letters avoiding x·π(xᴿ) (\|x\| ≥ m) equals the number avoiding even palindromes x·xᴿ (\|x\| ≥ m). | `theorem card_avoid_involution {k : ℕ} {π : Fin k → Fin k} (hπ : ∀ a, π (π a) = a) (n m : ℕ) : countAvoid k n (revTwist π) m = countAvoid k n List.reverse m` |

**Proof used.** The repository's: apply π at odd positions. A factor x·π(xᴿ) starting at position s becomes an even palindrome, and back.

**Statement checks** ([CmrLean/WordsCheck.lean](CmrLean/WordsCheck.lean)): binary even palindromes m = 2 (n ≤ 11) and m = 3 (n ≤ 11), binary antipalindromes m = 2, ternary reversal and reversal-then-(0 1) with m = 2 (n ≤ 7), all equal to the repository tables; ternary reversal-then-(+1 mod 3), m = 2, gives 513 at n = 6 against 510 for reversal, as in the repository table (that π is not an involution).

## 4. Dic₄ₘ is DR-sequenceable for odd m (from PR 23)

Source: [group-sequencings/javaheri-dicyclic-dr](../group-sequencings/javaheri-dicyclic-dr/README.md) (Steps 1–4) and M. Javaheri, [arXiv:2511.19285](https://arxiv.org/abs/2511.19285) v2, Definition 1.1, Lemma 3.5, Corollary 3.6, Question 3.10. Files: [CmrLean/Dicyclic.lean](CmrLean/Dicyclic.lean), checks in [CmrLean/DicyclicCheck.lean](CmrLean/DicyclicCheck.lean).

**The group.** Mathlib's `QuaternionGroup m` is the dicyclic group of order 4m (Mathlib's docstring says so). Its elements are `a i` and `xa i` with i ∈ ℤ/2m, and a i·a j = a(i+j), a i·xa j = xa(j−i), xa i·a j = xa(i+j), xa i·xa j = a(m+j−i). With a = `a 1` and b = `xa 0` this is ⟨a, b | a²ᵐ = 1, b² = aᵐ, b⁻¹ab = a⁻¹⟩, and aⁱb = `xa (−i)`; the check file confirms these relations by `decide` for m = 3 and 5.

**Definitions** (all plain lists; `List.count` counts occurrences):

```lean
def quotients : List G → List G            -- x₁⁻¹x₂, x₂⁻¹x₃, …
  | x :: y :: l => (x⁻¹ * y) :: quotients (y :: l)
  | _ => []
def EachNonOneTimes (k : ℕ) (l : List G) : Prop :=     -- l ∈ P_k(G ∖ {1})
  ∀ x : G, l.count x = if x = 1 then 0 else k
def IsDRSequencing (g : List G) : Prop :=              -- Def. 1.1 (ii)
  EachNonOneTimes 2 g ∧ EachNonOneTimes 2 (quotients (g ++ g.take 1))
def DRSequenceable (G) [Group G] [DecidableEq G] : Prop := ∃ g : List G, IsDRSequencing g
def IsSequencingProducts (b : List G) : Prop :=        -- partial products of a sequencing, Def. 1.1 (i)
  b.head? = some 1 ∧ (∀ x : G, b.count x = 1) ∧ EachNonOneTimes 1 (quotients b)
```

`quotients (g ++ g.take 1)` lists g₁⁻¹g₂, …, g_{L−1}⁻¹g_L, g_L⁻¹g₁: the paper's cyclic quotients ǧ (same multiset, started one place later). χ : G → ℤ₂ of the paper is written as a homomorphism to ℤˣ = {±1}, so χ(x) = 0 becomes `χ x = 1`.

| English | Lean |
|---|---|
| Lemma 3.5 of the paper. If b₀ = 1, b₁, …, b_{N−1} are the partial products of a sequencing of G and φ is an automorphism with φ(b₁) = b_{N−1}b₁ and φ(b_{N−1}b₁) = b₁, then b₁, …, b_{N−1}, φ(b₁), …, φ(b_{N−1}) is a DR-sequencing. | `theorem doubling (b : List G) (hb : IsSequencingProducts b) (φ : G ≃* G) (b₁ bₗ : G) (h₁ : b[1]? = some b₁) (hl : b.getLast? = some bₗ) (hφ₁ : φ b₁ = bₗ * b₁) (hφ₂ : φ (bₗ * b₁) = b₁) : IsDRSequencing (b.tail ++ b.tail.map φ)` |
| Corollary 3.6 of the paper. If z is central with z² = 1, χ: G → ℤ₂ is a homomorphism with χ(z) = 0, and G has a sequencing whose partial products satisfy b_{N−1} = z and χ(b₁) = 1, then G is DR-sequenceable. | `theorem drSequenceable_of_sequencing (z : G) (hz : ∀ g, g * z = z * g) (hz2 : z * z = 1) (χ : G →* ℤˣ) (hχz : χ z = 1) (b : List G) (hb : IsSequencingProducts b) (b₁ : G) (h₁ : b[1]? = some b₁) (hl : b.getLast? = some z) (hχ₁ : χ b₁ ≠ 1) : DRSequenceable G` |
| Steps 1–3 of the repository proof. For odd m, the explicit list `seqProducts m` is the list of partial products of a sequencing of Dic₄ₘ, with b₁ = b and b_{4m−1} = aᵐ. | `theorem isSequencingProducts {k : ℕ} (hk : m = 2 * k + 1) : IsSequencingProducts (seqProducts m) ∧ (seqProducts m)[1]? = some (xa 0) ∧ (seqProducts m).getLast? = some (zDic m)` |
| The result (Question 3.10, first part): Dic₄ₘ is DR-sequenceable for every odd m. | `theorem dicyclic_drSequenceable (m : ℕ) (hm : Odd m) : DRSequenceable (QuaternionGroup m)` |

Here `zDic m = a m` (that is, aᵐ). The paper's hypothesis "binary group with unique involution z" enters Corollary 3.6 only through "z central and z² = 1", which is what the Lean statement assumes. The Lean theorem also covers m = 1 (Dic₄ ≅ ℤ₄), which agrees with the paper's Theorem 3.7 (every abelian group except ℤ₂ is DR-sequenceable).

**Proof used.** The repository's Steps 1–4, transcribed into Mathlib's conventions (the README's (x, 1) in D₂ₘ is Mathlib's `sr (−x)`):

* Step 1: `walk m j` is t_j, with t_{4u} = r(−u), t_{4u+1} = sr(2u), t_{4u+2} = sr(−2u−2), t_{4u+3} = r(u+1) (the README's (−u,0), (−2u,1), (2u+2,1), (u+1,0)). `walk_inj`: t₀, …, t_{2m−1} are distinct.
* Step 2: `step m j` is the lifted quotient c_{j+1}: `xa u`, `a (m − 4u − 2)` (the odd lift of the F → F quotient), `xa (−u−1)`, `a (−2u−2)` (the even lift of the R → R quotient) for j = 4u, 4u+1, 4u+2, 4u+3. `proj_step`: under the quotient map Dic₄ₘ → D₂ₘ (`proj`, a i ↦ r i, xa i ↦ sr i), c_{j+1} maps to t_j⁻¹t_{j+1}. `step_inj`, `step_ne_inv`, `step_ne_one`, `step_ne_z`: the c's are distinct, none is the inverse of another or of itself, none is 1 or z. With the length count this is the README's claim that the pairs {c, c⁻¹} partition G ∖ {1, z}.
* Step 3: `seqProducts m` = β₀, …, β_{2m−1}, zβ_{2m−1}, …, zβ₀ with βⱼ = c₁⋯cⱼ. Its quotients are c₁, …, c_{2m−1}, z, c_{2m−1}⁻¹, …, c₁⁻¹ (`quotients_seqProducts`, uses z central); the β's are distinct modulo z because their images are the t's.
* Step 4: Corollary 3.6 with χ(a i) = 1, χ(xa i) = −1.

Each distinctness claim reduces to an integer statement "n divides e" with |e| < 4n, which `dvd_cases` turns into seven linear cases that `omega` checks. Formalising found **no error** in the written proof; the only change is notation.

**What is not formalised.** The README's description of t as a *terrace* of D₂ₘ (each involution once and each pair {y, y⁻¹} twice among the quotients) is not stated as such: the Lean proof uses the finer facts it needs (distinctness of the t's and of the lifted c's) instead. The general remark at the end of the README (other binary groups) is not formalised.

**Statement checks** ([CmrLean/DicyclicCheck.lean](CmrLean/DicyclicCheck.lean)):
* `IsSequencingProducts` accepts the paper's own partial-product lists for Dic₁₂ and Dic₂₀ (arXiv:2511.19285 v2, Table 3), translated with aⁱb = `xa (−i)`, and rejects every adjacent swap tried in the Dic₁₂ list.
* `IsDRSequencing` accepts the DR-sequence printed by `construct.py 3` (the README example). Of its 21 adjacent swaps, exactly two (swapping 4\* and 1\*, which differ by the central z) are accepted again; a separate Python check of the DR condition finds the same two.
* `IsDRSequencing` rejects every list of length ≤ 4 in ℤ₂, which the paper says is not DR-sequenceable.
* The Lean construction gives sequencings (`IsSequencingProducts`) and DR-sequencings for m = 1, 3, 5, …, 13.

## Skipped, and why

| Result | Why not formalised |
|---|---|
| B_n/D_n theorem for b even, n even and 2^{k+1} ∤ n | Needs signed cycle types, the merging lemma and the root-counting product for B_n. No such library exists in Mathlib; building it is a large project |
| Product formula for Z_r ≀ S_n and its subgroups (Result 1); the "small extra zeros" rule; Δ(n) < 0 for x² = y² | Same infrastructure (cycle types of wreath-product elements, conjugacy classes of B_n and D_n) |
| x² = y² counts real classes (Result 2), and the links to A002513 (cubic partitions) and A029863 | The group theory needs Frobenius–Schur indicators and Brauer's permutation lemma, which Mathlib does not have. What remains is a one-line identity of infinite products, which is not worth formalising alone |
| Generating functions of the 41 reversed-twist settings | Computer proofs from a minimal automaton; formalising them means verifying the automaton construction or replaying recurrences in the kernel for large automata (up to 364 states). The verifiers already cover them |
| Growth-rate upper bounds for letterwise twists | Exact rational Perron-vector inequalities on automata with up to 2.3 million states; far beyond kernel evaluation |
| All computed sequences and tables | Covered by the repository's independent verifiers, as agreed |
| Dic₄ₘ: the terrace formulation of Step 1, and the general remark on other binary groups | The proof uses finer distinctness facts instead (section 4); the remark is not a claim |
| Closed form 8F(n) − n (n even), 8F(n) − 4 (n odd), n ≥ 2, for A038577 | A published result (Zeilberger 1995), not one of ours |

## Rerunning

```
cd lean
lake exe cache get   # downloads the Mathlib build for the pinned commit
lake build           # proofs, statement checks and axiom audit; about 2 minutes after the cache
```

Without the Mathlib cache, `lake build` compiles the needed part of Mathlib from source (about 10 minutes on 4 cores).
