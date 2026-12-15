import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the conformance check (`Rosetta/Conformance.lean::conformance`), clause NO CONTRACT
-- LINE: a member of the source with the name of no contract of the interface
-- REFUSED BY: conformance NO CONTRACT: the member Ctl.M.z has the name of no contract of Ctl.I
namespace Ctl
structure I where
  a : Nat → Nat
  a_spec : ∀ y : Nat, y = y
def impl : I := ⟨id, fun _ => rfl⟩
inductive M | a | z -- WRONG
-- RIGHT: inductive M | a
def M.stmt : M → Nat → Prop
  | .a, u => type_of% (impl.a_spec u)
  | .z, _ => True -- WRONG
theorem M.holds : ∀ (m : M) (u : Nat), m.stmt u
  | .a, u => impl.a_spec u
  | .z, _ => trivial -- WRONG
end Ctl
open Rosetta in
run_cmd conformance ``Ctl.I ``Ctl.M ``Ctl.M.holds
