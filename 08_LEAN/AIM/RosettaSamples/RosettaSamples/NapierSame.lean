import RosettaSamples.NapierFromCounts
import RosettaSamples.NapierFromTopForm

/-!
# Sample: Napier, the same object

WHAT THIS SAMPLE SHOWS: that the samples `NapierFromCounts` and `NapierFromTopForm` are two laws
whose objects are one object. Its subject is those two samples, so it names both. By the steps
of the playbook (`Lean/AIM/Rosetta/PLAYBOOK.md`, "Form the stone; write no other code"): step 4, each capstone is one call.

THE WORDS, set down first.

| Word | The object |
|---|---|
| the first law's top form | `(NapierFromCounts.built.obj .top).space f`: the space, at `f` folds, of the first law's word `top` |
| the second law's top form | `(NapierFromTopForm.built.obj .top).space f`: the same, of the second law's |
| a cell | a term of `Rosetta.Segment`: here, of the row of the first law's top form's scale |
| a thing | a term of a space's `Carrier`: here, of the second law's top form's |
| the first law's map | `((NapierFromCounts.built.obj .top).space f).toSegment.symm`: a cell, folded into the thing (`Rosetta.Space.toSegment`, `Rosetta.Equiv.symm`) |
| the second law's map | `((NapierFromTopForm.built.obj .top).space f).toSegment`: a thing, unfolded to its cell |

THE STATEMENTS, one call each.
1. `oneObject`: the two laws' objects, read through each law's own words, are one list. The
   first law's `built.words`, each sent to its object by `built.obj`, and the second law's, each
   sent to its object, are one list of `Rosetta.Obj`, place by place. One `rfl`. No budget is
   written in it. The pairing is by position in the two lists, not by the words' names (the two
   laws' `Word` are two types); a word that both laws leave out of `words` is not read.
2. THE ROUND TRIP, BOTH WAYS, at `f` folds. Each statement writes both laws' maps (the
   acceptance's clause BOTH reads each statement for both laws' names).
   * `foldedThenUnfolded`: a cell, folded by the first law's map and unfolded by the
     second's, is that cell. One call of `Rosetta.Equiv.apply_symm_apply`.
   * `unfoldedThenFolded`: a thing, unfolded by the second law's map and folded by the
     first's, is that thing. One call of `Rosetta.Equiv.symm_apply_apply`.
-/
namespace RosettaSamples.NapierSame
open Rosetta

/-- **THE TWO LAWS' OBJECTS ARE ONE OBJECT, WORD FOR WORD**: the words of `NapierFromCounts`
(`built.words`), each sent to its object (`built.obj`), and the words of `NapierFromTopForm`, each
sent to its object, are one list of objects, place by place. Both lists of words are the laws'
own -/
theorem oneObject :
    NapierFromCounts.built.words.map NapierFromCounts.built.obj
      = NapierFromTopForm.built.words.map NapierFromTopForm.built.obj :=
  rfl

/-- **A CELL, FOLDED BY THE FIRST LAW'S MAP AND UNFOLDED BY THE SECOND'S, IS THAT CELL**, at
`f` folds: the cell is of the row of the first law's top form's folds. One call of
`Equiv.apply_symm_apply` -/
theorem foldedThenUnfolded (f : ℕ)
    (n : Segment ((NapierFromCounts.built.obj .top).space f).scale) :
    ((NapierFromTopForm.built.obj .top).space f).toSegment
      (((NapierFromCounts.built.obj .top).space f).toSegment.symm n) = n :=
  Equiv.apply_symm_apply ((NapierFromTopForm.built.obj .top).space f).toSegment n

/-- **A THING, UNFOLDED BY THE SECOND LAW'S MAP AND FOLDED BY THE FIRST'S, IS THAT THING**, at
`f` folds: the thing is of the second law's top form. One call of `Equiv.symm_apply_apply` -/
theorem unfoldedThenFolded (f : ℕ) (x : ((NapierFromTopForm.built.obj .top).space f).Carrier) :
    ((NapierFromCounts.built.obj .top).space f).toSegment.symm
      (((NapierFromTopForm.built.obj .top).space f).toSegment x) = x :=
  Equiv.symm_apply_apply ((NapierFromCounts.built.obj .top).space f).toSegment x

end RosettaSamples.NapierSame
