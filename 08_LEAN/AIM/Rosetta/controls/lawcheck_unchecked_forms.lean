import Lean.Elab.Command
import Rosetta
-- CHECK: the law check and axiom audit, shared kernel recheck (`read.lean::RosettaCheck.checkKernel`)
-- LINE: a declaration inserted without kernel checking, with a body of the wrong type
-- REFUSED BY: kernel audit TYPE/VALUE:
-- LAWS:
set_option debug.skipKernelTC true in -- WRONG
run_cmd Lean.Elab.Command.liftTermElabM do -- WRONG
  let ty ← Lean.Elab.Term.elabTerm (← `(Rosetta.Forms Empty Empty)) none -- WRONG
  let value ← Lean.Elab.Term.elabTerm (← `(Rosetta.Stone.forms)) none -- WRONG
  Lean.Elab.Term.synthesizeSyntheticMVarsNoPostponing -- WRONG
  Lean.addDecl (.defnDecl { name := `Ctl.bad, levelParams := [], type := ← Lean.instantiateMVars ty, value := ← Lean.instantiateMVars value, hints := .abbrev, safety := .safe }) -- WRONG
-- RIGHT: theorem Ctl.good : (4 : Nat) = 4 := rfl
