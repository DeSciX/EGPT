import RosettaSamples
/-! CONTROL on the capstone `RosettaSamples.NapierSame.foldedThenUnfolded`: it is given a cell of
the row of the first law's STREAM's folds. If the capstone's cell were of the row of an object
other than the first law's top form, this would compile. It must be refused by a mismatch; with
the line marked RIGHT in the place of the line marked WRONG it must compile
(`tools/acceptance.sh` builds that twin and requires it). -/
open Rosetta RosettaSamples in
example (f : ℕ) (n : Segment ((NapierFromCounts.built.obj .stream).space f).scale) := NapierSame.foldedThenUnfolded f n -- WRONG
-- RIGHT: example (f : ℕ) (n : Segment ((NapierFromCounts.built.obj .top).space f).scale) := NapierSame.foldedThenUnfolded f n
