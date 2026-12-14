# Lean 4 formalisations of proofs in this repository

> **AI-generated and AI-verified (machine-checked by Lean).** The Lean statements and proofs were written by an AI system (Claude, by Anthropic). The Lean 4 kernel checks the proofs. No human has reviewed whether the Lean statements say the same thing as the English ones; the side-by-side statements and the evaluation checks below are there so that a reader can check this.

## At a glance

### Statement

Lean 4 + Mathlib proofs of seven theorems from [permutation-counts/power-equation-family](../permutation-counts/power-equation-family/) (Result 3, Step 1 and the odd-n case) and [words-and-codes/twisted-repeat-words](../words-and-codes/twisted-repeat-words/) (nesting lemma, involution statement, ladder identity with A038577), listed side by side with their English statements below.

### Status

| Kind | What |
|---|---|
| Lean-checked | The seven theorems below; no `sorry`, no `native_decide`, only `propext`, `Classical.choice`, `Quot.sound` (enforced in the build) |
| Checked | `#guard` evaluations that the Lean definitions reproduce the repository tables for small n |
| Audit | Statement review 2026-12-14: passed |

Statement review (2026-12-14, passed): a separate AI session compared each Lean statement and its definitions (`B`, `D`, `N`, `HasTwist`, `revTwist`, `countAvoid`, `step`, `SelfAvoiding`, `countSAW`) with the English claims in the table below and found no mismatch. It did not rebuild the project; the Lean workflow on `main` at `9d3968a` passed. Details: [audit report](../audits/2026-12-14-adversarial/README.md#6-lean-statements-pr-24-light-review). The review is AI work and has not been reviewed by a person.

### Depends on

- Lean `leanprover/lean4:v4.36.0` and Mathlib `v4.36.0` (commit `fc4f59e5…`), pinned in [lean-toolchain](lean-toolchain) and [lake-manifest.json](lake-manifest.json): trusted, not checked here.
- The repository tables used in the `#guard` checks: [power-equation-family/data](../permutation-counts/power-equation-family/data/) and [twisted-repeat-words/data](../words-and-codes/twisted-repeat-words/data/).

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
| **Certified** (kernel-checked proof, no `sorry`, no `native_decide`, only the standard axioms) | The seven theorems listed below |
| **Checked** (Lean evaluates the definitions by compiled code with `#guard`; not a proof) | That the definitions reproduce the repository tables for small n: B_n and D_n counts for n ≤ 3 (all 45 pairs 2 ≤ a ≤ b ≤ 10) and n = 4 (6 pairs); word counts for 6 settings; A038577 to n = 12 |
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

## Skipped, and why

| Result | Why not formalised |
|---|---|
| B_n/D_n theorem for b even, n even and 2^{k+1} ∤ n | Needs signed cycle types, the merging lemma and the root-counting product for B_n. No such library exists in Mathlib; building it is a large project |
| Product formula for Z_r ≀ S_n and its subgroups (Result 1); the "small extra zeros" rule; Δ(n) < 0 for x² = y² | Same infrastructure (cycle types of wreath-product elements, conjugacy classes of B_n and D_n) |
| x² = y² counts real classes (Result 2), and the links to A002513 (cubic partitions) and A029863 | The group theory needs Frobenius–Schur indicators and Brauer's permutation lemma, which Mathlib does not have. What remains is a one-line identity of infinite products, which is not worth formalising alone |
| Generating functions of the 41 reversed-twist settings | Computer proofs from a minimal automaton; formalising them means verifying the automaton construction or replaying recurrences in the kernel for large automata (up to 364 states). The verifiers already cover them |
| Growth-rate upper bounds for letterwise twists | Exact rational Perron-vector inequalities on automata with up to 2.3 million states; far beyond kernel evaluation |
| All computed sequences and tables | Covered by the repository's independent verifiers, as agreed |
| Closed form 8F(n) − n (n even), 8F(n) − 4 (n odd), n ≥ 2, for A038577 | A published result (Zeilberger 1995), not one of ours |

## Rerunning

```
cd lean
lake exe cache get   # downloads the Mathlib build for the pinned commit
lake build           # proofs, statement checks and axiom audit; about 2 minutes after the cache
```

Without the Mathlib cache, `lake build` compiles the needed part of Mathlib from source (about 10 minutes on 4 cores).
