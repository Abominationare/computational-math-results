/-
AI-generated and AI-verified (machine-checked by Lean 4 + Mathlib).

# Ternary words avoiding `x · π(x)` with `π = (0 1)` are self-avoiding walks on the ladder

Repository result: `words-and-codes/twisted-repeat-words/README.md`, section 2 (OEIS A038577).

Read a word over `{0, 1, 2}` as a walk on the ladder `ℤ × ZMod 2` starting at the origin:
`0` is a step right, `1` a step left, `2` a step to the other row.

`avoid_iff_selfAvoiding` : a word contains no factor `x ++ x.map π` with `x ≠ []`
(where `π` swaps `0` and `1` and fixes `2`) if and only if its walk never revisits a point.

`count_eq` : hence, for every `n`, the number of such words of length `n` equals the number of
`n`-step self-avoiding walks on the ladder (each walk is determined by its step sequence).

Proof outline (the formal proof follows it):
* A factor `x · π(x)` is a closed sub-walk, since `step (π a) = - step a`.
* Conversely take a closed sub-walk of minimal length `L`. Extend its letters periodically
  with period `L`. Then a window of the periodic word has zero displacement exactly when
  its length is a multiple of `L`. If `L ≥ 3` there are no immediate backtracks `01`, `10`,
  `22`, so there is a pattern `0 2 1`; growing it symmetrically to `0ʲ 2 1ʲ` until it stops
  forces the window `2 0ʲ 2 1ʲ` or `0ʲ 2 1ʲ 2`, which is closed, so `L = 2j + 2` and the
  word is `y · π(y)`. The cases `L = 1, 2` are checked directly.
-/
import CmrLean.TwistedWords
import Mathlib.Data.ZMod.Defs
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Algebra.BigOperators.Pi
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.IntervalCases

open Finset CmrLean.TwistedWords

namespace CmrLean.Ladder

/-- Letters as steps on `ℤ × ZMod 2`: `0` right, `1` left, `2` change row. -/
def step : Fin 3 → ℤ × ZMod 2
  | 0 => (1, 0)
  | 1 => (-1, 0)
  | 2 => (0, 1)

/-- The transposition `(0 1)`, fixing `2`. -/
def swap01 : Fin 3 → Fin 3
  | 0 => 1
  | 1 => 0
  | 2 => 2

/-- Position of the walk after the first `i` letters of `w`. -/
def pos (w : List (Fin 3)) (i : ℕ) : ℤ × ZMod 2 := ((w.take i).map step).sum

/-- The walk of `w` is self-avoiding: its `|w| + 1` positions are pairwise distinct. -/
def SelfAvoiding (w : List (Fin 3)) : Prop :=
  ((List.range (w.length + 1)).map (pos w)).Nodup

instance (w : List (Fin 3)) : Decidable (SelfAvoiding w) := by
  unfold SelfAvoiding; infer_instance

/-- The twist `σ(x) = π(x)` with `π = (0 1)`. -/
def ladderTwist (x : List (Fin 3)) : List (Fin 3) := x.map swap01

/-! ### Basic facts -/

lemma step_swap01 (a : Fin 3) : step (swap01 a) = - step a := by
  fin_cases a <;> decide

lemma step_add_eq_zero_iff (a b : Fin 3) : step a + step b = 0 ↔ b = swap01 a := by
  fin_cases a <;> fin_cases b <;> decide

lemma swap01_swap01 (a : Fin 3) : swap01 (swap01 a) = a := by
  fin_cases a <;> rfl

lemma step_ne_zero (a : Fin 3) : step a ≠ 0 := by
  fin_cases a <;> decide

lemma sum_map_ladderTwist (x : List (Fin 3)) :
    ((ladderTwist x).map step).sum = - (x.map step).sum := by
  induction x with
  | nil => simp [ladderTwist]
  | cons a x ih =>
    simp only [ladderTwist, List.map_cons, List.sum_cons] at ih ⊢
    rw [ih, step_swap01, neg_add]

lemma selfAvoiding_iff (w : List (Fin 3)) :
    SelfAvoiding w ↔ ∀ i j, i ≤ w.length → j ≤ w.length → pos w i = pos w j → i = j := by
  rw [SelfAvoiding, List.nodup_map_iff_inj_on List.nodup_range]
  simp only [List.mem_range]
  constructor
  · intro h i j hi hj; exact h i (by omega) j (by omega)
  · intro h i hi j hj; exact h i j (by omega) (by omega)

lemma pos_append_length (p r : List (Fin 3)) (k : ℕ) :
    pos (p ++ r) (p.length + k) = (p.map step).sum + pos r k := by
  rw [pos, List.take_append, List.take_of_length_le (by omega),
    show p.length + k - p.length = k by omega, List.map_append, List.sum_append]
  rfl

/-- Position after one more letter. -/
lemma pos_succ (w : List (Fin 3)) (i : ℕ) (hi : i < w.length) :
    pos w (i + 1) = pos w i + step (w.getD i 0) := by
  rw [pos, pos, List.take_add_one, List.getElem?_eq_getElem hi, Option.toList_some,
    List.map_append, List.sum_append, List.map_singleton, List.sum_singleton,
    ← List.getElem_eq_getD 0]

lemma pos_add (w : List (Fin 3)) (i t : ℕ) (h : i + t ≤ w.length) :
    pos w (i + t) = pos w i + ∑ k ∈ range t, step (w.getD (i + k) 0) := by
  induction t with
  | zero => simp
  | succ t ih =>
    rw [← Nat.add_assoc, pos_succ w (i + t) (by omega), ih (by omega), sum_range_succ, add_assoc]

/-! ### The easy direction: a twisted factor is a closed sub-walk -/

lemma not_selfAvoiding_of_hasTwist {w : List (Fin 3)} (h : HasTwist ladderTwist 1 w) :
    ¬ SelfAvoiding w := by
  obtain ⟨x, hx, p, q, rfl⟩ := h
  rw [selfAvoiding_iff]
  intro hsa
  have e1 : pos (p ++ ((x ++ ladderTwist x) ++ q)) (p.length + 0) =
      pos (p ++ ((x ++ ladderTwist x) ++ q)) (p.length + (x ++ ladderTwist x).length) := by
    rw [pos_append_length, pos_append_length]
    congr 1
    rw [pos, pos, List.take_left, List.map_append, List.sum_append, sum_map_ladderTwist]
    simp
  rw [← List.append_assoc] at e1
  have := hsa _ _ (by simp) (by simp [ladderTwist]) e1
  simp [ladderTwist] at this
  simp [this] at hx

/-! ### The key lemma on minimal closed walks -/

section KeyLemma

variable (f : ℕ → Fin 3) (L : ℕ)

/-- The periodic extension of `f` restricted to `[0, L)`. -/
def U (t : ℤ) : Fin 3 := f (t % L).toNat

/-- Displacement of the window of length `len` starting at `s`. -/
def W (s : ℤ) (len : ℕ) : ℤ × ZMod 2 := ∑ k ∈ range len, step (U f L (s + k))

variable {f L}

lemma U_congr {t t' : ℤ} (h : t % L = t' % L) : U f L t = U f L t' := by
  simp [U, h]

lemma U_add_L (t : ℤ) : U f L (t + L) = U f L t := U_congr (by simp)

lemma U_sub_L (t : ℤ) : U f L (t - L) = U f L t := U_congr (by simp)

lemma U_natCast {k : ℕ} (hk : k < L) : U f L k = f k := by
  simp only [U]
  congr
  rw [Int.emod_eq_of_lt (by omega) (by omega)]
  simp

lemma W_add (s : ℤ) (a b : ℕ) : W f L s (a + b) = W f L s a + W f L (s + a) b := by
  simp only [W, sum_range_add, Nat.cast_add, add_assoc]

lemma W_one (s : ℤ) : W f L s 1 = step (U f L s) := by simp [W]

lemma W_const {s : ℤ} {len : ℕ} {c : Fin 3} (h : ∀ k < len, U f L (s + k) = c) :
    W f L s len = len • step c := by
  rw [W, Finset.sum_congr rfl (g := fun _ => step c), sum_const, card_range]
  intro k hk; rw [h k (by simpa using hk)]

lemma W_L_shift (s : ℤ) : W f L (s + 1) L = W f L s L := by
  have h1 := W_add (f := f) (L := L) s 1 L
  have h2 := W_add (f := f) (L := L) s L 1
  rw [W_one, add_comm 1 L] at h1
  rw [W_one, U_add_L] at h2
  rw [h1] at h2
  have := h2.symm
  rw [add_comm] at this
  push_cast at this
  exact (add_left_cancel this).symm

lemma W_L_eq (s : ℤ) : W f L s L = W f L 0 L := by
  induction s using Int.induction_on with
  | zero => rfl
  | succ i ih => rw [W_L_shift, ih]
  | pred i ih => rw [← ih, ← W_L_shift (-(i : ℤ) - 1)]; ring_nf

lemma W_shift_L (s : ℤ) (len : ℕ) : W f L (s + L) len = W f L s len := by
  simp only [W]
  apply Finset.sum_congr rfl
  intro k _
  rw [show s + L + k = s + k + L by ring, U_add_L]

lemma W_emod (s : ℤ) (len : ℕ) : W f L (s % L) len = W f L s len := by
  simp only [W]
  apply Finset.sum_congr rfl
  intro k _
  congr 1
  apply U_congr
  exact Int.emod_add_emod s L k

lemma W_two (t : ℤ) : W f L t 2 = step (U f L t) + step (U f L (t + 1)) := by
  rw [W, sum_range_succ, sum_range_one]; push_cast; rw [add_zero]

/-- `f` on `[0, L)` is a minimal closed walk: the whole of it is closed, and no window of
smaller positive length inside `[0, L)` is closed. -/
structure Minimal (f : ℕ → Fin 3) (L : ℕ) : Prop where
  pos : 0 < L
  closed : ∑ k ∈ range L, step (f k) = 0
  proper : ∀ s len, 0 < len → len < L → s + len ≤ L → ∑ k ∈ range len, step (f (s + k)) ≠ 0

lemma W_nat_eq {s len : ℕ} (h : s + len ≤ L) :
    W f L s len = ∑ k ∈ range len, step (f (s + k)) := by
  apply sum_congr rfl
  intro k hk
  simp only [mem_range] at hk
  rw [← Nat.cast_add, U_natCast (by omega)]

variable (hM : Minimal f L)
include hM

/-- Every window of length `L` is closed. -/
lemma Z1 (s : ℤ) : W f L s L = 0 := by
  rw [W_L_eq]
  have := W_nat_eq (f := f) (L := L) (s := 0) (len := L) (by omega)
  simp only [Nat.cast_zero, zero_add] at this
  rw [this]
  exact hM.closed

/-- No window of length strictly between `0` and `L` is closed. -/
lemma Z2 (s : ℤ) {len : ℕ} (h0 : 0 < len) (hl : len < L) : W f L s len ≠ 0 := by
  rw [← W_emod]
  have hL : (0 : ℤ) < L := by exact_mod_cast hM.pos
  have hs0 : 0 ≤ s % L := Int.emod_nonneg _ hL.ne'
  have hs1 : s % L < L := Int.emod_lt_of_pos _ hL
  obtain ⟨m, hm⟩ : ∃ m : ℕ, s % L = m := ⟨(s % L).toNat, (Int.toNat_of_nonneg hs0).symm⟩
  rw [hm]
  have hmL : m < L := by omega
  by_cases hc : m + len ≤ L
  · rw [W_nat_eq hc]; exact hM.proper m len h0 hl hc
  · intro hz
    have hsplit := W_add (f := f) (L := L) (m : ℤ) len (L - len)
    rw [Nat.add_sub_cancel' hl.le, Z1 hM, hz, zero_add] at hsplit
    have h2 : W f L ((m : ℤ) + len) (L - len) = W f L ((m + len - L : ℕ) : ℤ) (L - len) := by
      rw [← W_shift_L (f := f) (L := L) ((m + len - L : ℕ) : ℤ)]
      congr 1
      push_cast [show L ≤ m + len by omega]
      ring
    rw [h2, W_nat_eq (by omega)] at hsplit
    exact hM.proper (m + len - L) (L - len) (by omega) (by omega) (by omega) hsplit.symm


/-- No immediate backtrack `01`, `10`, `22` when `L ≥ 3`. -/
lemma no_backtrack (h3 : 3 ≤ L) (t : ℤ) : U f L (t + 1) ≠ swap01 (U f L t) := by
  intro h
  apply Z2 hM t (len := 2) (by norm_num) (by omega)
  rw [W_two, (step_add_eq_zero_iff _ _).2 h]


lemma exists_letter (h3 : 3 ≤ L) (c : Fin 3) (hc : c ≠ 2) : ∃ t : ℤ, U f L t = c := by
  by_contra hno
  push Not at hno
  -- the horizontal displacement of one period is `0`
  have hsum := congrArg Prod.fst (Z1 hM 0)
  simp only [W, zero_add, Prod.fst_sum, Prod.fst_zero] at hsum
  -- all horizontal steps have the sign opposite to that of `c`
  let g : Fin 3 → ℤ := fun a => if c = 0 then (step a).1 else - (step a).1
  have hg : ∀ k ∈ range L, g (U f L k) ≤ 0 := by
    intro k _
    have := hno k
    generalize U f L k = a at this ⊢
    fin_cases c <;> fin_cases a <;> simp_all [g, step]
  have hsum' : ∑ k ∈ range L, g (U f L k) = 0 := by
    by_cases hc0 : c = 0
    · simp only [g, hc0, reduceIte]; exact hsum
    · simp only [g, hc0, reduceIte, sum_neg_distrib, hsum, neg_zero]
  have hall := (Finset.sum_eq_zero_iff_of_nonpos hg).1 hsum'
  have two : ∀ k : ℕ, k < L → U f L k = 2 := by
    intro k hk
    have h1 := hall k (by simpa using hk)
    have h2 := hno k
    generalize U f L k = a at h1 h2 ⊢
    fin_cases c <;> fin_cases a <;> simp_all [g, step]
  have e0 := two 0 (by omega)
  have e1 := two 1 (by omega)
  apply no_backtrack hM h3 0
  push_cast at e0 e1
  rw [zero_add, e0, e1]
  rfl

/-- There is a pattern `0 2 1`. -/
lemma exists_021 (h3 : 3 ≤ L) :
    ∃ q : ℤ, U f L q = 0 ∧ U f L (q + 1) = 2 ∧ U f L (q + 2) = 1 := by
  obtain ⟨t0, ht0⟩ := exists_letter hM h3 0 (by decide)
  obtain ⟨t1, ht1⟩ := exists_letter hM h3 1 (by decide)
  have hL : (0 : ℤ) < L := by exact_mod_cast hM.pos
  have hex : ∃ d : ℕ, U f L (t0 + d) = 1 := by
    refine ⟨((t1 - t0) % L).toNat, ?_⟩
    rw [Int.toNat_of_nonneg (Int.emod_nonneg _ hL.ne'), ← ht1]
    apply U_congr
    rw [Int.add_emod_emod]
    ring_nf
  classical
  obtain ⟨D, hD, hmin⟩ : ∃ D : ℕ, U f L (t0 + D) = 1 ∧ ∀ d < D, U f L (t0 + d) ≠ 1 :=
    ⟨Nat.find hex, Nat.find_spec hex, fun d hd => Nat.find_min hex hd⟩
  have hD0 : D ≠ 0 := by
    rintro rfl; simp [ht0] at hD
  have ha := hmin (D - 1) (by omega)
  have hb := no_backtrack hM h3 (t0 + (D - 1 : ℕ))
  have hcast1 : (t0 + ((D - 1 : ℕ) : ℤ)) + 1 = t0 + D := by push_cast [Nat.one_le_iff_ne_zero.2 hD0]; ring
  rw [hcast1, hD] at hb
  have ha2 : U f L (t0 + (D - 1 : ℕ)) = 2 := by
    generalize U f L (t0 + (D - 1 : ℕ)) = a at ha hb ⊢
    fin_cases a <;> simp_all [swap01]
  have hD1 : D ≠ 1 := by
    rintro rfl; simp [ht0] at ha2
  have hc := hmin (D - 2) (by omega)
  have hd := no_backtrack hM h3 (t0 + (D - 2 : ℕ))
  have hcast2 : (t0 + ((D - 2 : ℕ) : ℤ)) + 1 = t0 + (D - 1 : ℕ) := by
    have : 2 ≤ D := by omega
    push_cast [this, Nat.one_le_iff_ne_zero.2 hD0]; ring
  rw [hcast2, ha2] at hd
  have hc0 : U f L (t0 + (D - 2 : ℕ)) = 0 := by
    generalize U f L (t0 + (D - 2 : ℕ)) = a at hc hd ⊢
    fin_cases a <;> simp_all [swap01]
  refine ⟨t0 + (D - 2 : ℕ), hc0, by rw [hcast2]; exact ha2, ?_⟩
  have : t0 + ((D - 2 : ℕ) : ℤ) + 2 = t0 + D := by
    have : 2 ≤ D := by omega
    push_cast [this]; ring
  rw [this]; exact hD

omit hM in
lemma pattern_A (J : ℕ) : step 2 + (J • step 0 + (step 2 + J • step 1)) = 0 := by
  ext <;> simp [step]; decide

omit hM in
lemma pattern_B (J : ℕ) : J • step 0 + (step 2 + (J • step 1 + step 2)) = 0 := by
  ext <;> simp [step]; decide

/-- The pattern cannot be longer than half the period. -/
lemma half_le (h3 : 3 ≤ L) {q : ℤ} {J : ℕ} (hq1 : U f L (q + 1) = 2)
    (ho : ∀ j < J, U f L (q + 2 + j) = 1) : J + 2 ≤ L := by
  by_contra hcon
  have hW := Z1 hM (q + 1)
  have hsplit := W_add (f := f) (L := L) (q + 1) 1 (L - 1)
  rw [Nat.add_sub_cancel' (by omega : 1 ≤ L), hW, W_one, hq1] at hsplit
  rw [W_const (c := 1) (fun k hk => by
    rw [show q + 1 + ((1 : ℕ) : ℤ) + k = q + 2 + k by push_cast; ring]
    exact ho k (by omega))] at hsplit
  have := congrArg Prod.snd hsplit
  simp [step] at this
  exact absurd this (by decide)

/-- From a closed window of length `2J + 2` with the half-period symmetry on its first half,
the symmetry holds everywhere and `L = 2J + 2`. -/
lemma finish {J : ℕ} {s0 : ℤ} (hbig : J + 2 ≤ L) (hW : W f L s0 (2 * J + 2) = 0)
    (hsym : ∀ i : ℕ, i ≤ J → U f L (s0 + i + (J + 1 : ℕ)) = swap01 (U f L (s0 + i))) :
    L = 2 * J + 2 ∧ ∀ t : ℤ, U f L (t + (J + 1 : ℕ)) = swap01 (U f L t) := by
  have hLeq : L = 2 * J + 2 := by
    rcases lt_trichotomy (2 * J + 2) L with h | h | h
    · exact absurd hW (Z2 hM s0 (by omega) h)
    · exact h.symm
    · have hsplit := W_add (f := f) (L := L) s0 L (2 * J + 2 - L)
      rw [Nat.add_sub_cancel' h.le, hW, Z1 hM, zero_add] at hsplit
      exact absurd hsplit.symm (Z2 hM (s0 + L) (by omega) (by omega))
  refine ⟨hLeq, fun t => ?_⟩
  have hL : (0 : ℤ) < L := by exact_mod_cast hM.pos
  set i := ((t - s0) % L).toNat with hi
  have hi0 : ((i : ℕ) : ℤ) = (t - s0) % L := Int.toNat_of_nonneg (Int.emod_nonneg _ hL.ne')
  have hiL : i < L := by
    have := Int.emod_lt_of_pos (t - s0) hL
    omega
  have ht : t % L = (s0 + i) % L := by
    rw [hi0, Int.add_emod_emod]; ring_nf
  have ht' : (t + (J + 1 : ℕ)) % L = (s0 + i + (J + 1 : ℕ)) % L := by
    rw [Int.add_emod, ht, ← Int.add_emod]
  rw [U_congr ht', U_congr ht]
  by_cases hiJ : i ≤ J
  · exact hsym i hiJ
  · obtain ⟨i', hi'⟩ : ∃ i', i = i' + (J + 1) := ⟨i - (J + 1), by omega⟩
    rw [hi']
    have hs := hsym i' (by omega)
    have e1 : s0 + ((i' + (J + 1) : ℕ) : ℤ) + ((J + 1 : ℕ) : ℤ) = s0 + i' + L := by
      rw [hLeq]; push_cast; ring
    have e2 : s0 + ((i' + (J + 1) : ℕ) : ℤ) = s0 + i' + ((J + 1 : ℕ) : ℤ) := by push_cast; ring
    rw [e1, U_add_L, e2, hs, swap01_swap01]

/-- **Shape of a minimal closed walk with `L ≥ 3`.** -/
lemma main_shape (h3 : 3 ≤ L) :
    ∃ J : ℕ, L = 2 * J + 2 ∧ ∀ t : ℤ, U f L (t + (J + 1 : ℕ)) = swap01 (U f L t) := by
  obtain ⟨q, hq0, hq1, hq2⟩ := exists_021 hM h3
  have hLpos := hM.pos
  have hex : ∃ j : ℕ, ¬ (U f L (q - j) = 0 ∧ U f L (q + 2 + j) = 1) := by
    by_contra hall
    push Not at hall
    have hW := Z1 hM (q - L + 1)
    rw [W_const (c := 0) (fun k hk => by
      rw [show q - L + 1 + k = q - ((L - 1 - k : ℕ) : ℤ) by omega]
      exact (hall (L - 1 - k)).1)] at hW
    have := congrArg Prod.fst hW
    simp [step] at this
    omega
  classical
  obtain ⟨J, hJ, hJmin⟩ : ∃ J : ℕ, ¬ (U f L (q - J) = 0 ∧ U f L (q + 2 + J) = 1) ∧
      ∀ j < J, (U f L (q - j) = 0 ∧ U f L (q + 2 + j) = 1) :=
    ⟨Nat.find hex, Nat.find_spec hex, fun j hj => not_not.1 (Nat.find_min hex hj)⟩
  have hz : ∀ j < J, U f L (q - j) = 0 := fun j hj => (hJmin j hj).1
  have ho : ∀ j < J, U f L (q + 2 + j) = 1 := fun j hj => (hJmin j hj).2
  have hJ0 : J ≠ 0 := by
    rintro rfl; apply hJ; simpa using ⟨hq0, hq2⟩
  have hbig := half_le hM h3 hq1 ho
  -- the letter before the zeros
  have hprev : U f L (q - J + 1) = 0 := by
    rw [show q - J + 1 = q - ((J - 1 : ℕ) : ℤ) by omega]; exact hz _ (by omega)
  have hnext : U f L (q + 1 + J) = 1 := by
    rw [show q + 1 + J = q + 2 + ((J - 1 : ℕ) : ℤ) by omega]; exact ho _ (by omega)
  have hcases : ∀ a : Fin 3, a = 0 ∨ a = 1 ∨ a = 2 := by decide
  rcases hcases (U f L (q - J)) with hc | hc | hc
  · -- the zeros extend by one; then the ones must stop at a `2`
    have he : U f L (q + 2 + J) ≠ 1 := fun h => hJ ⟨hc, h⟩
    rcases hcases (U f L (q + 2 + J)) with he' | he' | he'
    · exfalso
      apply no_backtrack hM h3 (q + 1 + J)
      rw [show q + 1 + J + 1 = q + 2 + J by ring, he', hnext]; rfl
    · exact absurd he' he
    · -- window `0ʲ 2 1ʲ 2` starting at `q - J + 1`
      refine ⟨J, finish hM hbig (s0 := q - J + 1) ?_ ?_⟩
      · rw [show 2 * J + 2 = J + (1 + (J + 1)) by ring, W_add, W_add, W_add]
        have hw4 : W f L (q - J + 1 + (J : ℕ) + (1 : ℕ) + (J : ℕ)) 1 = step 2 := by
          rw [W_one, show q - J + 1 + ((J : ℕ) : ℤ) + ((1 : ℕ) : ℤ) + ((J : ℕ) : ℤ) = q + 2 + J
            by push_cast; ring, he']
        have hw3 : W f L (q - J + 1 + (J : ℕ) + (1 : ℕ)) J = J • step 1 :=
          W_const (fun k hk => by
            rw [show q - J + 1 + ((J : ℕ) : ℤ) + ((1 : ℕ) : ℤ) + k = q + 2 + k by push_cast; ring]
            exact ho k hk)
        have hw2 : W f L (q - J + 1 + (J : ℕ)) 1 = step 2 := by
          rw [W_one, show q - J + 1 + ((J : ℕ) : ℤ) = q + 1 by ring, hq1]
        have hw1 : W f L (q - J + 1) J = J • step 0 :=
          W_const (fun k hk => by
            rw [show q - J + 1 + k = q - ((J - 1 - k : ℕ) : ℤ) by omega]
            exact hz _ (by omega))
        rw [hw1, hw2, hw3, hw4]
        exact pattern_B J
      · intro i hi
        rcases Nat.lt_or_eq_of_le hi with hi | hi
        · have e1 : U f L (q - J + 1 + i) = 0 := by
            rw [show q - J + 1 + i = q - ((J - 1 - i : ℕ) : ℤ) by omega]; exact hz _ (by omega)
          have e2 : U f L (q - J + 1 + i + (J + 1 : ℕ)) = 1 := by
            rw [show q - J + 1 + i + ((J + 1 : ℕ) : ℤ) = q + 2 + i by push_cast; ring]
            exact ho _ hi
          rw [e1, e2]; rfl
        · have e1 : U f L (q - J + 1 + i) = 2 := by
            rw [show q - J + 1 + i = q + 1 by rw [hi]; ring]; exact hq1
          have e2 : U f L (q - J + 1 + i + (J + 1 : ℕ)) = 2 := by
            rw [show q - J + 1 + i + ((J + 1 : ℕ) : ℤ) = q + 2 + J by rw [hi]; push_cast; ring]
            exact he'
          rw [e1, e2]; rfl
  · exfalso
    apply no_backtrack hM h3 (q - J)
    rw [hprev, hc]; rfl
  · -- window `2 0ʲ 2 1ʲ` starting at `q - J`
    refine ⟨J, finish hM hbig (s0 := q - J) ?_ ?_⟩
    · rw [show 2 * J + 2 = 1 + (J + (1 + J)) by ring, W_add, W_add, W_add]
      have hw4 : W f L (q - J + (1 : ℕ) + (J : ℕ) + (1 : ℕ)) J = J • step 1 :=
        W_const (fun k hk => by
          rw [show q - J + ((1 : ℕ) : ℤ) + ((J : ℕ) : ℤ) + ((1 : ℕ) : ℤ) + k = q + 2 + k by
            push_cast; ring]
          exact ho k hk)
      have hw3 : W f L (q - J + (1 : ℕ) + (J : ℕ)) 1 = step 2 := by
        rw [W_one, show q - J + ((1 : ℕ) : ℤ) + ((J : ℕ) : ℤ) = q + 1 by push_cast; ring, hq1]
      have hw2 : W f L (q - J + (1 : ℕ)) J = J • step 0 :=
        W_const (fun k hk => by
          rw [show q - J + ((1 : ℕ) : ℤ) + k = q - ((J - 1 - k : ℕ) : ℤ) by omega]
          exact hz _ (by omega))
      have hw1 : W f L (q - J) 1 = step 2 := by rw [W_one, hc]
      rw [hw1, hw2, hw3, hw4]
      exact pattern_A J
    · intro i hi
      rcases Nat.eq_zero_or_pos i with hi0 | hi0
      · have e1 : U f L (q - J + i) = 2 := by rw [hi0]; simpa using hc
        have e2 : U f L (q - J + i + (J + 1 : ℕ)) = 2 := by
          rw [show q - J + i + ((J + 1 : ℕ) : ℤ) = q + 1 by rw [hi0]; push_cast; ring]
          exact hq1
        rw [e1, e2]; rfl
      · have e1 : U f L (q - J + i) = 0 := by
          rw [show q - J + i = q - ((J - i : ℕ) : ℤ) by omega]; exact hz _ (by omega)
        have e2 : U f L (q - J + i + (J + 1 : ℕ)) = 1 := by
          rw [show q - J + i + ((J + 1 : ℕ) : ℤ) = q + 2 + ((i - 1 : ℕ) : ℤ) by omega]
          exact ho _ (by omega)
        rw [e1, e2]; rfl

/-- **Key lemma.** A minimal closed walk is `y · π(y)`. -/
theorem key : ∃ h : ℕ, 0 < h ∧ L = 2 * h ∧ ∀ k < h, f (k + h) = swap01 (f k) := by
  have hLpos := hM.pos
  rcases (by omega : L = 1 ∨ L = 2 ∨ 3 ≤ L) with h1 | h2 | h3
  · exfalso
    have := Z1 hM 0
    subst h1
    rw [W_one] at this
    exact step_ne_zero _ this
  · refine ⟨1, by norm_num, h2, fun k hk => ?_⟩
    have hk0 : k = 0 := by omega
    subst hk0
    have := Z1 hM 0
    rw [h2] at this
    subst h2
    rw [W_two, zero_add] at this
    have e0 := U_natCast (f := f) (L := 2) (k := 0) (by norm_num)
    have e1 := U_natCast (f := f) (L := 2) (k := 1) (by norm_num)
    push_cast at e0 e1
    rw [e0, e1] at this
    simpa using (step_add_eq_zero_iff _ _).1 this
  · obtain ⟨J, hJ, hsym⟩ := main_shape hM h3
    refine ⟨J + 1, by omega, by omega, fun k hk => ?_⟩
    have := hsym k
    rw [U_natCast (by omega), ← Nat.cast_add, U_natCast (by omega)] at this
    exact this

end KeyLemma

/-! ### The hard direction and the main theorem -/

lemma hasTwist_of_not_selfAvoiding {w : List (Fin 3)} (h : ¬ SelfAvoiding w) :
    HasTwist ladderTwist 1 w := by
  rw [selfAvoiding_iff] at h
  push Not at h
  obtain ⟨i, j, hi, hj, hpos, hne⟩ := h
  have hex : ∃ d, 0 < d ∧ ∃ i, i + d ≤ w.length ∧ pos w i = pos w (i + d) := by
    rcases lt_or_gt_of_ne hne with h | h
    · exact ⟨j - i, by omega, i, by omega, by rw [Nat.add_sub_cancel' h.le]; exact hpos⟩
    · exact ⟨i - j, by omega, j, by omega, by rw [Nat.add_sub_cancel' h.le]; exact hpos.symm⟩
  classical
  obtain ⟨L, ⟨hL0, i0, hi0, hp0⟩, hmin⟩ : ∃ L, (0 < L ∧ ∃ i, i + L ≤ w.length ∧
      pos w i = pos w (i + L)) ∧ ∀ d < L, ¬ (0 < d ∧ ∃ i, i + d ≤ w.length ∧
      pos w i = pos w (i + d)) :=
    ⟨Nat.find hex, Nat.find_spec hex, fun d hd => Nat.find_min hex hd⟩
  let f : ℕ → Fin 3 := fun k => w.getD (i0 + k) 0
  have hM : Minimal f L :=
    { pos := hL0
      closed := by
        have := pos_add w i0 L hi0
        rw [← hp0] at this
        simpa [f] using this.symm
      proper := by
        intro s len h0 hl hsl hz
        apply hmin len hl ⟨h0, i0 + s, by omega, ?_⟩
        rw [pos_add w (i0 + s) len (by omega)]
        have : ∑ k ∈ range len, step (w.getD (i0 + s + k) 0) = 0 := by
          simpa [f, Nat.add_assoc] using hz
        rw [this, add_zero] }
  obtain ⟨h, hh0, hLh, hsym⟩ := key hM
  refine ⟨(w.drop i0).take h, by simp; omega, ?_⟩
  have heq : (w.drop i0).take h ++ ladderTwist ((w.drop i0).take h) = (w.drop i0).take L := by
    apply List.ext_getElem
    · simp [ladderTwist]; omega
    intro k hk1 hk2
    simp only [List.length_append, List.length_take, List.length_drop, ladderTwist,
      List.length_map] at hk1
    by_cases hkh : k < h
    · rw [List.getElem_append_left (by simp; omega)]
      simp
    · rw [List.getElem_append_right (by simp; omega)]
      have hgetD : ∀ j (hj : j < w.length), w.getD j 0 = w[j] := fun j hj =>
        (List.getElem_eq_getD (h := hj) 0).symm
      have := hsym (k - h) (by omega)
      simp only [f, Nat.sub_add_cancel (not_lt.1 hkh)] at this
      rw [hgetD _ (by omega), hgetD _ (by omega)] at this
      have hmh : min h (w.length - i0) = h := by omega
      simp only [List.length_take, List.length_drop, hmh, ladderTwist, List.getElem_map,
        List.getElem_take, List.getElem_drop]
      rw [this]
  rw [heq]
  exact (List.take_prefix _ _).isInfix.trans (List.drop_suffix _ _).isInfix

/-- **Main theorem.** A word over `{0, 1, 2}` avoids every factor `x · π(x)` with `x ≠ []`
(`π` swapping `0` and `1`) if and only if its walk on the ladder is self-avoiding. -/
theorem avoid_iff_selfAvoiding (w : List (Fin 3)) :
    ¬ HasTwist ladderTwist 1 w ↔ SelfAvoiding w := by
  constructor
  · intro h; by_contra h'; exact h (hasTwist_of_not_selfAvoiding h')
  · intro h h'; exact not_selfAvoiding_of_hasTwist h' h

/-- Number of `n`-step self-avoiding walks on the ladder, counted by step sequences. -/
def countSAW (n : ℕ) : ℕ :=
  (Finset.univ.filter fun w : List.Vector (Fin 3) n => SelfAvoiding w.toList).card

/-- **Counting form.** For every `n`, the number of words of length `n` over `{0, 1, 2}` that
avoid `x · π(x)` (`x ≠ []`) equals the number of `n`-step self-avoiding walks on the ladder. -/
theorem count_eq (n : ℕ) : countAvoid 3 n ladderTwist 1 = countSAW n := by
  unfold countAvoid countSAW
  congr 1
  ext w
  simp [avoid_iff_selfAvoiding]

end CmrLean.Ladder
