/-
AI-generated and AI-verified.

Statement checks for CmrLean/Dicyclic.lean. These evaluate the Lean definitions by compiled
code (`#guard`) or by kernel `decide` on small cases; they are checks of the definitions, not
part of the proof.
-/
import CmrLean.Dicyclic

namespace CmrLean.Dicyclic.Check

open QuaternionGroup

instance {G : Type*} [Group G] [DecidableEq G] [Fintype G] (k : ℕ) (l : List G) :
    Decidable (EachNonOneTimes k l) := by
  unfold EachNonOneTimes; infer_instance

instance {G : Type*} [Group G] [DecidableEq G] [Fintype G] (l : List G) :
    Decidable (IsDRSequencing l) := by
  unfold IsDRSequencing; infer_instance

instance {G : Type*} [Group G] [DecidableEq G] [Fintype G] (l : List G) :
    Decidable (IsSequencingProducts l) := by
  unfold IsSequencingProducts; infer_instance

/-! ### `QuaternionGroup m` is Dic₄ₘ = ⟨a, b | a²ᵐ = 1, b² = aᵐ, b⁻¹ab = a⁻¹⟩ with a = `a 1`,
b = `xa 0` (kernel-checked for m = 3, 5), and aⁱb = `xa (-i)`. -/

example : (a 1 : QuaternionGroup 3) ^ 6 = 1 ∧ (xa 0 : QuaternionGroup 3) ^ 2 = a 1 ^ 3 ∧
    (xa 0 : QuaternionGroup 3)⁻¹ * a 1 * xa 0 = (a 1)⁻¹ := by decide
example : (a 1 : QuaternionGroup 5) ^ 10 = 1 ∧ (xa 0 : QuaternionGroup 5) ^ 2 = a 1 ^ 5 ∧
    (xa 0 : QuaternionGroup 5)⁻¹ * a 1 * xa 0 = (a 1)⁻¹ := by decide
example : ∀ i : ZMod 6, (a 1 : QuaternionGroup 3) ^ i.val * xa 0 = xa (-i) := by decide

/-- The paper's and the repository's notation: `(i, false)` is aⁱ, `(i, true)` is aⁱb ("i*"). -/
def pe (m : ℕ) : ℕ × Bool → QuaternionGroup m
  | (i, false) => a (i : ZMod (2 * m))
  | (i, true) => xa (-(i : ZMod (2 * m)))

/-! ### The paper's own data (arXiv:2511.19285 v2, Table 3): partial products of sequencings of
Dic₁₂ and Dic₂₀ with b₁ = b and b_{4m-1} = aᵐ. Our definition accepts them. -/

def paperTable3_m3 : List (ℕ × Bool) :=
  [(0, false), (0, true), (3, true), (1, false), (2, false), (4, false), (5, true), (5, false),
   (1, true), (2, true), (4, true), (3, false)]

def paperTable3_m5 : List (ℕ × Bool) :=
  [(0, false), (0, true), (3, true), (1, false), (4, false), (8, true), (6, true), (3, false),
   (2, true), (1, true), (5, true), (9, false), (8, false), (2, false), (7, true), (6, false),
   (9, true), (4, true), (7, false), (5, false)]

/-- Swap the entries at positions i and i + 1. -/
def swapAt {α : Type*} (l : List α) (i : ℕ) : List α :=
  l.take i ++ ((l.drop i).take 2).reverse ++ l.drop (i + 2)

#guard decide (IsSequencingProducts (paperTable3_m3.map (pe 3)))
#guard decide (IsSequencingProducts (paperTable3_m5.map (pe 5)))
-- the same lists with two entries swapped are rejected
#guard (List.range 10).all fun i =>
  !decide (IsSequencingProducts ((swapAt paperTable3_m3 (i + 1)).map (pe 3)))

/-! ### The DR-sequence printed by the repository's `construct.py 3` (README example) is accepted.
Of its 21 adjacent swaps, exactly those at positions 4 and 15 (swapping 4* and 1*, which differ
by the central z) give another DR-sequence; an independent Python check finds the same two. -/

def constructPy_m3 : List (ℕ × Bool) :=
  [(0, true), (5, true), (4, false), (2, false), (4, true), (1, true), (5, false), (1, false),
   (2, true), (3, true), (3, false), (3, true), (2, true), (4, false), (2, false), (1, true),
   (4, true), (5, false), (1, false), (5, true), (0, true), (3, false)]

#guard decide (IsDRSequencing (constructPy_m3.map (pe 3)))
#guard (List.range 21).filter (fun i => decide (IsDRSequencing ((swapAt constructPy_m3 i).map (pe 3))))
  == [4, 15]

/-! ### Negative check of the definition: Z₂ is not DR-sequenceable (the paper, Theorem 3.7).
A DR-sequencing of Z₂ would have length 2; no list of length ≤ 4 works. -/

def listsUpTo (α : Type) [Fintype α] [DecidableEq α] (els : List α) : ℕ → List (List α)
  | 0 => [[]]
  | n + 1 => [[]] ++ (listsUpTo α els n).flatMap fun l => els.map (· :: l)

#guard (listsUpTo (Multiplicative (ZMod 2)) [1, Multiplicative.ofAdd 1] 4).all
  fun g => !decide (IsDRSequencing g)

/-! ### The Lean construction itself, for small odd m (the theorem covers all odd m). -/

#guard decide (IsSequencingProducts (seqProducts 1))
#guard decide (IsSequencingProducts (seqProducts 3))
#guard decide (IsSequencingProducts (seqProducts 5))
#guard decide (IsSequencingProducts (seqProducts 7))
#guard decide (IsSequencingProducts (seqProducts 9))
#guard decide (IsSequencingProducts (seqProducts 11))
#guard decide (IsSequencingProducts (seqProducts 13))
#guard (seqProducts 3)[1]? == some (xa 0) && (seqProducts 3).getLast? == some (zDic 3)

/-- The DR-sequence of Corollary 3.6 built from the Lean construction. -/
def drSeq (m : ℕ) : List (QuaternionGroup m) :=
  (seqProducts m).tail ++ (seqProducts m).tail.map
    (flipBy (zDic m) (fun g => zDic_central g) zDic_mul_self (chi m) chi_zDic)

#guard decide (IsDRSequencing (drSeq 1))
#guard decide (IsDRSequencing (drSeq 3))
#guard decide (IsDRSequencing (drSeq 5))
#guard decide (IsDRSequencing (drSeq 7))
#guard decide (IsDRSequencing (drSeq 9))
#guard decide (IsDRSequencing (drSeq 11))
#guard decide (IsDRSequencing (drSeq 13))
#guard (drSeq 7).length == 2 * (4 * 7 - 1)

end CmrLean.Dicyclic.Check
