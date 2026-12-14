/-
AI-generated and AI-verified (machine-checked by Lean 4 + Mathlib).

Dicyclic groups Dic₄ₘ, m odd, are DR-sequenceable.

Source: group-sequencings/javaheri-dicyclic-dr/README.md (Steps 1–4), together with
Lemma 3.5 and Corollary 3.6 of M. Javaheri, arXiv:2511.19285 v2. Both the paper's lemmas
and the repository construction are formalised here; nothing is assumed.

Conventions. Mathlib's `QuaternionGroup m` is the dicyclic group of order 4m, with elements
`a i` and `xa i` (i : ZMod (2m)) and
  a i * a j = a (i + j),  a i * xa j = xa (j - i),  xa i * a j = xa (i + j),
  xa i * xa j = a (m + j - i).
So `a 1` and `xa 0` satisfy a²ᵐ = 1, (xa 0)² = aᵐ, (xa 0)⁻¹ (a 1) (xa 0) = (a 1)⁻¹.
Mathlib's `DihedralGroup m` has elements `r i`, `sr i` (i : ZMod m); the repository README's
(x, 0) is `r x` and its (x, 1) is `sr (-x)`.
-/
import Mathlib.GroupTheory.SpecificGroups.Quaternion
import Mathlib.GroupTheory.SpecificGroups.Dihedral
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination

namespace CmrLean.Dicyclic

/-! ## Definitions (Javaheri, Definition 1.1) -/

section Defs
variable {G : Type*} [Group G]

/-- The consecutive (linear) quotients x₁⁻¹x₂, x₂⁻¹x₃, … of a list. -/
def quotients : List G → List G
  | x :: y :: l => (x⁻¹ * y) :: quotients (y :: l)
  | _ => []

/-- `l ∈ P_k(G ∖ {1})`: every element other than 1 occurs exactly `k` times and 1 does not occur. -/
def EachNonOneTimes [DecidableEq G] (k : ℕ) (l : List G) : Prop :=
  ∀ x : G, l.count x = if x = 1 then 0 else k

/-- Definition 1.1 (ii) of the paper, doubly R-sequencing: `g ∈ P₂(G ∖ {1})` and its cyclic
quotients g_L⁻¹g₁, g₁⁻¹g₂, …, g_{L-1}⁻¹g_L (the consecutive quotients of g₁, …, g_L, g₁)
are in `P₂(G ∖ {1})` too. -/
def IsDRSequencing [DecidableEq G] (g : List G) : Prop :=
  EachNonOneTimes 2 g ∧ EachNonOneTimes 2 (quotients (g ++ g.take 1))

/-- `G` is DR-sequenceable (doubly R-sequenceable). -/
def DRSequenceable (G : Type*) [Group G] [DecidableEq G] : Prop :=
  ∃ g : List G, IsDRSequencing g

/-- `b = [b₀, …, b_{N-1}]` are the partial products of a sequencing (Definition 1.1 (i)):
b₀ = 1, every element of G occurs exactly once in b, and the quotients b_{i-1}⁻¹ b_i
(i = 1, …, N-1) are the elements of G ∖ {1}, each once. -/
def IsSequencingProducts [DecidableEq G] (b : List G) : Prop :=
  b.head? = some 1 ∧ (∀ x : G, b.count x = 1) ∧ EachNonOneTimes 1 (quotients b)

end Defs

/-! ## General lemmas on quotients -/

section General
variable {G : Type*} [Group G]

@[simp] theorem quotients_nil : quotients ([] : List G) = [] := rfl
@[simp] theorem quotients_single (x : G) : quotients [x] = [] := rfl
@[simp] theorem quotients_cons_cons (x y : G) (l : List G) :
    quotients (x :: y :: l) = (x⁻¹ * y) :: quotients (y :: l) := rfl

theorem quotients_append : ∀ (l₁ : List G) (x y : G) (l₂ : List G),
    quotients (l₁ ++ x :: y :: l₂) = quotients (l₁ ++ [x]) ++ (x⁻¹ * y) :: quotients (y :: l₂)
  | [], x, y, l₂ => by simp
  | [c], x, y, l₂ => by simp
  | c :: d :: l, x, y, l₂ => by
      have ih := quotients_append (d :: l) x y l₂
      simp only [List.cons_append] at ih ⊢
      rw [quotients_cons_cons, ih, quotients_cons_cons, List.cons_append]

theorem quotients_map {H : Type*} [Group H] (f : G →* H) :
    ∀ l : List G, quotients (l.map f) = (quotients l).map f
  | [] => rfl
  | [_] => rfl
  | x :: y :: l => by
      have ih := quotients_map f (y :: l)
      simp only [List.map_cons] at ih ⊢
      rw [quotients_cons_cons, quotients_cons_cons, ih, List.map_cons, map_mul, map_inv]

theorem quotients_map_mul_left (z : G) :
    ∀ l : List G, quotients (l.map (z * ·)) = quotients l
  | [] => rfl
  | [_] => rfl
  | x :: y :: l => by
      have ih := quotients_map_mul_left z (y :: l)
      simp only [List.map_cons] at ih ⊢
      rw [quotients_cons_cons, quotients_cons_cons, ih]
      congr 1
      group

theorem quotients_reverse : ∀ l : List G, quotients l.reverse = ((quotients l).map (·⁻¹)).reverse
  | [] => rfl
  | [_] => rfl
  | x :: y :: l => by
      have ih := quotients_reverse (y :: l)
      have h : (x :: y :: l).reverse = l.reverse ++ y :: x :: [] := by simp
      rw [h, quotients_append, ← List.reverse_cons, ih]
      simp

/-- The quotients of the partial products x, x c₁, x c₁ c₂, … are c₁, c₂, …. -/
theorem quotients_scanl : ∀ (x : G) (l : List G), quotients (l.scanl (· * ·) x) = l
  | _, [] => rfl
  | x, c :: l => by
      have ih := quotients_scanl (x * c) l
      cases l with
      | nil => simp
      | cons d l => simp only [List.scanl_cons] at ih ⊢; simpa using ih

/-- A list is the partial products of its own quotients, started at its head. -/
theorem scanl_quotients' : ∀ (x : G) (l : List G), (quotients (x :: l)).scanl (· * ·) x = x :: l
  | _, [] => rfl
  | x, y :: l => by
      have ih := scanl_quotients' y l
      simp only [quotients_cons_cons, List.scanl_cons, List.singleton_append, mul_inv_cancel_left]
      simpa using ih

theorem map_scanl {H : Type*} [Group H] (f : G →* H) :
    ∀ (x : G) (l : List G), (l.scanl (· * ·) x).map f = (l.map f).scanl (· * ·) (f x)
  | _, [] => rfl
  | x, c :: l => by
      have ih := map_scanl f (x * c) l
      simp only [List.scanl_cons, List.map_cons, List.map_append, List.singleton_append,
        map_mul] at ih ⊢
      rw [ih]

theorem quotients_range_map (f : ℕ → G) :
    ∀ n : ℕ, quotients ((List.range (n + 1)).map f) = (List.range n).map (fun j => (f j)⁻¹ * f (j + 1))
  | 0 => rfl
  | n + 1 => by
      have ih := quotients_range_map (fun j => f (j + 1)) n
      rw [List.range_succ_eq_map, List.map_cons, List.map_map, List.range_succ_eq_map,
        List.map_cons, List.map_cons, List.map_map]
      rw [List.range_succ_eq_map, List.map_cons, List.map_map] at ih
      simp only [Function.comp_def] at ih ⊢
      rw [quotients_cons_cons, ih]
      simp [List.map_map, Function.comp_def]

theorem count_map_equiv [DecidableEq G] (φ : G ≃* G) (l : List G) (x : G) :
    (l.map φ).count x = l.count (φ.symm x) := by
  conv_lhs => rw [show x = φ (φ.symm x) by simp]
  exact List.count_map_of_injective l φ φ.injective _

theorem eachNonOneTimes_double [DecidableEq G] (φ : G ≃* G) (l : List G) (h : EachNonOneTimes 1 l) :
    EachNonOneTimes 2 (l ++ l.map φ) := by
  intro x
  rw [List.count_append, count_map_equiv, h, h]
  by_cases hx : x = 1 <;> simp [hx]

theorem EachNonOneTimes.perm {k : ℕ} {l l' : List G} [DecidableEq G] (hp : l.Perm l') (h : EachNonOneTimes k l) :
    EachNonOneTimes k l' := fun x => by rw [← hp.count_eq]; exact h x

/-! ## Lemma 3.5 (doubling) -/

/-- **Lemma 3.5 of arXiv:2511.19285 v2.** If b₀ = 1, b₁, …, b_{N-1} are the partial products
of a sequencing of G and φ is an automorphism with φ(b₁) = b_{N-1} b₁ and
φ(b_{N-1} b₁) = b₁, then b₁, …, b_{N-1}, φ(b₁), …, φ(b_{N-1}) is a DR-sequencing. -/
theorem doubling [DecidableEq G] (b : List G) (hb : IsSequencingProducts b) (φ : G ≃* G) (b₁ bₗ : G)
    (h₁ : b[1]? = some b₁) (hl : b.getLast? = some bₗ)
    (hφ₁ : φ b₁ = bₗ * b₁) (hφ₂ : φ (bₗ * b₁) = b₁) :
    IsDRSequencing (b.tail ++ b.tail.map φ) := by
  obtain ⟨hhead, hcount, hq⟩ := hb
  -- b = 1 :: b₁ :: r
  obtain ⟨r, rfl⟩ : ∃ r, b = 1 :: b₁ :: r := by
    rcases b with _ | ⟨b0, _ | ⟨c, r⟩⟩
    · simp at h₁
    · simp at h₁
    · simp at hhead h₁; subst hhead; subst h₁; exact ⟨r, rfl⟩
  simp only [List.tail_cons]
  have hl' : (b₁ :: r).getLast? = some bₗ := by
    simpa [List.getLast?_cons_cons] using hl
  obtain ⟨S, hS⟩ := List.getLast?_eq_some_iff.mp hl'
  have hT : EachNonOneTimes 1 (b₁ :: r) := by
    intro x
    have := hcount x
    rw [List.count_cons] at this
    by_cases hx : x = 1
    · subst hx; simp at this; simp [this]
    · simp [Ne.symm hx] at this; simp [hx, this]
  refine ⟨eachNonOneTimes_double φ _ hT, ?_⟩
  have htake : ((b₁ :: r) ++ (b₁ :: r).map φ).take 1 = [b₁] := by simp
  rw [htake]
  have hqb : quotients (1 :: b₁ :: r) = b₁ :: quotients (b₁ :: r) := by simp
  rw [hqb] at hq
  have e1 : (b₁ :: r) ++ (b₁ :: r).map φ ++ [b₁] = S ++ bₗ :: φ b₁ :: ((r.map φ) ++ [b₁]) := by
    calc (b₁ :: r) ++ (b₁ :: r).map φ ++ [b₁] = (S ++ [bₗ]) ++ (φ b₁ :: r.map φ) ++ [b₁] := by
          rw [← hS]; rfl
      _ = _ := by simp
  have hTφ : (φ b₁ :: r.map φ) = S.map φ ++ [φ bₗ] := by
    have := congrArg (List.map φ) hS
    simpa using this
  have e2 : φ b₁ :: ((r.map φ) ++ [b₁]) = S.map φ ++ φ bₗ :: b₁ :: [] := by
    rw [← List.cons_append, hTφ]; simp
  have hqT : quotients (S ++ [bₗ]) = quotients (b₁ :: r) := by rw [hS]
  have hqTφ : quotients (S.map φ ++ [φ bₗ]) = (quotients (b₁ :: r)).map φ := by
    rw [← hTφ, show φ b₁ :: r.map φ = (b₁ :: r).map φ by simp]
    exact quotients_map φ.toMonoidHom _
  rw [e1, quotients_append, e2, quotients_append, hqT, hqTφ]
  have j1 : bₗ⁻¹ * φ b₁ = b₁ := by rw [hφ₁]; group
  have j2 : (φ bₗ)⁻¹ * b₁ = φ b₁ := by
    conv_lhs => rw [← hφ₂]
    rw [map_mul]; group
  rw [j1, j2]
  apply EachNonOneTimes.perm _ (eachNonOneTimes_double φ _ hq)
  simp only [quotients_single, List.map_cons, List.cons_append, List.singleton_append]
  -- (b₁ :: q) ++ (φ b₁ :: q.map φ)  ~  q ++ b₁ :: (q.map φ ++ [φ b₁])
  have : (quotients (b₁ :: r) ++ b₁ :: ((quotients (b₁ :: r)).map φ ++ [φ b₁])) =
      (quotients (b₁ :: r) ++ [b₁]) ++ ((quotients (b₁ :: r)).map φ ++ [φ b₁]) := by simp
  rw [this]
  exact (List.perm_append_singleton _ _).symm.append (List.perm_append_singleton _ _).symm

/-! ## Corollary 3.6 -/

/-- The automorphism φ(x) = x z^{χ(x)} of Corollary 3.6, with χ written as a homomorphism to
ℤˣ = {±1} (χ(x) = 0 in ℤ/2 is χ x = 1 here). -/
def flipBy (z : G) (hz : ∀ g, g * z = z * g) (hz2 : z * z = 1) (χ : G →* ℤˣ) (hχz : χ z = 1) :
    G ≃* G where
  toFun x := if χ x = 1 then x else x * z
  invFun x := if χ x = 1 then x else x * z
  left_inv x := by
    rcases Int.units_eq_one_or (χ x) with h | h
    · simp [h]
    · simp [h, map_mul, hχz, mul_assoc, hz2]
  right_inv x := by
    rcases Int.units_eq_one_or (χ x) with h | h
    · simp [h]
    · simp [h, map_mul, hχz, mul_assoc, hz2]
  map_mul' x y := by
    rcases Int.units_eq_one_or (χ x) with h | h <;>
    rcases Int.units_eq_one_or (χ y) with h' | h' <;>
      simp [h, h', map_mul, mul_assoc]
    all_goals first | exact hz y | rw [← mul_assoc, ← hz y, mul_assoc, hz2, mul_one]

/-- **Corollary 3.6 of arXiv:2511.19285 v2.** Let z be a central element with z² = 1 and
χ : G → {±1} a homomorphism with χ(z) = 1. If G has a sequencing whose partial products
b₀ = 1, b₁, …, b_{N-1} satisfy b_{N-1} = z and χ(b₁) ≠ 1, then G is DR-sequenceable. -/
theorem drSequenceable_of_sequencing [DecidableEq G] (z : G) (hz : ∀ g, g * z = z * g) (hz2 : z * z = 1)
    (χ : G →* ℤˣ) (hχz : χ z = 1) (b : List G) (hb : IsSequencingProducts b) (b₁ : G)
    (h₁ : b[1]? = some b₁) (hl : b.getLast? = some z) (hχ₁ : χ b₁ ≠ 1) :
    DRSequenceable G := by
  refine ⟨_, doubling b hb (flipBy z hz hz2 χ hχz) b₁ z h₁ hl ?_ ?_⟩
  · simp [flipBy, hχ₁, hz]
  · have : χ (z * b₁) ≠ 1 := by simpa [map_mul, hχz] using hχ₁
    simp only [flipBy, MulEquiv.coe_mk, Equiv.coe_fn_mk, this, ↓reduceIte]
    rw [← hz, mul_assoc, hz2, mul_one]

end General

/-! ## Integer facts -/

theorem dvd_cases {n : ℕ} {e : ℤ} (h : (n : ℤ) ∣ e) (h1 : -(4 * n : ℤ) < e) (h2 : e < 4 * n) :
    e = -3 * n ∨ e = -2 * n ∨ e = -n ∨ e = 0 ∨ e = n ∨ e = 2 * n ∨ e = 3 * n := by
  obtain ⟨q, rfl⟩ := h
  have hn : (0 : ℤ) < n := by
    rcases (Nat.cast_nonneg n : (0 : ℤ) ≤ n).lt_or_eq with h | h
    · exact h
    · rw [← h] at h1 h2; simp at h1
  have hq1 : -4 < q := by nlinarith
  have hq2 : q < 4 := by nlinarith
  interval_cases q <;> omega

/-! ## The construction for Dic₄ₘ -/

section Construction
open DihedralGroup QuaternionGroup

variable (m : ℕ)

/-- Exponent of the j-th term tⱼ of the walk in D_{2m} (Step 1), with j = 4u + s. -/
def walkExp (j : ℕ) : ℤ :=
  if j % 4 = 0 then -((j / 4 : ℕ) : ℤ)
  else if j % 4 = 1 then 2 * ((j / 4 : ℕ) : ℤ)
  else if j % 4 = 2 then -2 * ((j / 4 : ℕ) : ℤ) - 2
  else ((j / 4 : ℕ) : ℤ) + 1

/-- Step 1: t_{4u} = r(-u), t_{4u+1} = sr(2u), t_{4u+2} = sr(-2u-2), t_{4u+3} = r(u+1)
(in the README's notation (-u,0), (-2u,1), (2u+2,1), (u+1,0)). -/
def walk (j : ℕ) : DihedralGroup m :=
  if j % 4 = 1 ∨ j % 4 = 2 then sr (walkExp j : ZMod m) else r (walkExp j : ZMod m)

/-- Exponent of the j-th lifted quotient c_{j+1} in Dic₄ₘ (Step 2). -/
def stepExp (j : ℕ) : ℤ :=
  if j % 4 = 0 then ((j / 4 : ℕ) : ℤ)
  else if j % 4 = 1 then (m : ℤ) - 4 * ((j / 4 : ℕ) : ℤ) - 2
  else if j % 4 = 2 then -((j / 4 : ℕ) : ℤ) - 1
  else -2 * ((j / 4 : ℕ) : ℤ) - 2

/-- Step 2: the lifted quotients. Reflection quotients lift to `xa _`; the F → F quotient
r(-(4u+2)) lifts to the odd exponent m - (4u+2); the R → R quotient r(-2(u+1)) lifts to the
even exponent -2(u+1). -/
def step (j : ℕ) : QuaternionGroup m :=
  if j % 4 = 0 ∨ j % 4 = 2 then xa (stepExp m j : ZMod (2 * m)) else a (stepExp m j : ZMod (2 * m))

/-- The central involution z = aᵐ. -/
def zDic : QuaternionGroup m := a ((m : ℤ) : ZMod (2 * m))

/-- The quotient map Dic₄ₘ → Dic₄ₘ/⟨z⟩ = D_{2m}. -/
def proj : QuaternionGroup m →* DihedralGroup m where
  toFun
    | a i => r (ZMod.castHom (dvd_mul_left m 2) (ZMod m) i)
    | xa i => sr (ZMod.castHom (dvd_mul_left m 2) (ZMod m) i)
  map_one' := by
    show r (ZMod.castHom (dvd_mul_left m 2) (ZMod m) 0) = r 0
    rw [map_zero]
  map_mul' := by
    rintro (i | i) (j | j) <;>
      simp only [a_mul_a, a_mul_xa, xa_mul_a, xa_mul_xa, r_mul_r, r_mul_sr, sr_mul_r, sr_mul_sr,
        map_add, map_sub, map_natCast, ZMod.natCast_self, zero_add]

/-- χ(aⁱ) = 1, χ(xa i) = -1 (the paper's χ(a) = 0, χ(b) = 1, written in {±1}). -/
def chi : QuaternionGroup m →* ℤˣ where
  toFun
    | a _ => 1
    | xa _ => -1
  map_one' := rfl
  map_mul' := by
    rintro (i | i) (j | j) <;> simp only [a_mul_a, a_mul_xa, xa_mul_a, xa_mul_xa] <;> decide

/-- The lifted quotients c₁, …, c_{2m-1}. -/
def stepList : List (QuaternionGroup m) := (List.range (2 * m - 1)).map (step m)

/-- β₀ = 1, β₁, …, β_{2m-1}: partial products of the cⱼ. -/
def beta : List (QuaternionGroup m) := (stepList m).scanl (· * ·) 1

/-- Step 3: the partial products b₀, …, b_{4m-1} = β₀, …, β_{2m-1}, zβ_{2m-1}, …, zβ₀. -/
def seqProducts : List (QuaternionGroup m) := beta m ++ ((beta m).map (zDic m * ·)).reverse

variable {m}

@[simp] theorem cast_ofNat_two_mul (k : ℕ) [k.AtLeastTwo] :
    (ZMod.cast (OfNat.ofNat k : ZMod (2 * m)) : ZMod m) = (OfNat.ofNat k : ZMod m) := by
  have := ZMod.cast_natCast (R := ZMod m) (dvd_mul_left m 2) (OfNat.ofNat k)
  simpa only [Nat.cast_ofNat] using this

theorem proj_a_int (e : ℤ) : proj m (a (e : ZMod (2 * m))) = r (e : ZMod m) := by
  show r (ZMod.castHom _ _ _) = _
  rw [map_intCast]

theorem proj_xa_int (e : ℤ) : proj m (xa (e : ZMod (2 * m))) = sr (e : ZMod m) := by
  show sr (ZMod.castHom _ _ _) = _
  rw [map_intCast]

theorem proj_step (j : ℕ) : proj m (step m j) = (walk m j)⁻¹ * walk m (j + 1) := by
  rcases (by omega : j % 4 = 0 ∨ j % 4 = 1 ∨ j % 4 = 2 ∨ j % 4 = 3) with h | h | h | h
  · have h1 : (j + 1) % 4 = 1 := by omega
    have h2 : (j + 1) / 4 = j / 4 := by omega
    simp only [step, walk, stepExp, walkExp, h, h1, h2, Nat.reduceEqDiff, true_or, or_true,
      false_or, or_false, ↓reduceIte]
    simp only [proj_a_int, proj_xa_int]
    simp [inv_r, r_mul_sr]
    push_cast
    ring
  · have h1 : (j + 1) % 4 = 2 := by omega
    have h2 : (j + 1) / 4 = j / 4 := by omega
    simp only [step, walk, stepExp, walkExp, h, h1, h2, Nat.reduceEqDiff, true_or, or_true,
      false_or, or_false, ↓reduceIte]
    simp only [proj_a_int, proj_xa_int]
    simp [inv_r, sr_mul_sr]
    push_cast
    ring
  · have h1 : (j + 1) % 4 = 3 := by omega
    have h2 : (j + 1) / 4 = j / 4 := by omega
    simp only [step, walk, stepExp, walkExp, h, h1, h2, Nat.reduceEqDiff, true_or, or_true,
      false_or, or_false, ↓reduceIte]
    simp only [proj_a_int, proj_xa_int]
    simp [inv_r, sr_mul_r]
    push_cast
    ring
  · have h1 : (j + 1) % 4 = 0 := by omega
    have h2 : (j + 1) / 4 = j / 4 + 1 := by omega
    simp only [step, walk, stepExp, walkExp, h, h1, h2, Nat.reduceEqDiff, true_or, or_true,
      false_or, or_false, ↓reduceIte]
    simp only [proj_a_int, proj_xa_int]
    simp [inv_r, r_mul_r]
    push_cast
    ring

theorem cast_eq_cases {n : ℕ} {x y : ℤ} (h : (x : ZMod n) = (y : ZMod n))
    (h1 : -(4 * n : ℤ) < y - x) (h2 : y - x < 4 * n) :
    y - x = -3 * n ∨ y - x = -2 * n ∨ y - x = -n ∨ y - x = 0 ∨ y - x = n ∨ y - x = 2 * n ∨
      y - x = 3 * n :=
  dvd_cases ((ZMod.intCast_eq_intCast_iff_dvd_sub x y n).1 h) h1 h2

/-- Step 1, first bullet: t₀, …, t_{2m-1} are distinct. -/
theorem walk_inj {k : ℕ} (hk : m = 2 * k + 1) {i j : ℕ} (hi : i < 2 * m) (hj : j < 2 * m)
    (h : walk m i = walk m j) : i = j := by
  unfold walk at h
  split_ifs at h with h1 h2 h2 <;>
    simp only [DihedralGroup.sr.injEq, DihedralGroup.r.injEq, reduceCtorEq] at h <;>
  ( have := cast_eq_cases h (by unfold walkExp; split_ifs <;> omega)
      (by unfold walkExp; split_ifs <;> omega)
    unfold walkExp at this; split_ifs at this <;> omega )

theorem step_inv (j : ℕ) : (step m j)⁻¹ = if j % 4 = 0 ∨ j % 4 = 2
    then xa ((((m : ℤ) + stepExp m j) : ℤ) : ZMod (2 * m)) else a ((-stepExp m j : ℤ) : ZMod (2 * m)) := by
  unfold step
  split_ifs
  · rw [show ((((m : ℤ) + stepExp m j) : ℤ) : ZMod (2 * m)) =
      (m : ZMod (2 * m)) + (stepExp m j : ZMod (2 * m)) by push_cast; ring]
    rfl
  · rw [Int.cast_neg]; rfl

theorem one_eq_a : (1 : QuaternionGroup m) = a ((0 : ℤ) : ZMod (2 * m)) := by
  rw [Int.cast_zero, a_zero]

/-- Step 2 (distinctness): the cⱼ are distinct. -/
theorem step_inj {k : ℕ} (hk : m = 2 * k + 1) {i j : ℕ} (hi : i < 2 * m - 1) (hj : j < 2 * m - 1)
    (h : step m i = step m j) : i = j := by
  unfold step at h
  split_ifs at h with h1 h2 h2 <;>
    simp only [xa.injEq, a.injEq, reduceCtorEq] at h <;>
  ( have := cast_eq_cases h (by unfold stepExp; split_ifs <;> push_cast <;> omega)
      (by unfold stepExp; split_ifs <;> push_cast <;> omega)
    unfold stepExp at this; push_cast at this; split_ifs at this <;> omega )

/-- Step 2 (inverse pairs): no cᵢ is the inverse of any cⱼ (including i = j). -/
theorem step_ne_inv {k : ℕ} (hk : m = 2 * k + 1) {i j : ℕ} (hi : i < 2 * m - 1)
    (hj : j < 2 * m - 1) : step m i ≠ (step m j)⁻¹ := by
  intro h
  rw [step_inv] at h
  unfold step at h
  split_ifs at h with h1 h2 h2 <;>
    simp only [xa.injEq, a.injEq, reduceCtorEq] at h <;>
  ( have := cast_eq_cases h (by unfold stepExp; split_ifs <;> push_cast <;> omega)
      (by unfold stepExp; split_ifs <;> push_cast <;> omega)
    unfold stepExp at this; push_cast at this; split_ifs at this <;> omega )

/-- No cⱼ is 1 or z. -/
theorem step_ne_one {k : ℕ} (hk : m = 2 * k + 1) {i : ℕ} (hi : i < 2 * m - 1) :
    step m i ≠ 1 := by
  intro h
  rw [one_eq_a] at h
  unfold step at h
  split_ifs at h with h1 <;>
    simp only [xa.injEq, a.injEq, reduceCtorEq] at h <;>
  ( have := cast_eq_cases h (by unfold stepExp; split_ifs <;> push_cast <;> omega)
      (by unfold stepExp; split_ifs <;> push_cast <;> omega)
    unfold stepExp at this; push_cast at this; split_ifs at this <;> omega )

theorem step_ne_z {k : ℕ} (hk : m = 2 * k + 1) {i : ℕ} (hi : i < 2 * m - 1) :
    step m i ≠ zDic m := by
  intro h
  unfold zDic step at h
  split_ifs at h with h1 <;>
    simp only [xa.injEq, a.injEq, reduceCtorEq] at h <;>
  ( have := cast_eq_cases h (by unfold stepExp; split_ifs <;> push_cast <;> omega)
      (by unfold stepExp; split_ifs <;> push_cast <;> omega)
    unfold stepExp at this; push_cast at this; split_ifs at this <;> omega )

/-! ### z = aᵐ, χ, and the projection -/

theorem two_m_eq_zero : ((m : ℤ) : ZMod (2 * m)) + ((m : ℤ) : ZMod (2 * m)) = 0 := by
  have := ZMod.natCast_self (2 * m)
  push_cast at this ⊢
  linear_combination this

theorem zDic_central (g : QuaternionGroup m) : g * zDic m = zDic m * g := by
  rcases g with i | i
  · simp only [zDic, a_mul_a, add_comm]
  · simp only [zDic, xa_mul_a, a_mul_xa]
    congr 1
    linear_combination (two_m_eq_zero (m := m))

theorem zDic_mul_self : zDic m * zDic m = 1 := by
  rw [zDic, a_mul_a, two_m_eq_zero, a_zero]

theorem zDic_ne_one {k : ℕ} (hk : m = 2 * k + 1) : zDic m ≠ 1 := by
  intro h
  rw [one_eq_a, zDic, a.injEq] at h
  have := cast_eq_cases h (by push_cast; omega) (by push_cast; omega)
  push_cast at this; omega

theorem chi_zDic : chi m (zDic m) = 1 := rfl

theorem proj_zDic : proj m (zDic m) = 1 := by
  rw [zDic, proj_a_int, Int.cast_natCast, ZMod.natCast_self, DihedralGroup.r_zero]

theorem walk_zero : walk m 0 = 1 := by
  simp [walk, walkExp, DihedralGroup.r_zero]

/-! ### Assembling the sequencing (Step 3) -/

theorem length_stepList : (stepList m).length = 2 * m - 1 := by simp [stepList]

/-- The images of β₀, …, β_{2m-1} in D_{2m} are t₀, …, t_{2m-1}. -/
theorem map_proj_beta (hm : 0 < m) :
    (beta m).map (proj m) = (List.range (2 * m)).map (walk m) := by
  rw [beta, map_scanl, map_one, stepList, List.map_map]
  have h1 : (List.range (2 * m - 1)).map (proj m ∘ step m) =
      quotients ((List.range (2 * m - 1 + 1)).map (walk m)) := by
    rw [quotients_range_map]
    exact List.map_congr_left (fun j _ => by simp [proj_step])
  rw [h1, show 2 * m - 1 + 1 = 2 * m by omega,
    show 2 * m = (2 * m - 1) + 1 by omega, List.range_succ_eq_map, List.map_cons, ← walk_zero]
  exact scanl_quotients' _ _

theorem nodup_beta {k : ℕ} (hk : m = 2 * k + 1) : (beta m).Nodup := by
  apply List.Nodup.of_map (proj m)
  rw [map_proj_beta (by omega)]
  exact List.Nodup.map_on (fun i hi j hj h => walk_inj hk (List.mem_range.1 hi)
    (List.mem_range.1 hj) h) List.nodup_range

theorem nodup_seqProducts {k : ℕ} (hk : m = 2 * k + 1) : (seqProducts m).Nodup := by
  have hβ := nodup_beta hk
  have hmap : ((beta m).map (proj m)).Nodup := by
    rw [map_proj_beta (by omega)]
    exact List.Nodup.map_on (fun i hi j hj h => walk_inj hk (List.mem_range.1 hi)
      (List.mem_range.1 hj) h) List.nodup_range
  rw [seqProducts, List.nodup_append]
  refine ⟨hβ, List.nodup_reverse.2 (hβ.map (mul_right_injective _)), ?_⟩
  intro x hx y hy hxy
  rw [List.mem_reverse, List.mem_map] at hy
  obtain ⟨w, hw, rfl⟩ := hy
  have hpw : proj m x = proj m w := by rw [hxy, map_mul, proj_zDic, one_mul]
  have := List.inj_on_of_nodup_map hmap hx hw hpw
  subst this
  apply zDic_ne_one hk
  have h2 : zDic m * x * x⁻¹ = x * x⁻¹ := by rw [← hxy]
  simpa using h2

theorem quotients_seqProducts (m : ℕ) :
    quotients (seqProducts m) = stepList m ++ zDic m :: ((stepList m).map (·⁻¹)).reverse := by
  have hne : beta m ≠ [] := by simp [beta]
  obtain ⟨S, x, hβ⟩ : ∃ S x, beta m = S ++ [x] :=
    ⟨_, _, (List.dropLast_append_getLast hne).symm⟩
  have hq : quotients (beta m) = stepList m := quotients_scanl _ _
  have e : seqProducts m = S ++ x :: (zDic m * x) :: (S.map (zDic m * ·)).reverse := by
    rw [seqProducts, hβ]; simp
  have e2 : (zDic m * x) :: (S.map (zDic m * ·)).reverse = ((beta m).map (zDic m * ·)).reverse := by
    rw [hβ]; simp
  rw [e, quotients_append, ← hβ, e2, quotients_reverse, quotients_map_mul_left, hq,
    ← zDic_central, inv_mul_cancel_left]

theorem nodup_quotients {k : ℕ} (hk : m = 2 * k + 1) :
    (stepList m ++ zDic m :: ((stepList m).map (·⁻¹)).reverse).Nodup ∧
    (1 : QuaternionGroup m) ∉ stepList m ++ zDic m :: ((stepList m).map (·⁻¹)).reverse := by
  have hzinv : (zDic m)⁻¹ = zDic m := inv_eq_of_mul_eq_one_left zDic_mul_self
  have hc : (stepList m).Nodup := List.Nodup.map_on (fun i hi j hj h =>
    step_inj hk (List.mem_range.1 hi) (List.mem_range.1 hj) h) List.nodup_range
  simp only [stepList, List.map_map] at hc ⊢
  refine ⟨?_, ?_⟩
  · rw [List.nodup_append, List.nodup_cons, List.nodup_reverse]
    refine ⟨hc, ⟨?_, by rw [← List.map_map]; exact hc.map inv_injective⟩, ?_⟩
    · simp only [List.mem_reverse, List.mem_map, List.mem_range, not_exists, not_and]
      intro j hj h
      exact step_ne_z hk hj (by rw [← inv_inv (step m j)]; simp only [Function.comp_apply] at h; rw [h, hzinv])
    · intro x hx y hy hxy
      simp only [List.mem_map, List.mem_range] at hx
      obtain ⟨i, hi, rfl⟩ := hx
      simp only [List.mem_cons, List.mem_reverse, List.mem_map, List.mem_range,
        Function.comp_apply] at hy
      rcases hy with rfl | ⟨j, hj, rfl⟩
      · exact step_ne_z hk hi hxy
      · exact step_ne_inv hk hi hj hxy
  · simp only [List.mem_append, List.mem_cons, List.mem_reverse, List.mem_map, List.mem_range,
      Function.comp_apply, not_or, not_exists, not_and]
    refine ⟨fun i hi h => step_ne_one hk hi h, fun h => zDic_ne_one hk h.symm, fun j hj h => ?_⟩
    exact step_ne_one hk hj (inv_eq_one.1 h)

theorem beta_eq {k : ℕ} (hk : m = 2 * k + 1) :
    ∃ t, beta m = 1 :: step m 0 :: t := by
  obtain ⟨t, ht⟩ : ∃ t, stepList m = step m 0 :: t := by
    unfold stepList
    rw [show 2 * m - 1 = (2 * m - 2) + 1 by omega, List.range_succ_eq_map]
    exact ⟨_, rfl⟩
  unfold beta
  rw [ht]
  cases t with
  | nil => exact ⟨[], by simp⟩
  | cons d t => exact ⟨List.scanl (· * ·) (step m 0 * d) t, by simp [List.scanl_cons]⟩

theorem length_seqProducts {k : ℕ} (hk : m = 2 * k + 1) : (seqProducts m).length = 4 * m := by
  simp [seqProducts, beta, length_stepList]; omega

/-- **Step 3.** b₀ = 1, b₁, …, b_{4m-1} are the partial products of a sequencing of Dic₄ₘ,
with b₁ = `xa 0` and b_{4m-1} = z = aᵐ. -/
theorem isSequencingProducts {k : ℕ} (hk : m = 2 * k + 1) :
    IsSequencingProducts (seqProducts m) ∧ (seqProducts m)[1]? = some (xa 0) ∧
      (seqProducts m).getLast? = some (zDic m) := by
  have : NeZero m := ⟨by omega⟩
  obtain ⟨t, ht⟩ := beta_eq hk
  have hstep0 : step m 0 = xa 0 := by simp [step, stepExp]
  refine ⟨⟨?_, ?_, ?_⟩, ?_, ?_⟩
  · simp [seqProducts, ht]
  · -- all 4m elements, each once
    have hnd := nodup_seqProducts hk
    have huniv : (seqProducts m).toFinset = Finset.univ := Finset.eq_univ_of_card _ (by
      rw [List.toFinset_card_of_nodup hnd, length_seqProducts hk, QuaternionGroup.card])
    intro x
    exact List.count_eq_one_of_mem hnd (by rw [← List.mem_toFinset, huniv]; exact Finset.mem_univ _)
  · rw [quotients_seqProducts]
    obtain ⟨hnd, h1⟩ := nodup_quotients hk
    set Q := stepList m ++ zDic m :: ((stepList m).map (·⁻¹)).reverse with hQ
    have hlen : Q.length = 4 * m - 1 := by simp [hQ, length_stepList]; omega
    have hsub : Q.toFinset ⊆ Finset.univ.erase 1 := by
      intro x hx
      rw [List.mem_toFinset] at hx
      exact Finset.mem_erase.2 ⟨fun h => h1 (h ▸ hx), Finset.mem_univ _⟩
    have heq : Q.toFinset = Finset.univ.erase 1 := Finset.eq_of_subset_of_card_le hsub (by
      rw [List.toFinset_card_of_nodup hnd, hlen, Finset.card_erase_of_mem (Finset.mem_univ _),
        Finset.card_univ, QuaternionGroup.card])
    intro x
    split_ifs with hx
    · subst hx; exact List.count_eq_zero_of_not_mem h1
    · exact List.count_eq_one_of_mem hnd (by
        rw [← List.mem_toFinset, heq]; exact Finset.mem_erase.2 ⟨hx, Finset.mem_univ _⟩)
  · simp [seqProducts, ht, hstep0]
  · simp only [seqProducts, ht, List.getLast?_append, List.getLast?_reverse, List.map_cons,
      List.head?_cons, mul_one, Option.some_or]

/-- **Main theorem.** For every odd m, the dicyclic group Dic₄ₘ = `QuaternionGroup m`
is DR-sequenceable. (Javaheri's Question 3.10 asks this for odd m ≥ 3; m = 1 gives Z₄.) -/
theorem dicyclic_drSequenceable (m : ℕ) (hm : Odd m) : DRSequenceable (QuaternionGroup m) := by
  obtain ⟨k, hk⟩ := hm
  obtain ⟨hseq, h1, hl⟩ := isSequencingProducts hk
  exact drSequenceable_of_sequencing (zDic m) (fun g => zDic_central g) zDic_mul_self (chi m)
    chi_zDic (seqProducts m) hseq (xa 0) h1 hl (by show (-1 : ℤˣ) ≠ 1; decide)

end Construction

end CmrLean.Dicyclic
