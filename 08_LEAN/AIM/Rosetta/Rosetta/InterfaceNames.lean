import Lean.Elab.Command

/-!
# The names of an interface, as the checks of the build read them

THIS FILE'S ONE JOB is the two rules about an interface's names that more than one check of the
build reads; it is no check. THE MEMBER A CONTRACT BELONGS TO (`memberOfContract`): a contract
`x_y` belongs to the member `x`; a contract with no `_` is the member of its own name. WHAT A
DERIVED DEFINITION IS (`derivedOn`): a definition `<interface>.<name>` that is no field. They are
called by `Conformance.lean::conformance`, `TermCheck.lean::termCheck` and
`FormCheck.lean::formCheck`.
Declares: `memberOfContract`, `derivedOn`.
-/
-- web:skip-begin (read by the checks of the build, no statement of the library)
namespace Rosetta
open Lean

/-- **THE MEMBER A CONTRACT BELONGS TO**, by the contract's name: what stands before its first
`_`, or the whole name when it has none -/
def memberOfContract (c : Name) : Name := Name.mkSimple ((c.toString.splitOn "_").headD "")

/-- **A DEFINITION DERIVED ON AN INTERFACE**: `<interface>.<name>` is a definition, and `name`
is no field of the interface -/
def derivedOn (env : Environment) (iface name : Name) : Bool :=
  !(getStructureFields env iface).contains name && (env.find? (iface ++ name)).any (· matches .defnInfo _)

end Rosetta
-- web:skip-end
