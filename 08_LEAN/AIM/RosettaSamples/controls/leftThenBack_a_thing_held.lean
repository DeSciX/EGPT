import RosettaSamples
/-! CONTROL on the capstone `RosettaSamples.Satisfiability.leftThenBack`: it is given a thing the
table holds. If a thing that is a row of the table were accepted among the things the table
leaves, this would compile. It must be refused by a mismatch; with the line marked RIGHT in the
place of the line marked WRONG it must compile (`tools/acceptance.sh` builds that twin and
requires it). -/
open Rosetta RosettaSamples in
example (f m : ℕ) (x : Fin m → ((Satisfiability.built.obj .assignment).space f).Carrier) (l : ((Satisfiability.built.obj .assignment).space f).Held x) := Satisfiability.leftThenBack f x l -- WRONG
-- RIGHT: example (f m : ℕ) (x : Fin m → ((Satisfiability.built.obj .assignment).space f).Carrier) (l : ((Satisfiability.built.obj .assignment).space f).Left x) := Satisfiability.leftThenBack f x l
