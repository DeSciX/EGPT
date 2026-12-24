import RosettaSamples
/-! CONTROL on the capstone `RosettaSamples.NapierSame.oneObject`: it is asked to state that the
first law's objects and the objects of a law with ANOTHER OBJECT for its word `top` (the stream's
object) are one list. If the capstone held of a second law whose listed objects differ from the
first law's, this would compile. It must be refused by a mismatch; with the line marked RIGHT in
the place of the line marked WRONG it must compile (`tools/acceptance.sh` builds that twin and
requires it).
WHAT THIS CONTROL CANNOT SHOW: the capstone pairs the two laws' words BY POSITION in their lists
`words`, not by their names, so a law with two names exchanged, in `words` and in `obj` together,
is not refused; and a word missing from BOTH laws' `words` is not seen, whatever its two objects
are. It shows nothing about the two round trips.
WHAT THE PAIR HOLDS, AND NO MORE: the line marked WRONG refuses the capstone against a law whose
object differs, and the twin refuses a capstone over fewer words (a two-word capstone). Both are
checked up to unfolding, so the pair does NOT hold that the capstone is stated on the two laws'
own `words`: a capstone stated as the first law's list against itself, never naming the second
law, passes the twin, and so does one over a list of words typed in the capstone. Only the
printed statement (`#print RosettaSamples.NapierSame.oneObject`), read by a person, holds that. -/
open Rosetta RosettaSamples in
def Ctl.otherObject : Built NapierFromTopForm.Word where
  words := [.count, .stream, .top]
  budgetWord := .count
  obj
    | .top => .ofKind .real
    | .count => .ofKind .nat
    | .stream => .ofKind .real
open Rosetta RosettaSamples in
example : NapierFromCounts.built.words.map NapierFromCounts.built.obj = Ctl.otherObject.words.map Ctl.otherObject.obj := NapierSame.oneObject -- WRONG
-- RIGHT: example : NapierFromCounts.built.words.map NapierFromCounts.built.obj = NapierFromTopForm.built.words.map NapierFromTopForm.built.obj := NapierSame.oneObject
