/-
AI-generated and AI-verified (machine-checked by Lean 4 + Mathlib).

# Pairs `x ^ a = y ^ b` in the hyperoctahedral group `B_n` and in `D_n`

Repository result: `permutation-counts/power-equation-family/README.md`, Result 3.

Signed permutations of `{1, …, n}` are encoded as permutations of `Fin n × Bool`
(`(i, false)` stands for `+i` and `(i, true)` for `−i`) that commute with the sign
swap `(i, s) ↦ (i, !s)`. `D_n` is the set of signed permutations with an even
number of indices `i` sent to a negative value.

What is formalised here:

* `step1` : for odd `a` and `n ≥ 1`,
  `N_D/|D_n| − N_B/|B_n| = (1/|B_n|) · Σ_{(x,y) ∈ B_n², xᵃ = yᵇ} δ(y)`
  (Step 1 of the repository proof).
* `ratio_eq_of_odd_n` : for odd `a`, any `b`, and odd `n`, `N_D/|D_n| = N_B/|B_n|`.
  For `a` and `b` both odd this is the whole repository theorem (there `k = 0`, so the
  theorem says the two ratios agree unless `2 ∣ n`). For even `b` it is the odd-`n` part
  of the theorem only; the cases with `n` even and `2^{k+1} ∤ n` are **not** formalised
  (they need the cycle-type root-counting product, see the README).

The proof of the odd-`n` case is not the repository's generating-function argument: it
uses that the sign swap `z` is central in `B_n` and, for odd `n`, has `δ(z) = −1`, so
`(x, y) ↦ (x zᵇ, y z)` matches the solutions with `δ(y) = 1` with those with `δ(y) = −1`.
-/
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Fintype.Perm
import Mathlib.Data.Fintype.Prod
import Mathlib.Algebra.Order.Field.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith

open Finset

namespace CmrLean.SignedPerm

/-- The sign swap `(i, s) ↦ (i, !s)` on `Fin n × Bool`. -/
def flip (n : ℕ) : Equiv.Perm (Fin n × Bool) where
  toFun p := (p.1, !p.2)
  invFun p := (p.1, !p.2)
  left_inv p := by simp
  right_inv p := by simp

/-- The hyperoctahedral group `B_n`, as the set of permutations of `Fin n × Bool`
that commute with the sign swap. -/
def B (n : ℕ) : Finset (Equiv.Perm (Fin n × Bool)) :=
  univ.filter fun σ => σ * flip n = flip n * σ

/-- Number of `i` with `σ(+i)` negative. -/
def negCount {n : ℕ} (σ : Equiv.Perm (Fin n × Bool)) : ℕ :=
  (univ.filter fun i : Fin n => (σ (i, false)).2 = true).card

/-- The Weyl group `D_n`: signed permutations with an even number of sign changes. -/
def D (n : ℕ) : Finset (Equiv.Perm (Fin n × Bool)) :=
  (B n).filter fun σ => Even (negCount σ)

/-- `N_S(a, b) = #{(x, y) ∈ S × S : xᵃ = yᵇ}`. -/
def N {G : Type*} [Monoid G] [DecidableEq G] (S : Finset G) (a b : ℕ) : ℕ :=
  ((S ×ˢ S).filter fun p => p.1 ^ a = p.2 ^ b).card

/-- The sign character `δ(σ) = (−1)^(number of sign changes)`. -/
def δ {n : ℕ} (σ : Equiv.Perm (Fin n × Bool)) : ℤ := (-1) ^ negCount σ

/-! ### Basic facts about `B_n` -/

variable {n : ℕ}

@[simp] lemma flip_apply (p : Fin n × Bool) : flip n p = (p.1, !p.2) := rfl

lemma mem_B {σ : Equiv.Perm (Fin n × Bool)} :
    σ ∈ B n ↔ ∀ p, σ (flip n p) = flip n (σ p) := by
  simp only [B, mem_filter, mem_univ, true_and]
  constructor
  · intro h p
    have := congrArg (fun f : Equiv.Perm _ => f p) h
    simpa [Equiv.Perm.mul_apply] using this
  · intro h
    ext p : 1
    have := h p
    simpa [Equiv.Perm.mul_apply] using this

lemma apply_true {σ : Equiv.Perm (Fin n × Bool)} (hσ : σ ∈ B n) (i : Fin n) :
    σ (i, true) = ((σ (i, false)).1, !(σ (i, false)).2) := by
  have := (mem_B.1 hσ) (i, false)
  simpa using this

lemma one_mem_B : (1 : Equiv.Perm (Fin n × Bool)) ∈ B n := by
  simp [B]

lemma mul_mem_B {σ τ : Equiv.Perm (Fin n × Bool)} (hσ : σ ∈ B n) (hτ : τ ∈ B n) :
    σ * τ ∈ B n := by
  rw [mem_B] at *
  intro p
  simp only [Equiv.Perm.mul_apply]
  rw [hτ, hσ]

lemma pow_mem_B {σ : Equiv.Perm (Fin n × Bool)} (hσ : σ ∈ B n) (k : ℕ) : σ ^ k ∈ B n := by
  induction k with
  | zero => simpa using one_mem_B
  | succ k ih => rw [pow_succ]; exact mul_mem_B ih hσ

lemma flip_mem_B : flip n ∈ B n := by
  simp [B]

lemma flip_mul_flip : flip n * flip n = 1 := by
  ext p : 1
  simp [Equiv.Perm.mul_apply]

/-- `flip n` is central in `B n`. -/
lemma comm_flip {σ : Equiv.Perm (Fin n × Bool)} (hσ : σ ∈ B n) : σ * flip n = flip n * σ := by
  simpa [B] using hσ

/-- The underlying permutation of a signed permutation is injective. -/
lemma perm_part_injective {σ : Equiv.Perm (Fin n × Bool)} (hσ : σ ∈ B n) :
    Function.Injective fun i : Fin n => (σ (i, false)).1 := by
  intro i j hij
  simp only at hij
  by_cases hs : (σ (i, false)).2 = (σ (j, false)).2
  · have : σ (i, false) = σ (j, false) := Prod.ext hij hs
    have := σ.injective this
    simpa using this
  · have : σ (i, false) = σ (j, true) := by
      rw [apply_true hσ]
      refine Prod.ext hij ?_
      revert hs
      cases (σ (i, false)).2 <;> cases (σ (j, false)).2 <;> simp
    have := σ.injective this
    simp at this

/-! ### The sign character -/

/-- `±1` from a sign bit. -/
def sgn (s : Bool) : ℤ := if s then -1 else 1

lemma sgn_xor (s t : Bool) : sgn (xor s t) = sgn s * sgn t := by
  cases s <;> cases t <;> simp [sgn]

lemma δ_eq_prod (σ : Equiv.Perm (Fin n × Bool)) :
    δ σ = ∏ i : Fin n, sgn (σ (i, false)).2 := by
  rw [δ, negCount]
  have h : ∀ i : Fin n, sgn (σ (i, false)).2 =
      if (σ (i, false)).2 = true then (-1 : ℤ) else 1 := fun i => by
    simp [sgn]
  simp_rw [h]
  rw [Finset.prod_ite]
  simp

lemma δ_mul {σ τ : Equiv.Perm (Fin n × Bool)} (hσ : σ ∈ B n) (hτ : τ ∈ B n) :
    δ (σ * τ) = δ σ * δ τ := by
  rw [δ_eq_prod, δ_eq_prod, δ_eq_prod]
  have key : ∀ i : Fin n, sgn ((σ * τ) (i, false)).2 =
      sgn (σ ((τ (i, false)).1, false)).2 * sgn (τ (i, false)).2 := by
    intro i
    rw [Equiv.Perm.mul_apply]
    obtain ⟨j, s⟩ := τ (i, false)
    cases s
    · simp [sgn]
    · rw [apply_true hσ]
      simp only
      cases (σ (j, false)).2 <;> simp [sgn]
  simp_rw [key]
  rw [Finset.prod_mul_distrib]
  congr 1
  exact Fintype.prod_bijective _ (Finite.injective_iff_bijective.1 (perm_part_injective hτ))
    _ _ (fun _ => rfl)

lemma δ_one : δ (1 : Equiv.Perm (Fin n × Bool)) = 1 := by
  simp [δ, negCount]

lemma δ_pow {σ : Equiv.Perm (Fin n × Bool)} (hσ : σ ∈ B n) (k : ℕ) : δ (σ ^ k) = δ σ ^ k := by
  induction k with
  | zero => simpa using δ_one
  | succ k ih => rw [pow_succ, δ_mul (pow_mem_B hσ k) hσ, ih, pow_succ]

lemma δ_sq (σ : Equiv.Perm (Fin n × Bool)) : δ σ ^ 2 = 1 := by
  rw [δ, ← pow_mul, mul_comm, pow_mul]; simp

lemma δ_cases (σ : Equiv.Perm (Fin n × Bool)) : δ σ = 1 ∨ δ σ = -1 := by
  rcases Nat.even_or_odd (negCount σ) with h | h
  · left; exact h.neg_one_pow
  · right; exact h.neg_one_pow

lemma δ_eq_one_iff (σ : Equiv.Perm (Fin n × Bool)) : δ σ = 1 ↔ Even (negCount σ) := by
  rw [δ]
  constructor
  · intro h
    rcases Nat.even_or_odd (negCount σ) with h' | h'
    · exact h'
    · rw [h'.neg_one_pow] at h; norm_num at h
  · intro h; exact h.neg_one_pow

lemma δ_odd_pow (σ : Equiv.Perm (Fin n × Bool)) {a : ℕ} (ha : Odd a) : δ σ ^ a = δ σ := by
  obtain ⟨k, rfl⟩ := ha
  rw [pow_succ, pow_mul, δ_sq, one_pow, one_mul]

lemma δ_flip : δ (flip n) = (-1) ^ n := by
  simp [δ, negCount]

lemma mem_D {σ : Equiv.Perm (Fin n × Bool)} : σ ∈ D n ↔ σ ∈ B n ∧ δ σ = 1 := by
  simp [D, δ_eq_one_iff]

/-! ### Counting -/

/-- If `B_n` contains an involution `e` with `δ(e) = −1`, then `|B_n| = 2 |D_n|`. -/
lemma card_B_eq_two_mul {e : Equiv.Perm (Fin n × Bool)} (he : e ∈ B n) (he2 : e * e = 1)
    (hδ : δ e = -1) : (B n).card = 2 * (D n).card := by
  have hsplit := Finset.card_filter_add_card_filter_not (s := B n) (fun σ => Even (negCount σ))
  have hD : (D n).card = ((B n).filter fun σ => ¬ Even (negCount σ)).card := by
    apply Finset.card_nbij' (fun σ => σ * e) (fun σ => σ * e)
    · intro σ hσ
      simp only [D, coe_filter, Set.mem_ofPred_eq] at hσ ⊢
      refine ⟨mul_mem_B hσ.1 he, ?_⟩
      rw [← δ_eq_one_iff, δ_mul hσ.1 he, (δ_eq_one_iff σ).2 hσ.2, hδ]; norm_num
    · intro σ hσ
      simp only [D, coe_filter, Set.mem_ofPred_eq] at hσ ⊢
      refine ⟨mul_mem_B hσ.1 he, ?_⟩
      rw [← δ_eq_one_iff, δ_mul hσ.1 he, hδ]
      rcases δ_cases σ with h | h
      · exact absurd ((δ_eq_one_iff σ).1 h) hσ.2
      · rw [h]; norm_num
    · intro σ _; simp [mul_assoc, he2]
    · intro σ _; simp [mul_assoc, he2]
  rw [← hsplit, ← hD]
  simp only [D]
  ring

/-- The solution set `{(x, y) ∈ B_n² : xᵃ = yᵇ}`. -/
def sols (n a b : ℕ) : Finset (Equiv.Perm (Fin n × Bool) × Equiv.Perm (Fin n × Bool)) :=
  (B n ×ˢ B n).filter fun p => p.1 ^ a = p.2 ^ b

lemma mem_sols {n a b : ℕ} {p : Equiv.Perm (Fin n × Bool) × Equiv.Perm (Fin n × Bool)} :
    p ∈ sols n a b ↔ p.1 ∈ B n ∧ p.2 ∈ B n ∧ p.1 ^ a = p.2 ^ b := by
  simp [sols, and_assoc]

/-- On a solution with `a` odd, `δ(x) = δ(y)ᵇ`. -/
lemma δ_fst {a b : ℕ} (ha : Odd a) {p : Equiv.Perm (Fin n × Bool) × Equiv.Perm (Fin n × Bool)}
    (hp : p ∈ sols n a b) : δ p.1 = δ p.2 ^ b := by
  rw [mem_sols] at hp
  obtain ⟨h1, h2, h3⟩ := hp
  rw [← δ_odd_pow p.1 ha, ← δ_pow h1, h3, δ_pow h2]

/-- Solutions with `δ(y) = 1` are exactly the solutions in `D_n × D_n`. -/
lemma N_D_eq {a b : ℕ} (ha : Odd a) :
    N (D n) a b = ((sols n a b).filter fun p => Even (negCount p.2)).card := by
  unfold N
  congr 1
  ext p
  simp only [mem_filter, mem_product, sols]
  constructor
  · rintro ⟨⟨h1, h2⟩, h3⟩
    rw [mem_D] at h1 h2
    exact ⟨⟨⟨h1.1, h2.1⟩, h3⟩, (δ_eq_one_iff _).1 h2.2⟩
  · rintro ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩
    have hp : p ∈ sols n a b := by simp [sols, h1, h2, h3]
    have hy : δ p.2 = 1 := (δ_eq_one_iff _).2 h4
    have hx : δ p.1 = 1 := by rw [δ_fst ha hp, hy, one_pow]
    exact ⟨⟨mem_D.2 ⟨h1, hx⟩, mem_D.2 ⟨h2, hy⟩⟩, h3⟩

lemma N_B_eq (a b : ℕ) : N (B n) a b = (sols n a b).card := rfl

lemma sum_δ_eq (a b : ℕ) :
    (∑ p ∈ sols n a b, δ p.2) =
      ((sols n a b).filter fun p => Even (negCount p.2)).card -
      ((sols n a b).filter fun p => ¬ Even (negCount p.2)).card := by
  rw [← Finset.sum_filter_add_sum_filter_not (sols n a b) (fun p => Even (negCount p.2))]
  have h1 : (∑ p ∈ (sols n a b).filter (fun p => Even (negCount p.2)), δ p.2) =
      ∑ p ∈ (sols n a b).filter (fun p => Even (negCount p.2)), (1 : ℤ) := by
    apply Finset.sum_congr rfl
    intro p hp
    simp only [mem_filter] at hp
    exact (δ_eq_one_iff _).2 hp.2
  have h2 : (∑ p ∈ (sols n a b).filter (fun p => ¬ Even (negCount p.2)), δ p.2) =
      ∑ p ∈ (sols n a b).filter (fun p => ¬ Even (negCount p.2)), (-1 : ℤ) := by
    apply Finset.sum_congr rfl
    intro p hp
    simp only [mem_filter] at hp
    rcases δ_cases p.2 with h | h
    · exact absurd ((δ_eq_one_iff _).1 h) hp.2
    · exact h
  rw [h1, h2]
  simp only [sum_const, nsmul_eq_mul, mul_one, mul_neg]
  ring

lemma D_nonempty : 0 < (D n).card :=
  Finset.card_pos.2 ⟨1, mem_D.2 ⟨one_mem_B, δ_one⟩⟩

/-- A single sign change at index `0`. -/
def e0 (hn : 0 < n) : Equiv.Perm (Fin n × Bool) := Equiv.swap (⟨0, hn⟩, false) (⟨0, hn⟩, true)

lemma e0_mem (hn : 0 < n) : e0 hn ∈ B n := by
  rw [mem_B]
  intro p
  obtain ⟨i, s⟩ := p
  simp only [e0, flip_apply, Equiv.swap_apply_def]
  by_cases hi : i = ⟨0, hn⟩ <;> cases s <;> simp [hi]

lemma e0_sq (hn : 0 < n) : e0 hn * e0 hn = 1 := by
  simp [e0]

lemma δ_e0 (hn : 0 < n) : δ (e0 hn) = -1 := by
  have : negCount (e0 hn) = 1 := by
    rw [negCount, Finset.card_eq_one]
    refine ⟨⟨0, hn⟩, ?_⟩
    ext i
    simp only [e0, mem_singleton, Equiv.swap_apply_def]
    by_cases hi : i = ⟨0, hn⟩ <;> simp [hi]
  simp [δ, this]

/-! ### Main statements -/

/-- **Step 1 of the repository proof.** For odd `a` and `n ≥ 1`,
`N_D(a,b)/|D_n| − N_B(a,b)/|B_n| = (1/|B_n|) Σ_{(x,y) ∈ B_n², xᵃ = yᵇ} δ(y)`. -/
theorem step1 (n a b : ℕ) (hn : 0 < n) (ha : Odd a) :
    (N (D n) a b : ℚ) / (D n).card - (N (B n) a b : ℚ) / (B n).card =
      ((∑ p ∈ sols n a b, δ p.2 : ℤ) : ℚ) / (B n).card := by
  have hB := card_B_eq_two_mul (e0_mem hn) (e0_sq hn) (δ_e0 hn)
  have hsplit := Finset.card_filter_add_card_filter_not (s := sols n a b)
    (fun p => Even (negCount p.2))
  rw [sum_δ_eq, N_D_eq ha, N_B_eq, hB, ← hsplit]
  have hD : ((D n).card : ℚ) ≠ 0 := by exact_mod_cast D_nonempty.ne'
  push_cast
  field_simp
  ring

/-- For odd `n`, the map `(x, y) ↦ (x zᵇ, y z)` (with `z` the central sign swap)
shows that the signed sum `Σ δ(y)` over solutions vanishes. -/
lemma card_even_eq_card_odd (a b : ℕ) (ha : Odd a) (hn : Odd n) :
    ((sols n a b).filter fun p => Even (negCount p.2)).card =
      ((sols n a b).filter fun p => ¬ Even (negCount p.2)).card := by
  have hz := flip_mem_B (n := n)
  have hδz : δ (flip n) = -1 := by rw [δ_flip, hn.neg_one_pow]
  have hzz : flip n ^ b * flip n ^ b = 1 := by
    rw [← pow_add, ← two_mul, pow_mul, sq, flip_mul_flip, one_pow]
  -- `ψ (x, y) = (x * z^b, y * z)`
  let ψ : Equiv.Perm (Fin n × Bool) × Equiv.Perm (Fin n × Bool) →
      Equiv.Perm (Fin n × Bool) × Equiv.Perm (Fin n × Bool) :=
    fun p => (p.1 * flip n ^ b, p.2 * flip n)
  have hψsol : ∀ p ∈ sols n a b, ψ p ∈ sols n a b := by
    intro p hp
    rw [mem_sols] at hp ⊢
    obtain ⟨h1, h2, h3⟩ := hp
    refine ⟨mul_mem_B h1 (pow_mem_B hz b), mul_mem_B h2 hz, ?_⟩
    simp only [ψ]
    have c1 : Commute p.1 (flip n ^ b) := (Commute.pow_right (comm_flip h1) b)
    have c2 : Commute p.2 (flip n) := comm_flip h2
    rw [c1.mul_pow, c2.mul_pow, h3, ← pow_mul]
    congr 1
    obtain ⟨k, rfl⟩ := ha
    rw [show b * (2 * k + 1) = 2 * (b * k) + b by ring, pow_add, pow_mul, sq, flip_mul_flip,
      one_pow, one_mul]
  have hψψ : ∀ p : Equiv.Perm (Fin n × Bool) × Equiv.Perm (Fin n × Bool), ψ (ψ p) = p := by
    intro p
    simp only [ψ, mul_assoc, hzz, flip_mul_flip, mul_one]
  have hδψ : ∀ p ∈ sols n a b, δ (ψ p).2 = - δ p.2 := by
    intro p hp
    rw [mem_sols] at hp
    simp only [ψ]
    rw [δ_mul hp.2.1 hz, hδz]; ring
  apply Finset.card_nbij' ψ ψ
  · intro p hp
    simp only [coe_filter, Set.mem_ofPred_eq] at hp ⊢
    refine ⟨hψsol p hp.1, ?_⟩
    rw [← δ_eq_one_iff, hδψ p hp.1, (δ_eq_one_iff _).2 hp.2]; norm_num
  · intro p hp
    simp only [coe_filter, Set.mem_ofPred_eq] at hp ⊢
    refine ⟨hψsol p hp.1, ?_⟩
    rw [← δ_eq_one_iff, hδψ p hp.1]
    rcases δ_cases p.2 with h | h
    · exact absurd ((δ_eq_one_iff _).1 h) hp.2
    · rw [h]; norm_num
  · intro p _; exact hψψ p
  · intro p _; exact hψψ p

/-- **Odd `n`.** For odd `a`, any `b ≥ 0` and odd `n`,
`N_{D_n}(a, b) / |D_n| = N_{B_n}(a, b) / |B_n|`.

With `a` and `b` both odd this is the full repository theorem (`k = v₂(b) = 0`). -/
theorem ratio_eq_of_odd_n (n a b : ℕ) (ha : Odd a) (hn : Odd n) :
    (N (D n) a b : ℚ) / (D n).card = (N (B n) a b : ℚ) / (B n).card := by
  have hn0 : 0 < n := hn.pos
  have h := step1 n a b hn0 ha
  rw [sum_δ_eq, card_even_eq_card_odd a b ha hn, sub_self] at h
  simpa [sub_eq_zero] using h

/-- The repository theorem in the case `a`, `b` both odd: `N_D/|D_n| = N_B/|B_n|`
unless `2 ∣ n`. -/
theorem ratio_eq_of_odd_odd (n a b : ℕ) (ha : Odd a) (_hb : Odd b) (hn : ¬ 2 ∣ n) :
    (N (D n) a b : ℚ) / (D n).card = (N (B n) a b : ℚ) / (B n).card :=
  ratio_eq_of_odd_n n a b ha (Nat.odd_iff.2 (Nat.two_dvd_ne_zero.1 hn))

end CmrLean.SignedPerm
