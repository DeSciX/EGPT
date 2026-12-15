import Lean.Elab.Command
import Rosetta.Stone
import Rosetta.Source
import Rosetta.InterfaceNames

/-!
# The term check: a check of the build

It reads the enumeration of a stone's terms, an interface (a structure) and the enumeration of
the interface's members. The build stops, by the clause NO NAME, when a term has the name of no
signature of the interface, no member, and no definition derived on the interface
(`InterfaceNames.lean::derivedOn`).
Declares: `termCheck`.
-/
-- web:skip-begin (a check of the build, no statement of the library)
namespace Rosetta
open Lean Elab Command Meta

/-- the term check, on the enumeration of the terms, the interface and the enumeration of its
members -/
def termCheck (terms iface member : Name) : CommandElabM Unit := do
  let env ← getEnv
  let some (.inductInfo ti) := env.find? terms
    | throwError "term check: {terms} is not an inductive type"
  unless isStructure env iface do throwError "term check: {iface} is not a structure"
  let some (.inductInfo mi) := env.find? member
    | throwError "term check: {member} is not an inductive type"
  let fields := getStructureFields env iface
  let mut kinds : Array String := #[]
  for c in ti.ctors do
    let name := c.componentsRev.head!
    if mi.ctors.contains (member ++ name) then
      kinds := kinds.push s!"{name}: a member"
    else if fields.contains name then
      kinds := kinds.push s!"{name}: a signature"
    else if derivedOn env iface name then
      kinds := kinds.push s!"{name}: a derived definition"
    else
      throwError "term check NO NAME: the term {c} is the name of no signature, member or derived definition of {iface}"
  logInfo m!"term check: {ti.ctors.length} terms of {terms}, each a name of {iface}: {kinds}"

run_cmd termCheck ``Rosetta.Stone.Term ``Rosetta.Source.Interface ``Rosetta.Source.Member
end Rosetta
-- web:skip-end
