import InformationTheory.EntropyNumber.Basic
import InformationTheory.EntropyNumber.Int
import InformationTheory.EntropyNumber.Rat
import InformationTheory.EntropyNumber.Real
import InformationTheory.EntropyNumber.ContinuumHypothesis
open InformationTheory
-- EGPT side: the types and the maps out of them
#print axioms InformationTheory.EntropyRat.IsCanonical
#print axioms InformationTheory.EntropyRat.num
#print axioms InformationTheory.EntropyRat.den
#print axioms InformationTheory.EntropyRat.sign
#print axioms InformationTheory.entropyRealEquivFunNat
#print axioms InformationTheory.evalEntropyRealZero
-- the forward maps into Mathlib's types
#print axioms InformationTheory.EntropyRat.toRat
#print axioms InformationTheory.evaluate_binary_sequence
-- the return trip
#print axioms InformationTheory.EntropyRat.ofRat
-- cardinal statements (Mathlib's Cardinal)
#print axioms InformationTheory.cardinal_entropyReal_eq_two_pow_aleph0
