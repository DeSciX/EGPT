import RosettaBridge
/-! CONTROL on the field `binaryTreeDepth`: the price of Mathlib's count of the stone's cells as the
stone's binary tree depth times the price of the count `3`. If the tie's field read one flip as that count,
this would compile. It must be refused by a mismatch; with the line marked RIGHT in the place of
the line marked WRONG it must compile (`tools/acceptance.sh` builds that twin and requires it). -/
example (t : ℕ) (s : ℂ) :
    s * Complex.log
        ((Nat.card (Rosetta.Segment (1 * ((Rosetta.Obj.ofKind .complex).space t).scale)) : ℕ) : ℂ)
      = ((Rosetta.Source.implementation.binaryTreeDepth (2 ^ (1 * ((Rosetta.Obj.ofKind .complex).space t).scale)) : ℕ) : ℂ) * (s * Complex.log 3) := by -- WRONG
      -- RIGHT: = ((Rosetta.Source.implementation.binaryTreeDepth (2 ^ (1 * ((Rosetta.Obj.ofKind .complex).space t).scale)) : ℕ) : ℂ) * (s * Complex.log 2) := by
  with_reducible exact (RosettaBridge.countAndLogTie t).binaryTreeDepth s
