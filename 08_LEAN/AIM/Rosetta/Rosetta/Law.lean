import Rosetta.Source

/-!
# A law: the members of the source it draws

A law is its list of members (`Source.Member`); its statement at a budget is their statements
there, together, and it holds from any object of the source at that budget.
Declares: `Source.Law`, `MembersStmt`, `membersHold`.
-/

namespace Rosetta

/-- **A LAW OF THE SOURCE**: the members of the source the law draws -/
structure Source.Law where
  /-- the members of the source the law draws -/
  members : List Source.Member

namespace Source.Law

/-- the statements of the law's members at a budget of `u` folds, together -/
def MembersStmt (L : Source.Law) (u : ℕ) : Prop :=
  together (L.members.map fun
    | .iidEventsTotal => Source.Member.stmt .iidEventsTotal u
    | .binaryTreeDepth => Source.Member.stmt .binaryTreeDepth u
    | .primeFactorsPerClass => Source.Member.stmt .primeFactorsPerClass u
    | .primeClassAndFactorCovariance => Source.Member.stmt .primeClassAndFactorCovariance u
    | .entropyInFolds => Source.Member.stmt .entropyInFolds u
    | .binaryAddress => Source.Member.stmt .binaryAddress u
    | .infoTransportIsIdentity => Source.Member.stmt .infoTransportIsIdentity
    | .noShorterCode => Source.Member.stmt .noShorterCode u
    | .onlyOneEquiv => Source.Member.stmt .onlyOneEquiv
    | .dimensions => Source.Member.stmt .dimensions u)

/-- every member the law lists holds at the budget, from any object there: each by its own
`Source.Member.holds` -/
theorem membersHold (L : Source.Law) (u : ℕ) [Source u] : L.MembersStmt u :=
  together_map (α := Source.Member) (fun
    | .iidEventsTotal => Source.Member.stmt .iidEventsTotal u
    | .binaryTreeDepth => Source.Member.stmt .binaryTreeDepth u
    | .primeFactorsPerClass => Source.Member.stmt .primeFactorsPerClass u
    | .primeClassAndFactorCovariance => Source.Member.stmt .primeClassAndFactorCovariance u
    | .entropyInFolds => Source.Member.stmt .entropyInFolds u
    | .binaryAddress => Source.Member.stmt .binaryAddress u
    | .infoTransportIsIdentity => Source.Member.stmt .infoTransportIsIdentity
    | .noShorterCode => Source.Member.stmt .noShorterCode u
    | .onlyOneEquiv => Source.Member.stmt .onlyOneEquiv
    | .dimensions => Source.Member.stmt .dimensions u) (fun
    | .iidEventsTotal => Source.Member.holds .iidEventsTotal u
    | .binaryTreeDepth => Source.Member.holds .binaryTreeDepth u
    | .primeFactorsPerClass => Source.Member.holds .primeFactorsPerClass u
    | .primeClassAndFactorCovariance => Source.Member.holds .primeClassAndFactorCovariance u
    | .entropyInFolds => Source.Member.holds .entropyInFolds u
    | .binaryAddress => Source.Member.holds .binaryAddress u
    | .infoTransportIsIdentity => Source.Member.holds .infoTransportIsIdentity
    | .noShorterCode => Source.Member.holds .noShorterCode u
    | .onlyOneEquiv => Source.Member.holds .onlyOneEquiv
    | .dimensions => Source.Member.holds .dimensions u) L.members

end Source.Law
end Rosetta
