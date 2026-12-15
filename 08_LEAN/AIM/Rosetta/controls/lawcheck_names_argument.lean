import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the law check (`lawcheck.lean`), clause NAMES
-- LINE: a definition that takes a stone as an argument (a theorem's binder is free)
-- REFUSED BY: law check NAMES: a constant read names a source or a stone outside a class of stones
-- LAWS: 
def Ctl.script : Rosetta.Script Rosetta.Stone.forms :=
  { name := "c", symbol := fun _ => "c", slot := fun _ => "c", says := fun _ => .produced }
def Ctl.read (C t : Nat) (_ : Rosetta.RosettaStone Ctl.script C t) : Nat := C -- WRONG
-- RIGHT: theorem Ctl.read (C t : Nat) (_ : Rosetta.RosettaStone Ctl.script C t) : C = C := rfl
