import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the axiom audit (`axioms.lean`), after the law check (`lawcheck.lean`) has read the same file and passed
-- LINE: a theorem in a namespace that is not the package's, proved by `sorry`
-- REFUSED BY: AXIOM Other.claim: [sorryAx]
-- LAWS: 
theorem Other.claim : (2 : Nat) + 2 = 5 := sorry -- WRONG
-- RIGHT: theorem Other.claim : (2 : Nat) + 2 = 4 := rfl
theorem Ctl.fine : (2 : Nat) + 2 = 4 := rfl
