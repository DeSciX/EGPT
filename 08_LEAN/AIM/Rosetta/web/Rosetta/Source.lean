import Rosetta.Implementation

/-!
# A source at a budget, and the members of the source

AN OBJECT of the source is `Source t`: the source at a budget of `t` folds, whose total is
`2 ^ t`. It is a proposition with no field: an object is its budget.
THE MEMBERS are an enumeration (`Source.Member`): one constructor for each name of
`Source.Interface` that has a contract. A member's statement at a budget of `u` folds
(`Source.Member.stmt`) is the conjunction of the contracts of its name, each written as the type
of the implementation's contract (`type_of%`), read at `u` folds where the contract has a
variable for the folds. The two global contracts take no budget; their proof (`Source.Member.holds`) is the implementation's. The check that
every contract is read by the member of its name is `Conformance.lean`.
Declares: `Source`, `Source.Member`, `stmt`, `holds`.
-/
namespace Rosetta

/-- **A SOURCE AT A BUDGET** of `t` folds. An object is its budget: its methods are the
interface's members read at its own total, `2 ^ t` (`Source.Member.holds`) -/
class Source (t : ℕ) : Prop

/-- **THE MEMBERS OF THE SOURCE**: the names of `Source.Interface` that have a contract -/
inductive Source.Member : Type
  | iidEventsTotal
  | binaryTreeDepth
  | primeFactorsPerClass
  | primeClassAndFactorCovariance
  | entropyInFolds
  | binaryAddress
  | infoTransportIsIdentity
  | noShorterCode
  | onlyOneEquiv
  | dimensions

namespace Source.Member

/-- **A MEMBER'S STATEMENT**: the implementation contract's own type. A budget is an argument
only when the contract reads one; the two global contracts are propositions directly -/
def stmt : (m : Member) → match m with
    | .onlyOneEquiv | .infoTransportIsIdentity => Prop
    | _ => ℕ → Prop
  | .iidEventsTotal => fun u => type_of% (implementation.iidEventsTotal u)
  | .binaryTreeDepth => fun u => type_of% (implementation.binaryTreeDepth_spec u)
      ∧ type_of% (implementation.binaryTreeDepth_ofCost u)
  | .primeFactorsPerClass => fun u => type_of% (implementation.primeFactorsPerClass_spec u)
      ∧ type_of% (implementation.primeFactorsPerClass_units u)
  | .primeClassAndFactorCovariance => fun u =>
      type_of% (implementation.primeClassAndFactorCovariance (2 ^ u))
  | .entropyInFolds => fun u => type_of% (implementation.entropyInFolds_spec u)
  | .binaryAddress => fun u => type_of% (implementation.binaryAddress u)
  | .infoTransportIsIdentity => type_of% implementation.infoTransportIsIdentity
  | .noShorterCode => fun u => type_of% (implementation.noShorterCode u)
  | .onlyOneEquiv => type_of% implementation.onlyOneEquiv
  | .dimensions => fun u => type_of% (implementation.dimensions u)

/-- **EVERY MEMBER HOLDS** by its implementation contracts. Budgeted members read the source
at that budget; the two global members take neither a budget nor an unused source -/
theorem holds : (m : Member) → match m with
    | .onlyOneEquiv => stmt .onlyOneEquiv
    | .infoTransportIsIdentity => stmt .infoTransportIsIdentity
    | .iidEventsTotal => ∀ (u : ℕ) [Source u], stmt .iidEventsTotal u
    | .binaryTreeDepth => ∀ (u : ℕ) [Source u], stmt .binaryTreeDepth u
    | .primeFactorsPerClass => ∀ (u : ℕ) [Source u], stmt .primeFactorsPerClass u
    | .primeClassAndFactorCovariance => ∀ (u : ℕ) [Source u], stmt .primeClassAndFactorCovariance u
    | .entropyInFolds => ∀ (u : ℕ) [Source u], stmt .entropyInFolds u
    | .binaryAddress => ∀ (u : ℕ) [Source u], stmt .binaryAddress u
    | .noShorterCode => ∀ (u : ℕ) [Source u], stmt .noShorterCode u
    | .dimensions => ∀ (u : ℕ) [Source u], stmt .dimensions u
  | .iidEventsTotal => fun u _ => implementation.iidEventsTotal u
  | .binaryTreeDepth => fun u _ => ⟨implementation.binaryTreeDepth_spec u, implementation.binaryTreeDepth_ofCost u⟩
  | .primeFactorsPerClass => fun u _ => ⟨implementation.primeFactorsPerClass_spec u, implementation.primeFactorsPerClass_units u⟩
  | .primeClassAndFactorCovariance => fun u _ => implementation.primeClassAndFactorCovariance (2 ^ u)
  | .entropyInFolds => fun u _ => implementation.entropyInFolds_spec u
  | .binaryAddress => fun u _ => implementation.binaryAddress u
  | .infoTransportIsIdentity => implementation.infoTransportIsIdentity
  | .noShorterCode => fun u _ => implementation.noShorterCode u
  | .onlyOneEquiv => implementation.onlyOneEquiv
  | .dimensions => fun u _ => implementation.dimensions u

end Source.Member
end Rosetta
