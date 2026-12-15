import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the law check (`lawcheck.lean`), clause FORMS
-- LINE: forms a package writes by the tactic `constructor`
-- REFUSED BY: law check FORMS: a constant read names the constructor of Rosetta.Forms
-- LAWS: 
inductive Ctl.W | a | b
def Ctl.forms : Rosetta.Forms Ctl.W Empty := by -- WRONG
  constructor -- WRONG
  case form => exact fun _ => .eq (.ref .b) (.mul (.num .flip) (.num .flip)) -- WRONG
  case budgetWord => exact .a -- WRONG
  case formsAreForms => intro k; rfl -- WRONG
-- RIGHT: def Ctl.forms : Rosetta.Forms Ctl.W Empty := Rosetta.Built.forms { words := [.a, .b], obj := fun _ => .budget, budgetWord := .a }
def Ctl.script : Rosetta.Script Ctl.forms :=
  { name := "c", symbol := fun _ => "a made-up word", slot := nofun, says := fun _ => .produced }
theorem Ctl.stone : Rosetta.RosettaStone Ctl.script 3 5 := {}
