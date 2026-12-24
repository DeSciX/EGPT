import RosettaSamples
/-! CONTROL on the capstone `RosettaSamples.NapierSame.unfoldedThenFolded`: it is given a thing of
the top form of a law that builds its top form the other way round, the stream beside the count.
If the capstone took a thing of a top form built in another order, this would compile. It must be refused by
a mismatch; with the line marked RIGHT in the place of the line marked WRONG it must compile
(`tools/acceptance.sh` builds that twin and requires it).
WHAT THIS CONTROL CANNOT SHOW: anything about the cell's side of the round trip (the control
`foldedThenUnfolded_first_laws_stream.lean` is on that), or which Equiv the two maps are (the
acceptance's clause BOTH reads where each law's map stands). -/
open Rosetta RosettaSamples in
def Ctl.otherWay : Built NapierFromCounts.Word where
  words := [.count, .stream, .top]
  budgetWord := .count
  obj
    | .count => .budget
    | .stream => .join (.along (.things .budget) .flip)
    | .top => .join (.pair (.join (.along (.things .budget) .flip)) .budget)
open Rosetta RosettaSamples in
example (f : ℕ) (x : ((Ctl.otherWay.obj .top).space f).Carrier) := NapierSame.unfoldedThenFolded f x -- WRONG
-- RIGHT: example (f : ℕ) (x : ((NapierFromCounts.built.obj .top).space f).Carrier) := NapierSame.unfoldedThenFolded f x
