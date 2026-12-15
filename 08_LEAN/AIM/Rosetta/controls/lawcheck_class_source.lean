import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the law check (`lawcheck.lean`), clause CLASS
-- LINE: a structure that extends the source, with a field of its own
-- REFUSED BY: law check CLASS: a type read names a source or a stone and is not a class of stones
-- LAWS: 
structure Ctl.Mine (C t : Nat) : Prop extends Rosetta.Source (C * t) where -- WRONG
  extra : C = C + 0 -- WRONG
-- RIGHT: structure Ctl.Mine (C t : Nat) : Prop extends Rosetta.Source (C * t)
