import Lean.Elab.Command
import Rosetta
-- CHECK: Rosetta/RowCheck.lean::checkRowBoard
-- LINE: using the weight again as the class reading
-- REFUSED BY: row check POSITION
open Rosetta
def Ctl.board (R : Type) [CommRing R] (row : List Nat) : List (R × R) :=
  row.zipIdx.map fun p => ((p.1 : R), (p.1 : R)) -- WRONG
  -- RIGHT: Board.ofRow R row
run_cmd checkRowBoard ``Ctl.board
