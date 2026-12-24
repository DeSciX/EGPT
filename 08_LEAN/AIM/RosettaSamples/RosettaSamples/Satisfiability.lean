import Rosetta

/-!
# Sample: satisfiability, what a table leaves of the budget

WHAT THIS SAMPLE SHOWS: a law declared by its constructions (`Lean/AIM/Rosetta/GUIDE.md`, "A law
whose objects are the budget folded") with one word, and three readings of the framework's
table of a space (`Lean/AIM/Rosetta/GUIDE.md`, "What to call", the row of a table). By the steps
of the playbook (`Lean/AIM/Rosetta/PLAYBOOK.md`, "Form the stone; write no other code"): step 1,
one budget (a text `assignmentsScript.say f`, the object `(built.obj .assignment).space f` and
every statement are read at one budget of `f` folds; on the stone `Assignments C t`, `f` is
`C * t`); step 2, the word is the law's own (`Word`), with its object (`built`); step 3, the word
produced; step 4, each capstone is one call. To write your own: copy this file and change the
word, its object and the script.

THE WORDS, set down first.

| Word | The object |
|---|---|
| `assignment` (the law's word; the script says `assignment`) | the budget: the flip along the budget's folds (`../Rosetta/Rosetta/Foundation/Objects.lean::Obj.budget`) |
| a thing | a term of the object's space's `Carrier`, at `f` folds (`../Rosetta/Rosetta/Foundation/Ladder.lean::Carrier`) |
| a table | `x : Fin m → Carrier`: `m` rows, each a thing (`../Rosetta/Rosetta/Foundation/Table.lean`, its header) |
| held | a thing that is a row of the table (`../Rosetta/Rosetta/Foundation/Table.lean::Held`) |
| left | a thing that is no row of the table (`../Rosetta/Rosetta/Foundation/Table.lean::Left`) |
| the budget's table | the fold read back, `fun n => ((built.obj .assignment).space f).toSegment.symm n`: at each cell, as a row, the thing folded there (`../Rosetta/Rosetta/Foundation/Ladder.lean::toSegment`) |

The budget's things are the held beside the left, by one Equiv of the framework
(`../Rosetta/Rosetta/Foundation/Table.lean::heldOrLeft`).

THE STATEMENTS, one call each, at `f` folds, for a table `x` of the budget.
1. `leftThenBack`: a thing the table leaves, sent among the budget's things and back, is that
   thing among the left. One call of `Rosetta.Equiv.apply_symm_apply`. That it is no row is the
   second component of its type (`Left`).
2. `leavesNothing_iff`: the table leaves nothing exactly when `heldOrLeft` sends every thing of
   the budget among the held. One call of `Rosetta.Space.left_empty_iff`.
3. `budgetTableLeavesNothing`: the budget's table leaves nothing: a thing is the row at its own
   cell. One call of `Rosetta.Equiv.symm_apply_apply`.
WHAT THIS SAMPLE IS AND IS NOT.
(a) Its three statements hold of every space of the ladder, by the same calls, and they read no
    member of the source: each is one call of a lemma of the foundation, named with it on the
    last line of `acceptance.lean`.
(b) The table is a free listing beside a budget of `f` folds. It is not a thing of the budget.
(c) NEXT STEP, NOT DONE: tie the table to `../Rosetta/Rosetta/Foundation/Dimensions.lean::Tables`
    at `C * t` folds, where a table of `C` rows is itself a thing of the budget, and read what it
    leaves off the source's members (`../Rosetta/Rosetta/Interface.lean::Source.Interface.dimensions`,
    `primeFactorsPerClass_spec`, `primeFactorsPerClass_units`, `primeClassAndFactorCovariance`)
    by the framework's forms.
(d) STATUS: staged. It is not a proof of the satisfiability statement. As a client it is a
    zero: its results are stated on the foundation's table (`Held`, `Left`, `heldOrLeft` of
    `../Rosetta/Rosetta/Foundation/Table.lean`), a map no member's proof calls and a free listing
    that is not the law's own object, so they are obtained by none of the three endings on the
    law's own object. That foundation file was added on the author's approval beforehand; no
    member's proof calls it and it serves this sample only, so it is a zero in its own right.
This file imports `Rosetta` (its first line).
-/
namespace RosettaSamples.Satisfiability
open Rosetta

/-- **THE LAW'S WORD**, declared once -/
inductive Word : Type
  | assignment
/-- **THE LAW, BY ITS CONSTRUCTIONS**: the word's object, the budget -/
def built : Built Word where
  words := [.assignment]
  budgetWord := .assignment
  obj
    | .assignment => .budget

/-- **THE SCRIPT**: the word said `assignment`, produced -/
def assignmentsScript : Script built.forms where
  name := "Satisfiability"
  symbol
    | .assignment => "assignment"
  slot := nofun
  says _ := .produced

/-- **THE SCRIPT'S STONE**, derived from the stone at the dimensions `C` and the folds `t` -/
structure Assignments (C t : ℕ) : Prop extends RosettaStone assignmentsScript C t
/-- the script's stone at the dimensions `C` and the folds `t`. Nothing is supplied -/
theorem stone (C t : ℕ) : Assignments C t := {}

/-- **A THING THE TABLE LEAVES, SENT AMONG THE BUDGET'S THINGS AND BACK, IS THAT THING AMONG THE
LEFT**, at `f` folds. One call of `Equiv.apply_symm_apply` -/
theorem leftThenBack (f : ℕ) {m : ℕ} (x : Fin m → ((built.obj .assignment).space f).Carrier)
    (l : ((built.obj .assignment).space f).Left x) :
    ((built.obj .assignment).space f).heldOrLeft x
      ((((built.obj .assignment).space f).heldOrLeft x).symm (.inr l)) = .inr l :=
  Equiv.apply_symm_apply (((built.obj .assignment).space f).heldOrLeft x) (.inr l)

/-- **THE TABLE LEAVES NOTHING EXACTLY WHEN EVERY THING OF THE BUDGET IS SENT AMONG THE HELD**, at
`f` folds. The statement is the call's own type -/
theorem leavesNothing_iff (f : ℕ) {m : ℕ} (x : Fin m → ((built.obj .assignment).space f).Carrier) :
    type_of% (Space.left_empty_iff ((built.obj .assignment).space f) x) :=
  Space.left_empty_iff ((built.obj .assignment).space f) x

/-- **THE BUDGET'S TABLE LEAVES NOTHING**, at `f` folds: a thing is the row at its own cell. One
call of `Equiv.symm_apply_apply` -/
theorem budgetTableLeavesNothing (f : ℕ)
    (l : ((built.obj .assignment).space f).Left
      fun n => ((built.obj .assignment).space f).toSegment.symm n) : False :=
  l.2 ⟨((built.obj .assignment).space f).toSegment l.1,
    Equiv.symm_apply_apply ((built.obj .assignment).space f).toSegment l.1⟩

end RosettaSamples.Satisfiability
