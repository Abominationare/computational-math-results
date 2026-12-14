/-
AI-generated and AI-verified.

Statement validation for `CmrLean.TwistedWords` and `CmrLean.Ladder`: Lean evaluates the
counts from the definitions used in the theorems and compares them with the repository
tables (`words-and-codes/twisted-repeat-words/data/verify_spec.json`, `data/tables/runs_3_1_102.txt`)
and with OEIS A038577 (self-avoiding walks on the ladder: 1, 3, 6, 12, 20, 36, 58, 100, 160,
268, 430, 708, 1140, …).

These `#guard` checks run compiled code. They are not part of any proof; they only confirm
that the definitions mean what the README says. A mismatch fails the build.
-/
import CmrLean.Ladder

namespace CmrLean.WordsCheck

open CmrLean.TwistedWords CmrLean.Ladder

/-- Complement on `Fin 2`. -/
def compl2 : Fin 2 → Fin 2 := fun a => 1 - a
/-- `+1 mod 3` (not an involution). -/
def plus1 : Fin 3 → Fin 3 := fun a => a + 1

-- Binary, plain reversal (even palindromes), m = 2: repository row k = 2, m = 2.
#guard (List.range 12).map (fun n => countAvoid 2 n List.reverse 2) =
  [1, 2, 4, 8, 12, 18, 26, 38, 56, 82, 120, 176]
-- Binary, complement-reversal (antipalindromes), m = 2: same counts (involution theorem).
#guard (List.range 12).map (fun n => countAvoid 2 n (revTwist compl2) 2) =
  [1, 2, 4, 8, 12, 18, 26, 38, 56, 82, 120, 176]
-- Binary, m = 3.
#guard (List.range 12).map (fun n => countAvoid 2 n List.reverse 3) =
  [1, 2, 4, 8, 16, 32, 56, 98, 170, 294, 508, 878]
-- Ternary, reversal then (0 1), m = 2: equal to plain reversal (involution).
#guard (List.range 8).map (fun n => countAvoid 3 n (revTwist swap01) 2) =
  [1, 3, 9, 27, 72, 192, 510, 1356]
#guard (List.range 8).map (fun n => countAvoid 3 n List.reverse 2) =
  [1, 3, 9, 27, 72, 192, 510, 1356]
-- Ternary, reversal then +1 mod 3, m = 2: not an involution, and the counts differ (513 ≠ 510).
#guard (List.range 8).map (fun n => countAvoid 3 n (revTwist plus1) 2) =
  [1, 3, 9, 27, 72, 192, 513, 1371]

-- Ladder: words avoiding x · π(x), π = (0 1), and self-avoiding walks; OEIS A038577.
#guard (List.range 9).map (fun n => countAvoid 3 n ladderTwist 1) =
  [1, 3, 6, 12, 20, 36, 58, 100, 160]
#guard (List.range 13).map countSAW =
  [1, 3, 6, 12, 20, 36, 58, 100, 160, 268, 430, 708, 1140]

end CmrLean.WordsCheck
