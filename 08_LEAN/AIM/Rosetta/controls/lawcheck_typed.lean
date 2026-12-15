import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the law check (`lawcheck.lean`), clause TYPED
-- LINE: a name given as a law that is neither a `Source.Law` nor a `Built`
-- REFUSED BY: law check TYPED: Ctl.law is neither a `Source.Law` nor a `Built`
-- LAWS: Ctl.law
def Ctl.law : Nat := 0 -- WRONG
-- RIGHT: def Ctl.law : Rosetta.Built Unit := { words := [()], obj := fun _ => .budget, budgetWord := () }
