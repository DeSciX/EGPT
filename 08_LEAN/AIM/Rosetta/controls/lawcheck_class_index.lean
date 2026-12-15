import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the law check (`lawcheck.lean`), clause CLASS
-- LINE: an inductive family whose one constructor holds a stone, with a statement as its index
-- REFUSED BY: law check CLASS: a type read names a source or a stone and is not a class of stones
-- LAWS: 
def Ctl.script : Rosetta.Script Rosetta.Stone.forms :=
  { name := "c", symbol := fun _ => "c", slot := fun _ => "c", says := fun _ => .produced }
inductive Ctl.Fam (C t : Nat) : (C + t = t + C) → Prop -- WRONG
  | mk (h : C + t = t + C) : Rosetta.RosettaStone Ctl.script C t → Ctl.Fam C t h -- WRONG
theorem Ctl.fam : Ctl.Fam 3 5 (Nat.add_comm 3 5) := .mk _ {} -- WRONG
-- RIGHT: structure Ctl.Fam (C t : Nat) : Prop extends Rosetta.RosettaStone Ctl.script C t
-- RIGHT: theorem Ctl.fam : Ctl.Fam 3 5 := {}
