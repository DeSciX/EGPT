import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the conformance check (`Rosetta/Conformance.lean::conformance`), clause OTHER NAME
-- LINE: a member whose proof reads a contract of another name
-- REFUSED BY: conformance OTHER NAME: the member Ctl.M.b reads the contract a_spec
namespace Ctl
structure I where
  a : Nat → Nat
  a_spec : ∀ y : Nat, y = y
  b : ∀ y : Nat, y = y
def impl : I := ⟨id, fun _ => rfl, fun _ => rfl⟩
inductive M | a | b
def M.stmt : M → Nat → Prop
  | .a, u => type_of% (impl.a_spec u)
  | .b, u => type_of% (impl.b u)
theorem M.holds : ∀ (m : M) (u : Nat), m.stmt u
  | .a, u => impl.a_spec u
  | .b, u => impl.a_spec u -- WRONG
  -- RIGHT: | .b, u => impl.b u
end Ctl
open Rosetta in
run_cmd conformance ``Ctl.I ``Ctl.M ``Ctl.M.holds
