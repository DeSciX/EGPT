import Rosetta

/-!
# Sample: Napier, from the count

WHAT THIS SAMPLE SHOWS: a law whose objects are the budget folded, declared by its constructions
(`Lean/AIM/Rosetta/GUIDE.md`, "A law whose objects are the budget folded"), starting at the count
and written up to the top form by the join. By the steps of the playbook
(`Lean/AIM/Rosetta/PLAYBOOK.md`, "Form the stone; write no other code"): step 1, one budget: the
law is a `Built`, tied to the budget by the constructor's own field
(`Lean/AIM/Rosetta/Rosetta/Built.lean::Built.budgetIsBudget`: the object of the budget's word,
`built.obj .count`, is `Rosetta.Obj.budget`, by the field's default `rfl`). This file states
nothing at `C * t` and reads no member of the source: the class `FromCounts C t` names the budget
and `stone` is its one object; step 2, the words are the law's own (`Word`), each with its object
(`built`); step 3, every word produced. To write your own: copy this file and change the words,
their objects and the script.

THE WORDS, set down first. The script's words are the core's words for three kinds of number
(`Lean/AIM/Rosetta/Rosetta/Foundation/Objects.lean::NumberKind`, the docstrings of its cases `nat`,
`real` and `complex`).

| Word | The script's word (`counts`) | The object (`built`) |
|---|---|---|
| `count` | count | the budget: the flip along the budget's folds (`Rosetta.Obj.budget`) |
| `stream` | stream | a flip at each thing of the count (`Rosetta.Dim.things`) |
| `top` | top form | the count beside the stream (`Rosetta.Family.pair`) |

THE FORMS are produced from those joins (`Rosetta.Built.forms`, read at `built`).
THE SCRIPT is `counts`. Its class is `FromCounts`, with its one object (`stone`).
THE SAMPLE'S MAP is the fold at the top form's space, read from the row:
`((built.obj .top).space f).toSegment.symm` (`Rosetta.Space.toSegment`, `Rosetta.Equiv.symm`).
A cell of the row of the top form's folds is folded into the thing of the top form.
-/
namespace RosettaSamples.NapierFromCounts
open Rosetta

/-- **THE LAW'S WORDS**, declared once -/
inductive Word : Type
  | count | stream | top
/-- **THE LAW, BY ITS CONSTRUCTIONS**: each word's object, from the flip by the join -/
def built : Built Word where
  words := [.count, .stream, .top]
  budgetWord := .count
  obj
    | .count => .budget
    | .stream => .join (.along (.things .budget) .flip)
    | .top => .join (.pair .budget (.join (.along (.things .budget) .flip)))

/-- **THE SCRIPT**: each word said by the core's word for its kind -/
def counts : Script built.forms where
  name := "Napier, from the count"
  symbol
    | .count => "count" | .stream => "stream" | .top => "top form"
  slot := nofun
  says _ := .produced

/-- **THE SCRIPT'S STONE**, derived from the stone at the dimensions `C` and the folds `t` -/
structure FromCounts (C t : ℕ) : Prop extends RosettaStone counts C t
/-- the script's stone at the dimensions `C` and the folds `t`. Nothing is supplied -/
theorem stone (C t : ℕ) : FromCounts C t := {}

end RosettaSamples.NapierFromCounts
