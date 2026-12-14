/-
AI-generated and AI-verified.

Axiom audit. Each `#guard_msgs` block fails the build unless `#print axioms` reports exactly
the axioms listed: only Lean's standard `propext`, `Classical.choice` and `Quot.sound`
(no `sorryAx`, no `Lean.ofReduceBool`, no added axioms).
-/
import CmrLean.SignedPerm
import CmrLean.TwistedWords
import CmrLean.Ladder
import CmrLean.Dicyclic

/-- info: 'CmrLean.SignedPerm.step1' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms CmrLean.SignedPerm.step1

/-- info: 'CmrLean.SignedPerm.ratio_eq_of_odd_n' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms CmrLean.SignedPerm.ratio_eq_of_odd_n

/-- info: 'CmrLean.SignedPerm.ratio_eq_of_odd_odd' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms CmrLean.SignedPerm.ratio_eq_of_odd_odd

/-- info: 'CmrLean.TwistedWords.hasRevTwist_iff_length_eq' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms CmrLean.TwistedWords.hasRevTwist_iff_length_eq

/-- info: 'CmrLean.TwistedWords.card_avoid_involution' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms CmrLean.TwistedWords.card_avoid_involution

/-- info: 'CmrLean.Ladder.avoid_iff_selfAvoiding' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms CmrLean.Ladder.avoid_iff_selfAvoiding

/-- info: 'CmrLean.Ladder.count_eq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms CmrLean.Ladder.count_eq

/-- info: 'CmrLean.Dicyclic.doubling' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms CmrLean.Dicyclic.doubling

/-- info: 'CmrLean.Dicyclic.drSequenceable_of_sequencing' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms CmrLean.Dicyclic.drSequenceable_of_sequencing

/-- info: 'CmrLean.Dicyclic.isSequencingProducts' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms CmrLean.Dicyclic.isSequencingProducts

/-- info: 'CmrLean.Dicyclic.dicyclic_drSequenceable' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms CmrLean.Dicyclic.dicyclic_drSequenceable
