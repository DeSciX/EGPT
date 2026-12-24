import RosettaSamples
/-! CONTROL on the capstone `RosettaSamples.Satisfiability.budgetTableLeavesNothing`: it is given a
thing left by a table `x` that is not the budget's. If the capstone said of a table given freely
that it leaves nothing, this would compile. It must be refused by a mismatch; with the line
marked RIGHT in the place of the line marked WRONG it must compile (`tools/acceptance.sh` builds
that twin and requires it). -/
open Rosetta RosettaSamples in
example (f m : ℕ) (x : Fin m → ((Satisfiability.built.obj .assignment).space f).Carrier) (l : ((Satisfiability.built.obj .assignment).space f).Left x) : False := Satisfiability.budgetTableLeavesNothing f l -- WRONG
-- RIGHT: example (f : ℕ) (l : ((Satisfiability.built.obj .assignment).space f).Left fun n => ((Satisfiability.built.obj .assignment).space f).toSegment.symm n) : False := Satisfiability.budgetTableLeavesNothing f l
