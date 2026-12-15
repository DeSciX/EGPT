import Lean.Elab.Command
import Rosetta.Source
import Rosetta.InterfaceNames

/-!
# The conformance check: a check of the build

It reads an interface (a structure), the enumeration of its members and the theorem that proves
every member's statement by cases on the member. The member a contract belongs to is
`InterfaceNames.lean::memberOfContract`. The build stops when:
* NO CONTRACT: a member has the name of no contract;
* OTHER NAME: a member's case reads a contract that is not of its name;
* NOT READ: a contract of a member's name is not read by that member's case;
* NO MEMBER: a contract's name is the name of no member.
It prints, on its line `conformance reads:`, the contracts each member's case reads
(`tools/doc_lists.py --conformance` holds the documents' own reading to that line).
Declares: `conformance`.
-/
-- web:skip-begin (a check of the build, no statement of the library)
namespace Rosetta
open Lean Elab Command Meta

/-- the conformance check, on an interface, the enumeration of its members and the theorem that
proves each member's statement -/
def conformance (iface member holds : Name) : CommandElabM Unit := do
  let env ← getEnv
  unless isStructure env iface do throwError "conformance: {iface} is not a structure"
  let mut contracts : Array Name := #[]
  for f in getStructureFields env iface do
    let some info := env.find? (iface ++ f) | throwError "conformance: {iface ++ f} is missing"
    if ← liftTermElabM <| forallTelescope info.type fun _ b => isProp b then
      contracts := contracts.push f
  let some (.inductInfo mi) := env.find? member
    | throwError "conformance: {member} is not an inductive type"
  let some (.thmInfo hv) := env.find? holds | throwError "conformance: {holds} is not a theorem"
  let mut reads : Array String := #[]
  for m in mi.ctors do
    let name := m.componentsRev.head!
    -- the member's own case of the proof: the proof at the constructor, its match reduced
    let used ← liftTermElabM <| lambdaTelescope (mkApp hv.value (mkConst m)).headBeta fun _ b => do
      let b ← whnfCore b
      return b.getUsedConstants.filterMap fun c =>
        if c.getPrefix == iface && contracts.contains c.componentsRev.head! then
          some c.componentsRev.head! else none
    reads := reads.push s!"{name}: {", ".intercalate (used.toList.map (·.toString))}"
    unless contracts.any (memberOfContract · == name) do
      throwError "conformance NO CONTRACT: the member {m} has the name of no contract of {iface}"
    for c in used do
      unless memberOfContract c == name do
        throwError "conformance OTHER NAME: the member {m} reads the contract {c}, which is not a contract of its name"
    for c in contracts do
      if memberOfContract c == name && !used.contains c then
        throwError "conformance NOT READ: the contract {c} of {iface} is not read by its member {m}"
  for c in contracts do
    unless mi.ctors.contains (member ++ memberOfContract c) do
      throwError "conformance NO MEMBER: the contract {c} of {iface} is read by no member of {member}"
  logInfo m!"conformance reads: {"; ".intercalate reads.toList}"
  logInfo m!"conformance: {contracts.size} contracts of {iface}; {mi.ctors.length} members of {member}; each contract is read by the member of its name and by no other"

run_cmd conformance ``Rosetta.Source.Interface ``Rosetta.Source.Member ``Rosetta.Source.Member.holds
end Rosetta
-- web:skip-end
