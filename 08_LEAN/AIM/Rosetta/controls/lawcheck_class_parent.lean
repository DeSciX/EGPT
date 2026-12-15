import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the law check (`lawcheck.lean`), clause CLASS
-- LINE: a class derived from a class derived from the stone, with a field of its own
-- REFUSED BY: law check CLASS: a type read names a source or a stone and is not a class of stones
-- LAWS: 
def Ctl.script : Rosetta.Script Rosetta.Stone.forms :=
  { name := "c", symbol := fun _ => "c", slot := fun _ => "c", says := fun _ => .produced }
structure Ctl.Mid (C t : Nat) : Prop extends Rosetta.RosettaStone Ctl.script C t
structure Ctl.Grand (C t : Nat) : Prop extends Ctl.Mid C t where -- WRONG
  extra : C = C -- WRONG
-- RIGHT: structure Ctl.Grand (C t : Nat) : Prop extends Ctl.Mid C t
