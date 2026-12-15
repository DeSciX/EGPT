import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the conformance check (`Rosetta/Conformance.lean::conformance`), clause NOT READ
-- LINE: a member whose proof leaves out a contract of its name
-- REFUSED BY: conformance NOT READ: the contract a_more of Ctl.I is not read by its member Ctl.M.a
namespace Ctl
structure I where
  a : Nat → Nat
  a_spec : ∀ y : Nat, y = y
  a_more : ∀ y : Nat, y = y
def impl : I := ⟨id, fun _ => rfl, fun _ => rfl⟩
inductive M | a
def M.stmt : M → Nat → Prop
  | .a, u => type_of% (impl.a_spec u) ∧ type_of% (impl.a_more u)
theorem M.holds : ∀ (m : M) (u : Nat), m.stmt u
  | .a, u => ⟨impl.a_spec u, rfl⟩ -- WRONG
  -- RIGHT: | .a, u => ⟨impl.a_spec u, impl.a_more u⟩
end Ctl
open Rosetta in
run_cmd conformance ``Ctl.I ``Ctl.M ``Ctl.M.holds
