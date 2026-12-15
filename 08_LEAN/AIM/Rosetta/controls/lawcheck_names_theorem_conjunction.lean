import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the law check (`lawcheck.lean`), clause NAMES
-- LINE: a theorem whose statement sets a stone beside another statement
-- REFUSED BY: law check NAMES: a constant read names a source or a stone outside a class of stones
-- LAWS: 
def Ctl.script : Rosetta.Script Rosetta.Stone.forms :=
  { name := "c", symbol := fun _ => "c", slot := fun _ => "c", says := fun _ => .produced }
theorem Ctl.both (C t : Nat) : Rosetta.RosettaStone Ctl.script C t ∧ C = C + 0 := ⟨{}, rfl⟩ -- WRONG
-- RIGHT: theorem Ctl.both (C t : Nat) : Rosetta.RosettaStone Ctl.script C t := {}
