import Mathlib.Analysis.SpecialFunctions.Complex.Log
import Mathlib.SetTheory.Cardinal.Finite
import RosettaSamples.WholeNumberRH
import RosettaBridge.Classes

/-!
# Mathlib's count and Mathlib's logarithm, read on Rosetta's zeta stone at the stone's folds

THE WORDS, set down first.

| Word | The object |
|---|---|
| the budget | `t` flips: the folds the top form is taken at |
| the top form | the object of the kind `.complex` at the budget: the space `(Rosetta.Obj.ofKind .complex).space t` |
| the stone's folds | `1 * ((Rosetta.Obj.ofKind .complex).space t).scale`: the scale of the top form at the budget, in one dimension |
| the stone | `RosettaSamples.WholeNumberRH.riemannZetaStone 1 ((Rosetta.Obj.ofKind .complex).space t).scale`: the object of the zeta function's lexicon at the stone's folds |
| a cell | a term of `Rosetta.Segment`: the stone's cells are the terms of `Rosetta.Segment` at the stone's folds; the cell of a thing of the top form is the value of `Rosetta.Space.toSegment` at it |
| the total at the stone's folds | the source's member `Rosetta.Source.Member.iidEventsTotal` at the stone's folds: the length of `Rosetta.ShortestCode.allAddr` there |
| a thing of the top form | a term of the top form's `Carrier` |
| the row | `Rosetta.Space.row` at the top form's scale |
| sent to the row | the value of `Rosetta.Space.sameEntropyEquiv`, from the top form to the row, at a thing of the top form |
| `binaryTreeDepth` | the source's member `Rosetta.Source.Member.binaryTreeDepth`, held on the stone by `Rosetta.RosettaStone.holds`; a contract of a member is a projection of its statement |
| the stone's binary tree depth | the source's `binaryTreeDepth` at the stone's total: `Rosetta.Source.implementation.binaryTreeDepth (2 ^ n)`, with `n` the stone's folds, as the member's contracts `binaryTreeDepth_spec` and `binaryTreeDepth_ofCost` write it |
| Mathlib's count | `Nat.card` of the stone's cells |
| the price | `s` times Mathlib's `Complex.log` of a count; it adds when counts multiply (`price_adds`) |
| the price's rate | the `s` of the price (each `s : ℂ`) |
| one flip | the count `2`; its price is `s * Complex.log 2` |

THE TIE is one structure, `CountAndLogAligned t`, and its one proof, `countAndLogTie`. Its four
fields:

Two fields hold an object of Mathlib; each names the stone's cells, the total at the stone's
folds or the stone's binary tree depth, and states Mathlib's object as the stone's object plus a delta:
* `iidEventsTotal`: Mathlib's count of the stone's cells is the total at the stone's folds,
  written as the member's own contract writes it (`Rosetta.ShortestCode.allAddr`). The delta is
  nothing.
* `binaryTreeDepth`: for each `s : ℂ`, with no hypothesis. The price of Mathlib's count of the cells
  is the stone's binary tree depth times the price of one flip. The delta is nothing.

Two fields are the types of their one call, written by `type_of%`:
* `cell`: for each thing of the top form: sent to the row, it has the cell it had. The member
  `Rosetta.Source.Member.infoTransportIsIdentity`, held on the stone
  (`Rosetta.RosettaStone.holds`) and read at the top form and the row.
* `wholeNumberRH`: whole-number RH's three members' statements at the stone's folds
  (`RosettaSamples.WholeNumberRH.riemannHypothesisWN_proved` at the stone's folds).

THE ZETA FUNCTION. The two fields that hold an object of Mathlib hold `Nat.card` and
`Complex.log` (`CountAndLogAligned.iidEventsTotal`, `CountAndLogAligned.binaryTreeDepth`). Whether
an object of Mathlib's zeta function (`riemannZeta`, `completedRiemannZeta`, a constant under
`HurwitzZeta` or `LSeries`) is named by a statement or a proof the tie reaches is reported by
`sh tools/acceptance.sh` on its line `report:`.
-/

namespace RosettaBridge

/-- **THE PRICE ADDS** when counts multiply: `s` times Mathlib's `Complex.log` of a count -/
theorem price_adds (s : ℂ) (a b : Rosetta.PNat) :
    s * Complex.log (((a * b).val : ℕ) : ℂ)
      = s * Complex.log ((a.val : ℕ) : ℂ) + s * Complex.log ((b.val : ℕ) : ℂ) := by
  have ha : ((a.val : ℕ) : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by have := a.2; omega)
  have hb : ((b.val : ℕ) : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (by have := b.2; omega)
  show s * Complex.log (((a.val * b.val : ℕ)) : ℂ) = _
  rw [← Complex.natCast_log, Nat.cast_mul, Real.log_mul ha hb, Complex.ofReal_add,
    Complex.natCast_log, Complex.natCast_log, mul_add]

/-- **MATHLIB'S COUNT AND LOGARITHM ON THE STONE, AT THE STONE'S FOLDS** -/
structure CountAndLogAligned (t : ℕ) : Prop where
  /-- `cell`, for each thing of the top form: sent to the row, the thing has the cell it had.
  The type of the member `infoTransportIsIdentity`, held on the stone and read at the top form
  and the row -/
  cell : type_of% ((RosettaSamples.WholeNumberRH.riemannZetaStone 1
      ((Rosetta.Obj.ofKind .complex).space t).scale).toRosettaStone.holds
    Rosetta.Source.Member.infoTransportIsIdentity ((Rosetta.Obj.ofKind .complex).space t)
    (.row ((Rosetta.Obj.ofKind .complex).space t).scale) rfl)
  /-- `iidEventsTotal`: Mathlib's count (`Nat.card`) of the stone's cells is the total at the
  stone's folds, in the words of the member's own contract (`Rosetta.ShortestCode.allAddr`). The
  delta is nothing -/
  iidEventsTotal :
    Nat.card (Rosetta.Segment (1 * ((Rosetta.Obj.ofKind .complex).space t).scale))
      = (Rosetta.ShortestCode.allAddr (1 * ((Rosetta.Obj.ofKind .complex).space t).scale)).length
  /-- `binaryTreeDepth`, for each `s`: the price (`s` times Mathlib's `Complex.log`) of Mathlib's
  count of the stone's cells is the stone's binary tree depth, the source's `binaryTreeDepth` at the
  stone's total as the member's contract `binaryTreeDepth_ofCost` writes it, times the price of one
  flip. The delta is nothing -/
  binaryTreeDepth : ∀ s : ℂ,
    s * Complex.log
        ((Nat.card (Rosetta.Segment (1 * ((Rosetta.Obj.ofKind .complex).space t).scale)) : ℕ) : ℂ)
      = ((Rosetta.Source.implementation.binaryTreeDepth
            (2 ^ (1 * ((Rosetta.Obj.ofKind .complex).space t).scale)) : ℕ) : ℂ) * (s * Complex.log 2)
  /-- whole-number RH at the stone's folds: the type of the sample's capstone
  (`RosettaSamples.WholeNumberRH.riemannHypothesisWN_proved`) there -/
  wholeNumberRH : type_of% (RosettaSamples.WholeNumberRH.riemannHypothesisWN_proved
    (1 * ((Rosetta.Obj.ofKind .complex).space t).scale))

/-- **THE TIE**: on the one stone. The source's members `infoTransportIsIdentity`,
`iidEventsTotal` and `binaryTreeDepth` are drawn on the stone, by `Rosetta.RosettaStone.holds`;
Mathlib's lemmas are called here -/
theorem countAndLogTie (t : ℕ) : CountAndLogAligned t := by
  -- the total: the source's member `iidEventsTotal`, held on the stone (`RosettaStone.holds`)
  have hI : type_of% (Rosetta.Source.implementation.iidEventsTotal
      (1 * ((Rosetta.Obj.ofKind .complex).space t).scale)) :=
    (RosettaSamples.WholeNumberRH.riemannZetaStone 1 ((Rosetta.Obj.ofKind .complex).space t).scale).toRosettaStone.holds Rosetta.Source.Member.iidEventsTotal
  refine
    { cell := (RosettaSamples.WholeNumberRH.riemannZetaStone 1
          ((Rosetta.Obj.ofKind .complex).space t).scale).toRosettaStone.holds
        Rosetta.Source.Member.infoTransportIsIdentity ((Rosetta.Obj.ofKind .complex).space t)
        (.row ((Rosetta.Obj.ofKind .complex).space t).scale) rfl
      iidEventsTotal := ?card
      binaryTreeDepth := fun s => ?binaryTreeDepth
      wholeNumberRH := RosettaSamples.WholeNumberRH.riemannHypothesisWN_proved _ }
  -- `binaryTreeDepth`: the source's member of that name, its contract of the cost at the price
  -- `s · Complex.log`; the count of the cells is read by the tie's field `iidEventsTotal`
  -- (`?card`, proved next)
  case binaryTreeDepth =>
    have hc := ((RosettaSamples.WholeNumberRH.riemannZetaStone 1 ((Rosetta.Obj.ofKind .complex).space t).scale).toRosettaStone.holds Rosetta.Source.Member.binaryTreeDepth).2
    have h := @hc ℂ (@Rosetta.instAddCancelCommMonoid ℂ (commRing ℂ))
      (fun a => s * Complex.log ((a.val : ℕ) : ℂ)) (price_adds s)
    rw [?card, hI]
    refine (h.trans ((nsmul_eq ℂ _ _).trans (_root_.nsmul_eq_mul _ _))).trans ?_
    show (_ : ℂ) * (s * Complex.log ((2 : ℕ) : ℂ)) = _
    rw [Nat.cast_ofNat]
  -- `iidEventsTotal`: the source's member of that name (`hI`), then Mathlib's `Nat.card_fin`
  case card => rw [hI]; exact Nat.card_fin _

end RosettaBridge
