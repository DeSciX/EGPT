import RosettaSamples
/-! CONTROL on the capstone `RosettaSamples.NapierSame.foldedThenUnfolded`: it is given a cell of
the row of the first law's STREAM's folds. If the capstone's cell were of the row of an object
other than the first law's top form, this would compile. It must be refused by a mismatch; with
the line marked RIGHT in the place of the line marked WRONG it must compile
(`tools/acceptance.sh` builds that twin and requires it).
WHAT THIS CONTROL CANNOT SHOW: anything about the second law's side of the round trip (the
second law's map is given no other object here), or which Equiv the two maps are (the
acceptance's clause BOTH reads where each law's map stands). -/
open Rosetta RosettaSamples in
example (f : ℕ) (n : Segment ((NapierFromCounts.built.obj .stream).space f).scale) := NapierSame.foldedThenUnfolded f n -- WRONG
-- RIGHT: example (f : ℕ) (n : Segment ((NapierFromCounts.built.obj .top).space f).scale) := NapierSame.foldedThenUnfolded f n
