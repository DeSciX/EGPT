import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the law check (`lawcheck.lean`), clause FORMS
-- LINE: a constant of the forms' type that is neither the stone's forms nor written by `Built.forms`
-- REFUSED BY: law check FORMS: a constant read of the type Rosetta.Forms is neither Rosetta.Stone.forms nor written by Rosetta.Built.forms
-- LAWS: 
def Ctl.forms : Rosetta.Forms Rosetta.Stone.Term Rosetta.Stone.Slot := id Rosetta.Stone.forms -- WRONG
-- RIGHT: def Ctl.forms : Rosetta.Forms Rosetta.Stone.Term Rosetta.Stone.Slot := Rosetta.Stone.forms
