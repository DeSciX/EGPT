import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the compiler, on the private constructor of `Rosetta/Forms.lean::Forms`
-- LINE: forms a package writes by the structure's fields
-- REFUSED BY: constructor for `Rosetta.Forms` is marked as private
namespace Ctl
inductive W | a | b
def forms : Rosetta.Forms W Empty := { form := fun _ => .ref .a, budgetWord := .a, formsAreForms := fun _ => rfl } -- WRONG
-- RIGHT: def forms : Rosetta.Forms W Empty := Rosetta.Built.forms { words := [.a, .b], obj := fun _ => .budget, budgetWord := .a }
def script : Rosetta.Script forms :=
  { name := "c", symbol := fun _ => "c", slot := nofun, says := fun _ => .produced }
theorem stone : Rosetta.RosettaStone script 3 5 := {}
end Ctl
