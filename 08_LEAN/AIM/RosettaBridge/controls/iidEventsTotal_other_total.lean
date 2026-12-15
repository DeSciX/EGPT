import RosettaBridge
/-! CONTROL on the field `iidEventsTotal`: Mathlib's count of the cells and the total, read off
the tie at one fold more than the stone's folds. If the tie's field were at that total, this
would compile. It must be refused by a mismatch; with the lines marked RIGHT in the place of the
lines marked WRONG it must compile (`tools/acceptance.sh` builds that twin and requires it). -/
example (t : ℕ) :
    Nat.card (Rosetta.Segment (1 * ((Rosetta.Obj.ofKind .complex).space t).scale + 1)) -- WRONG
      = (Rosetta.ShortestCode.allAddr (1 * ((Rosetta.Obj.ofKind .complex).space t).scale + 1)).length := by -- WRONG
    -- RIGHT: Nat.card (Rosetta.Segment (1 * ((Rosetta.Obj.ofKind .complex).space t).scale))
    -- RIGHT:   = (Rosetta.ShortestCode.allAddr (1 * ((Rosetta.Obj.ofKind .complex).space t).scale)).length := by
  with_reducible exact (RosettaBridge.countAndLogTie t).iidEventsTotal
