import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the law check (`lawcheck.lean`), clause CLASS
-- LINE: a source as an instance argument of a structure that has a field
-- REFUSED BY: law check CLASS: a type read names a source or a stone and is not a class of stones
-- LAWS: 
structure Ctl.Arg (C t : Nat) [Rosetta.Source (C * t)] : Prop where -- WRONG
-- RIGHT: structure Ctl.Arg (C t : Nat) : Prop where
  extra : C = C + 0
