import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the axiom audit (`axioms.lean`), after the law check (`lawcheck.lean`) has read the same file and passed
-- LINE: forms held in a pair and assumed by an axiom in a namespace that is not the package's
-- REFUSED BY: AXIOM Other.pair: [Other.pair]
-- LAWS: 
inductive Ctl.W | a | b
axiom Other.pair : Rosetta.Forms Ctl.W Empty × Nat -- WRONG
def Other.script : Rosetta.Script Other.pair.1 := { name := "c", symbol := fun _ => "c", slot := nofun, says := fun _ => .produced } -- WRONG
-- RIGHT: def Other.forms : Rosetta.Forms Ctl.W Empty := Rosetta.Built.forms { words := [.a, .b], obj := fun _ => .budget, budgetWord := .a }
-- RIGHT: def Other.script : Rosetta.Script Other.forms := { name := "c", symbol := fun _ => "c", slot := nofun, says := fun _ => .produced }
theorem Other.stone : Rosetta.RosettaStone Other.script 3 5 := {}
