import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the law check (`lawcheck.lean`), clause CLASS
-- LINE: a class derived from the source that takes a hypothesis as a parameter
-- REFUSED BY: law check CLASS: a type read names a source or a stone and is not a class of stones
-- LAWS: 
structure Ctl.S (t : Nat) (h : t + 0 = t) : Prop extends Rosetta.Source t -- WRONG
theorem Ctl.s : Ctl.S 5 rfl := {} -- WRONG
-- RIGHT: structure Ctl.S (t : Nat) : Prop extends Rosetta.Source t
-- RIGHT: theorem Ctl.s : Ctl.S 5 := {}
