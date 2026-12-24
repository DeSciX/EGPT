import Rosetta

/-!
# Sample: Napier, from the top form

WHAT THIS SAMPLE SHOWS: a law declared by its constructions (`Lean/AIM/Rosetta/GUIDE.md`, "A law
whose objects are the budget folded") that starts at the top form, the object of the kind
`.complex` (`Rosetta.Obj.ofKind`), with its count and its stream. By the steps of the playbook
(`Lean/AIM/Rosetta/PLAYBOOK.md`, "Form the stone; write no other code"): step 1, one budget: the
law is a `Built`, tied to the budget by the constructor's own field
(`Lean/AIM/Rosetta/Rosetta/Built.lean::Built.budgetIsBudget`: the object of the budget's word,
`built.obj .count`, is `Rosetta.Obj.budget`, by the field's default `rfl`). This file states
nothing at `C * t` and reads no member of the source: the class `FromTopForm C t` names the budget
and `stone` is its one object; step 2, the words are the law's own (`Word`), each with its object
(`built`); step 3, every word produced. To write your own: copy this file and change the words,
their objects and the script.

THE WORDS, set down first.

| Word | The script's symbol (`topForm`) | The object (`built`) |
|---|---|---|
| `count` | `m` | the count: the object of the kind `.nat` |
| `stream` | `w` | the stream: the object of the kind `.real` |
| `top` | `q` | the top form: the object of the kind `.complex` |

THE FORMS are produced (`Rosetta.Built.forms`, read at `built`).
THE SCRIPT is `topForm`; its three symbols are this sample's own choice. Its class is
`FromTopForm`, with its one object (`stone`).
THE SAMPLE'S MAP is the fold at the top form's space: `((built.obj .top).space f).toSegment`
(`Rosetta.Space.toSegment`). A thing of the top form is unfolded to its cell of the row of the
top form's folds.
-/
namespace RosettaSamples.NapierFromTopForm
open Rosetta

/-- **THE LAW'S WORDS**, declared once -/
inductive Word : Type
  | top | count | stream
/-- **THE LAW, BY ITS CONSTRUCTIONS**: the top form and its two parts, each the object of its
kind of number -/
def built : Built Word where
  words := [.count, .stream, .top]
  budgetWord := .count
  obj
    | .top => .ofKind .complex
    | .count => .ofKind .nat
    | .stream => .ofKind .real

/-- **THE SCRIPT**: `q` for the top form, `m` for the count, `w` for the stream. The three
symbols are this sample's own choice -/
def topForm : Script built.forms where
  name := "Napier, from the top form"
  symbol
    | .top => "q" | .count => "m" | .stream => "w"
  slot := nofun
  says _ := .produced

/-- **THE SCRIPT'S STONE**, derived from the stone at the dimensions `C` and the folds `t` -/
structure FromTopForm (C t : ℕ) : Prop extends RosettaStone topForm C t
/-- the script's stone at the dimensions `C` and the folds `t`. Nothing is supplied -/
theorem stone (C t : ℕ) : FromTopForm C t := {}

end RosettaSamples.NapierFromTopForm
