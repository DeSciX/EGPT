import Lean.Elab.Command
import Rosetta
/-! A control of the gate. `tools/controls.sh` runs this file and its twin (the lines marked WRONG
removed, the lines marked RIGHT restored); `tools/doc_lists.py` writes its row of `PLAYBOOK.md`
(the block `controls`) from the lines CHECK, LINE and REFUSED BY below. -/
-- CHECK: the axiom audit (`axioms.lean`), after the law check (`lawcheck.lean`) has read the same file and passed
-- LINE: forms held in a pair and assumed by an axiom whose name has a component that opens with `_`
-- REFUSED BY: AXIOM Ctl._h.pair: [Ctl._h.pair]
-- LAWS: 
inductive Ctl.W | a | b
axiom Ctl._h.pair : Rosetta.Forms Ctl.W Empty × Nat -- WRONG
def Ctl._h.script : Rosetta.Script Ctl._h.pair.1 := { name := "c", symbol := fun _ => "c", slot := nofun, says := fun _ => .produced } -- WRONG
-- RIGHT: def Ctl._h.forms : Rosetta.Forms Ctl.W Empty := Rosetta.Built.forms { words := [.a, .b], obj := fun _ => .budget, budgetWord := .a }
-- RIGHT: def Ctl._h.script : Rosetta.Script Ctl._h.forms := { name := "c", symbol := fun _ => "c", slot := nofun, says := fun _ => .produced }
theorem Ctl._h.stone : Rosetta.RosettaStone Ctl._h.script 3 5 := {}
