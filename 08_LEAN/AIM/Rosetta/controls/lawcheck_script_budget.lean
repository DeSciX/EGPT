import Lean.Elab.Command
import Rosetta
-- CHECK: the law check (`lawcheck.lean`), clause CLASS
-- LINE: a script depending on dimensions
-- REFUSED BY: law check CLASS: a type read names a source or a stone and is not a class of stones
-- LAWS: 
def Ctl.script : Rosetta.Script Rosetta.Stone.forms :=
  { name := "c", symbol := fun _ => "c", slot := fun _ => "c", says := fun _ => .produced }
def Ctl.scriptAt (_ : Nat) := Ctl.script
structure Ctl.X (C t : Nat) : Prop extends Rosetta.RosettaStone (Ctl.scriptAt C) C t -- WRONG
-- RIGHT: structure Ctl.X (C t : Nat) : Prop extends Rosetta.RosettaStone Ctl.script C t
