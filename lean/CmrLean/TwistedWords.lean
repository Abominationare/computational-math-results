/-
AI-generated and AI-verified (machine-checked by Lean 4 + Mathlib).

# Words avoiding a block followed by a twisted copy

Repository result: `words-and-codes/twisted-repeat-words/README.md`, section 1.

A word `w` *contains a twisted repeat* `x · σ(x)` of length at least `m` if some factor
(contiguous block) of `w` has the form `x ++ σ x` with `|x| ≥ m`. For a reversed twist
`σ(x) = π(xᴿ)` this is `x ++ (x.reverse).map π`.

What is formalised here:

* `hasRevTwist_iff_length_eq` (nesting lemma): avoiding all reversed twists with `|x| ≥ m`
  is the same as avoiding those with `|x| = m`.
* `card_avoid_involution` : if `π` is an involution of the alphabet, then for every `n` and
  `m` the number of words of length `n` avoiding `x · π(xᴿ)` (`|x| ≥ m`) equals the
  number avoiding even palindromes `x · xᴿ` (`|x| ≥ m`).
-/
import Mathlib.Data.List.Infix
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Vector.Basic
import Mathlib.Data.Fintype.Vector
import Mathlib.Data.List.Sublists
import Mathlib.Logic.Function.Iterate
import Mathlib.Algebra.Order.Group.Nat
import Mathlib.Tactic.Ring

open List

namespace CmrLean.TwistedWords

variable {α : Type*}

/-- `w` contains a factor `x ++ σ x` with `m ≤ |x|`. -/
def HasTwist (σ : List α → List α) (m : ℕ) (w : List α) : Prop :=
  ∃ x : List α, m ≤ x.length ∧ x ++ σ x <:+: w

/-- Any witness `x` is a sublist of `w`, so the existential can be bounded. -/
lemma hasTwist_iff_sublists (σ : List α → List α) (m : ℕ) (w : List α) :
    HasTwist σ m w ↔ ∃ x ∈ w.sublists, m ≤ x.length ∧ x ++ σ x <:+: w := by
  constructor
  · rintro ⟨x, hm, hx⟩
    refine ⟨x, ?_, hm, hx⟩
    rw [mem_sublists]
    exact ((prefix_append x (σ x)).isInfix.trans hx).sublist
  · rintro ⟨x, _, hm, hx⟩
    exact ⟨x, hm, hx⟩

instance [DecidableEq α] (σ : List α → List α) (m : ℕ) (w : List α) :
    Decidable (HasTwist σ m w) :=
  decidable_of_iff _ (hasTwist_iff_sublists σ m w).symm

/-- The reversed twist `σ(x) = π(xᴿ)`. -/
def revTwist (π : α → α) (x : List α) : List α := (x.reverse).map π

/-- Number of words of length `n` over `Fin k` that avoid `x ++ σ x` for all `|x| ≥ m`. -/
def countAvoid (k n : ℕ) (σ : List (Fin k) → List (Fin k)) (m : ℕ) : ℕ :=
  (Finset.univ.filter fun w : List.Vector (Fin k) n => ¬ HasTwist σ m w.toList).card

/-! ### Nesting lemma -/

lemma revTwist_cons (π : α → α) (a : α) (x : List α) :
    (a :: x) ++ revTwist π (a :: x) = a :: (x ++ revTwist π x) ++ [π a] := by
  simp [revTwist]

/-- **Nesting lemma.** A reversed twist with `|x| ≥ m` contains one with `|x| = m`. -/
theorem hasRevTwist_iff_length_eq (π : α → α) (m : ℕ) (w : List α) :
    HasTwist (revTwist π) m w ↔ ∃ x : List α, x.length = m ∧ x ++ revTwist π x <:+: w := by
  constructor
  · rintro ⟨x, hm, hx⟩
    induction x with
    | nil => exact ⟨[], by simp at hm ⊢; omega, hx⟩
    | cons a x ih =>
      rcases Nat.lt_or_eq_of_le hm with h | h
      · apply ih (by simp at h; omega)
        refine List.IsInfix.trans ?_ hx
        rw [revTwist_cons]
        exact ⟨[a], [π a], by simp⟩
      · exact ⟨a :: x, h.symm, hx⟩
  · rintro ⟨x, hm, hx⟩
    exact ⟨x, hm.ge, hx⟩

/-! ### Involutions give the plain-reversal counts -/

/-- Apply `π^[s + i]` to the letter at position `i`. -/
def alt (π : α → α) : ℕ → List α → List α
  | _, [] => []
  | s, a :: l => π^[s] a :: alt π (s + 1) l

@[simp] lemma alt_nil (π : α → α) (s : ℕ) : alt π s [] = [] := rfl
@[simp] lemma alt_cons (π : α → α) (s : ℕ) (a : α) (l : List α) :
    alt π s (a :: l) = π^[s] a :: alt π (s + 1) l := rfl

@[simp] lemma length_alt (π : α → α) (s : ℕ) (l : List α) : (alt π s l).length = l.length := by
  induction l generalizing s <;> simp [*]

lemma alt_append (π : α → α) (s : ℕ) (l₁ l₂ : List α) :
    alt π s (l₁ ++ l₂) = alt π s l₁ ++ alt π (s + l₁.length) l₂ := by
  induction l₁ generalizing s with
  | nil => simp
  | cons a l ih => simp [ih, Nat.add_assoc, Nat.add_comm 1]

lemma alt_map (π : α → α) (s : ℕ) (l : List α) : alt π s (l.map π) = alt π (s + 1) l := by
  induction l generalizing s with
  | nil => simp
  | cons a l ih => simp [ih, Function.iterate_succ_apply]

section Involution

variable {π : α → α} (hπ : ∀ a, π (π a) = a)
include hπ

lemma iterate_two_add (s : ℕ) (a : α) : π^[s + 2] a = π^[s] a := by
  rw [Function.iterate_add_apply]
  simp [hπ]

lemma iterate_mod_two (s : ℕ) (a : α) : π^[s] a = π^[s % 2] a := by
  induction s using Nat.strong_induction_on with
  | _ s ih =>
    rcases s with _ | _ | s
    · rfl
    · rfl
    · rw [show s + 2 = s + 2 from rfl, iterate_two_add hπ, ih s (by omega)]
      congr 1
      omega

lemma alt_congr {s t : ℕ} (h : s % 2 = t % 2) (l : List α) : alt π s l = alt π t l := by
  induction l generalizing s t with
  | nil => rfl
  | cons a l ih =>
    simp only [alt_cons]
    rw [iterate_mod_two hπ s, iterate_mod_two hπ t, h, ih (s := s + 1) (t := t + 1) (by omega)]

lemma alt_alt (s : ℕ) (l : List α) : alt π s (alt π s l) = l := by
  induction l generalizing s with
  | nil => rfl
  | cons a l ih =>
    simp only [alt_cons, ih]
    rw [← Function.iterate_add_apply, ← two_mul, iterate_mod_two hπ]
    simp

lemma alt_reverse (s : ℕ) (l : List α) :
    alt π s l.reverse = (alt π (s + l.length + 1) l).reverse := by
  induction l generalizing s with
  | nil => simp
  | cons a l ih =>
    rw [reverse_cons, alt_append, ih]
    simp only [alt_cons, alt_nil, length_reverse, length_cons, reverse_cons]
    rw [alt_congr hπ (s := s + l.length + 1) (t := s + (l.length + 1) + 1 + 1) (by omega)]
    congr 2
    rw [show s + (l.length + 1) + 1 = s + l.length + 2 by ring, iterate_two_add hπ]

/-- The map `alt π s` turns `x · π(xᴿ)` into an even palindrome `y · yᴿ`. -/
lemma alt_revTwist (s : ℕ) (x : List α) :
    alt π s (x ++ revTwist π x) = alt π s x ++ (alt π s x).reverse := by
  rw [alt_append, revTwist, alt_map, alt_reverse hπ]
  congr 2
  apply alt_congr hπ
  omega

omit hπ in
lemma alt_infix {u w : List α} (h : u <:+: w) : ∃ s, alt π s u <:+: alt π 0 w := by
  obtain ⟨p, q, rfl⟩ := h
  refine ⟨p.length, alt π 0 p, alt π (p.length + u.length) q, ?_⟩
  rw [alt_append, alt_append]
  simp [append_assoc]

lemma hasRevTwist_iff_alt (m : ℕ) (w : List α) :
    HasTwist (revTwist π) m w ↔ HasTwist reverse m (alt π 0 w) := by
  constructor
  · rintro ⟨x, hm, hx⟩
    obtain ⟨s, hs⟩ := alt_infix hx
    rw [alt_revTwist hπ] at hs
    exact ⟨alt π s x, by simpa using hm, hs⟩
  · rintro ⟨y, hm, hy⟩
    obtain ⟨s, hs⟩ := alt_infix hy
    rw [alt_alt hπ] at hs
    refine ⟨alt π s y, by simpa using hm, ?_⟩
    have key := alt_revTwist hπ s (alt π s y)
    rw [alt_alt hπ] at key
    have key2 := congrArg (alt π s) key
    rw [alt_alt hπ] at key2
    rw [key2]
    exact hs

end Involution

/-- **Involutions.** If `π ∘ π = id`, then for all `n` and `m` the number of words of length `n`
over `Fin k` avoiding `x · π(xᴿ)` with `|x| ≥ m` equals the number avoiding even palindromes
`x · xᴿ` with `|x| ≥ m`. -/
theorem card_avoid_involution {k : ℕ} {π : Fin k → Fin k} (hπ : ∀ a, π (π a) = a) (n m : ℕ) :
    countAvoid k n (revTwist π) m = countAvoid k n reverse m := by
  unfold countAvoid
  let f : List.Vector (Fin k) n → List.Vector (Fin k) n :=
    fun w => ⟨alt π 0 w.toList, by simp⟩
  have hff : ∀ w, f (f w) = w := by
    intro w
    apply List.Vector.toList_injective
    simp [f, alt_alt hπ]
  apply Finset.card_nbij' f f
  · intro w hw
    simp only [Finset.coe_filter, Finset.mem_univ, true_and, Set.mem_ofPred_eq] at hw ⊢
    rwa [hasRevTwist_iff_alt hπ] at hw
  · intro w hw
    simp only [Finset.coe_filter, Finset.mem_univ, true_and, Set.mem_ofPred_eq] at hw ⊢
    rw [hasRevTwist_iff_alt hπ]
    have : (f w).toList = alt π 0 w.toList := rfl
    rw [this, alt_alt hπ]
    exact hw
  · intro w _; exact hff w
  · intro w _; exact hff w

end CmrLean.TwistedWords
