import Lean.Elab.Command
import Rosetta
-- CHECK: the law check (`lawcheck.lean`), clause CLASS
-- LINE: dimensions changed before passing to the parent
-- REFUSED BY: law check CLASS: a type read names a source or a stone and is not a class of stones
-- LAWS: 
def Ctl.script : Rosetta.Script Rosetta.Stone.forms :=
  { name := "c", symbol := fun _ => "c", slot := fun _ => "c", says := fun _ => .produced }
structure Ctl.X (C t : Nat) : Prop extends Rosetta.RosettaStone Ctl.script (C * 1000 + 3) t -- WRONG
-- RIGHT: structure Ctl.X (C t : Nat) : Prop extends Rosetta.RosettaStone Ctl.script C t
