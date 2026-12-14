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
  map_one' := by simp [QuaternionGroup.one_def, DihedralGroup.one_def]
  map_mul' := by
    rintro (i | i) (j | j) <;>
      simp [a_mul_a, a_mul_xa, xa_mul_a, xa_mul_xa, r_mul_r, r_mul_sr, sr_mul_r, sr_mul_sr]

/-- χ(aⁱ) = 1, χ(xa i) = -1 (the paper's χ(a) = 0, χ(b) = 1, written in {±1}). -/
def chi : QuaternionGroup m →* ℤˣ where
  toFun
    | a _ => 1
    | xa _ => -1
  map_one' := by simp [QuaternionGroup.one_def]
  map_mul' := by rintro (i | i) (j | j) <;> simp [a_mul_a, a_mul_xa, xa_mul_a, xa_mul_xa]

/-- The lifted quotients c₁, …, c_{2m-1}. -/
def stepList : List (QuaternionGroup m) := (List.range (2 * m - 1)).map (step m)

/-- β₀ = 1, β₁, …, β_{2m-1}: partial products of the cⱼ. -/
def beta : List (QuaternionGroup m) := (stepList m).scanl (· * ·) 1

/-- Step 3: the partial products b₀, …, b_{4m-1} = β₀, …, β_{2m-1}, zβ_{2m-1}, …, zβ₀. -/
def seqProducts : List (QuaternionGroup m) := beta m ++ ((beta m).map (zDic m * ·)).reverse

variable {m}

theorem proj_step (j : ℕ) : proj m (step m j) = (walk m j)⁻¹ * walk m (j + 1) := by
  rcases (by omega : j % 4 = 0 ∨ j % 4 = 1 ∨ j % 4 = 2 ∨ j % 4 = 3) with h | h | h | h
  · have h1 : (j + 1) % 4 = 1 := by omega
    have h2 : (j + 1) / 4 = j / 4 := by omega
    simp [step, walk, stepExp, walkExp, h, h1, h2, proj, r_mul_sr]
    ring
  · have h1 : (j + 1) % 4 = 2 := by omega
    have h2 : (j + 1) / 4 = j / 4 := by omega
    simp [step, walk, stepExp, walkExp, h, h1, h2, proj, sr_mul_sr]
    ring
  · have h1 : (j + 1) % 4 = 3 := by omega
    have h2 : (j + 1) / 4 = j / 4 := by omega
    simp [step, walk, stepExp, walkExp, h, h1, h2, proj, sr_mul_r]
    ring
  · have h1 : (j + 1) % 4 = 0 := by omega
    have h2 : (j + 1) / 4 = j / 4 + 1 := by omega
    simp [step, walk, stepExp, walkExp, h, h1, h2, proj, r_mul_r]
    ring

end Construction

end CmrLean.Dicyclic
