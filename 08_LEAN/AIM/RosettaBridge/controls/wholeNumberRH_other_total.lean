import RosettaBridge
/-! CONTROL on the field `wholeNumberRH`: whole-number RH read off the tie at one fold more than
the stone's. If the tie's field were at that total, this would compile. It must be refused by a
mismatch; with the line marked RIGHT in the place of the line marked WRONG it must compile
(`tools/acceptance.sh` builds that twin and requires it). -/
example (t : ℕ) :
    RosettaSamples.WholeNumberRH.law.MembersStmt (1 * ((Rosetta.Obj.ofKind .complex).space t).scale + 1) := by -- WRONG
    -- RIGHT: RosettaSamples.WholeNumberRH.law.MembersStmt (1 * ((Rosetta.Obj.ofKind .complex).space t).scale) := by
  with_reducible exact (RosettaBridge.countAndLogTie t).wholeNumberRH
