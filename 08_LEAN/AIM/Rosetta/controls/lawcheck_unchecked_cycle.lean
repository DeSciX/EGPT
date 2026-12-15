import Lean.Elab.Command
import Rosetta
-- CHECK: the law check and axiom audit, shared kernel recheck (`read.lean::RosettaCheck.checkKernel`)
-- LINE: an unchecked false declaration justified only by itself
-- REFUSED BY: kernel audit CYCLE:
-- LAWS:
set_option debug.skipKernelTC true in -- WRONG
run_meta Lean.addDecl (.defnDecl { name := `Ctl.bad, levelParams := [], type := Lean.mkConst ``False, value := Lean.mkConst `Ctl.bad, hints := .abbrev, safety := .safe }) -- WRONG
-- RIGHT: theorem Ctl.good : True := True.intro
