import Rosetta.Foundation.Ladder

/-!
# A table of a space: the things it holds, and the things it leaves

A TABLE of a space is `m` rows, each a thing of the space: `Fin m → s.Carrier`. A row holds the
thing it is. The space is the things some row holds beside the things no row holds, by one Equiv
(`heldOrLeft`). Whether a thing is a row is read on the cells: the fold (`Space.toSegment`) sends
no two things to one cell. A table leaves nothing exactly when `heldOrLeft` sends every thing
among the held (`left_empty_iff`). No row is counted and no condition is put on the rows.

WHAT THIS FILE IS AND IS NOT.
(a) Its statements hold of every space of the ladder (`Ladder.lean::Space`), and they read no
    member of the source: the file imports `Rosetta.Foundation.Ladder` and nothing else.
(b) The table is a free listing beside a space. It is not a thing of any budget: its `m` rows
    are no dimension, and it is another type than `Dimensions.lean::Tables`.
(c) NEXT STEP, NOT DONE: tie the table to `Dimensions.lean::Tables` at `C * t` folds, where a
    table of `C` rows is itself a thing of the budget, and read what it leaves off the source's
    members (`Interface.lean::Source.Interface.dimensions`, `primeFactorsPerClass_spec`,
    `primeFactorsPerClass_units`, `primeClassAndFactorCovariance`) by the framework's forms.
(d) STATUS: staged. This file was added on the author's approval, beforehand, of this one
    construction. No member's proof calls it and it serves one sample
    (`Lean/AIM/RosettaSamples/RosettaSamples/Satisfiability.lean`), so by the foundation's rule it is a
    zero in its own right.
Declares: `Held`, `Left`, `heldOrLeft`, `left_empty_iff`.
-/

namespace Rosetta
namespace Space

/-- **THE THINGS A TABLE HOLDS**: the things of the space that are a row of the table -/
abbrev Held (s : Space) {m : ℕ} (x : Fin m → s.Carrier) : Type := {a : s.Carrier // ∃ i, x i = a}

/-- **THE THINGS A TABLE LEAVES**: the things of the space that are no row of the table -/
abbrev Left (s : Space) {m : ℕ} (x : Fin m → s.Carrier) : Type := {a : s.Carrier // ¬ ∃ i, x i = a}

/-- **THE SPACE IS WHAT A TABLE HOLDS BESIDE WHAT IT LEAVES**: one Equiv, the space's things on
the left. A thing is a row exactly when its cell is a row's cell (`toSegment`, `Equiv.injective`),
and that is an equation of the row's cells -/
def heldOrLeft (s : Space) {m : ℕ} (x : Fin m → s.Carrier) : s.Carrier ≃ (s.Held x ⊕ s.Left x) where
  toFun a :=
    if h : ∃ i, s.toSegment (x i) = s.toSegment a then
      .inl ⟨a, h.elim fun i e => ⟨i, s.toSegment.injective e⟩⟩
    else .inr ⟨a, fun g => h (g.elim fun i e => ⟨i, congrArg s.toSegment e⟩)⟩
  invFun p := match p with
    | .inl a => a.1
    | .inr a => a.1
  left_inv a := by
    by_cases h : ∃ i, s.toSegment (x i) = s.toSegment a
    · simp only [h, dite_true]
    · simp only [h, dite_false]
  right_inv p := match p with
    | .inl a => dite_eq_left (a.2.elim fun i e => ⟨i, congrArg s.toSegment e⟩)
    | .inr a => dite_eq_right fun g => a.2 (g.elim fun i e => ⟨i, s.toSegment.injective e⟩)

/-- **A TABLE LEAVES NOTHING EXACTLY WHEN `heldOrLeft` SENDS EVERY THING AMONG THE HELD** -/
theorem left_empty_iff (s : Space) {m : ℕ} (x : Fin m → s.Carrier) :
    (s.Left x → False) ↔ ∀ a, ∃ h : s.Held x, s.heldOrLeft x a = .inl h :=
  ⟨fun none a => match s.heldOrLeft x a with
      | .inl p => ⟨p, rfl⟩
      | .inr l => (none l).elim,
    fun all l => (all l.1).elim fun _ e =>
      nomatch e.symm.trans ((s.heldOrLeft x).apply_symm_apply (.inr l))⟩

end Space
end Rosetta
