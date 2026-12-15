import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the law check (`lawcheck.lean`), clause NAMESPACE
-- LINE: a declaration of a package in a namespace of the framework, under a component that opens with `_`
-- REFUSED BY: law check NAMESPACE: a constant read stands in a namespace of the framework
-- LAWS: 
def Rosetta._mine.Source.extra : Nat := 1 -- WRONG
-- RIGHT: def Ctl._mine.Source.extra : Nat := 1
