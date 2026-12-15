import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the law check (`lawcheck.lean`), clause NAMES
-- LINE: a definition of the package that sets a stone beside another statement, and the theorem that proves it
-- REFUSED BY: law check NAMES: a constant read names a source or a stone outside a class of stones
-- LAWS: 
def Ctl.script : Rosetta.Script Rosetta.Stone.forms :=
  { name := "c", symbol := fun _ => "c", slot := fun _ => "c", says := fun _ => .produced }
def Ctl.Both (C t : Nat) : Prop := Rosetta.RosettaStone Ctl.script C t ∧ C = C + 0 -- WRONG
theorem Ctl.k1 : Ctl.Both 3 5 := ⟨{}, rfl⟩ -- WRONG
-- RIGHT: theorem Ctl.k1 : Rosetta.RosettaStone Ctl.script 3 5 := {}
