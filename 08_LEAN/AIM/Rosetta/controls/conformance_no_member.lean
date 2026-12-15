import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the conformance check (`Rosetta/Conformance.lean::conformance`), clause NO MEMBER
-- LINE: a contract of the interface with the name of no member
-- REFUSED BY: conformance NO MEMBER: the contract c of Ctl.I is read by no member of Ctl.M
namespace Ctl
structure I where
  a : Nat → Nat
  a_spec : ∀ y : Nat, y = y
  c : ∀ y : Nat, y = y -- WRONG
def impl : I := ⟨id, fun _ => rfl, fun _ => rfl⟩ -- WRONG
-- RIGHT: def impl : I := ⟨id, fun _ => rfl⟩
inductive M | a
def M.stmt : M → Nat → Prop
  | .a, u => type_of% (impl.a_spec u)
theorem M.holds : ∀ (m : M) (u : Nat), m.stmt u
  | .a, u => impl.a_spec u
end Ctl
open Rosetta in
run_cmd conformance ``Ctl.I ``Ctl.M ``Ctl.M.holds
