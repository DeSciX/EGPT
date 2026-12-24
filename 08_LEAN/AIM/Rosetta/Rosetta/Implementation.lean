import Rosetta.Interface
import Rosetta.Foundation.Entropy

/-!
# The source's one implementation

Every signature of `Source.Interface` is computed from the total alone, and every contract is
one call of one lemma of the foundation.
Declares: `Source.implementation`.
-/
namespace Rosetta

/-- **THE SOURCE**: the one implementation of `Source.Interface` -/
def Source.implementation : Source.Interface where
  binaryTreeDepth N := Nat.log2 N
  primeFactorsPerClass N := multichooseRow (Nat.log2 N)
  entropyInFolds N k := ((Obj.ofKind k).space (Nat.log2 N)).scale
  binaryTreeDepth_spec := Entropy.log2_two_pow'
  binaryTreeDepth_ofCost y _ _ c add := Entropy.cost_two_pow_log2 c add y
  primeFactorsPerClass_spec := Entropy.multichooseRow_log2
  primeFactorsPerClass_units := Entropy.multichooseRow_units
  primeClassAndFactorCovariance N R _ := Board.covariance_is_minus_variance (Nat.log2 N : R) _
  entropyInFolds_spec y := scaleOfKind (Nat.log2 (2 ^ y))
  binaryAddress := marksSegment_nonempty
  infoTransportIsIdentity := Space.infoTransportIsIdentity
  iidEventsTotal := ShortestCode.allAddr_length
  noShorterCode := ShortestCode.no_shorter_code
  onlyOneEquiv := Space.onlyEquivRespectingFolds
  dimensions := Dimensions.central_limit

end Rosetta
