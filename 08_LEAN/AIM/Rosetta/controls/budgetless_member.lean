import Rosetta
-- CHECK: the Lean type checker, budgetless `Source.Member.stmt`
-- LINE: a budget supplied to the global onlyOneEquiv contract
-- REFUSED BY: Function expected
example : Rosetta.Source.Member.stmt .onlyOneEquiv 7 := by exact Rosetta.Source.Member.holds .onlyOneEquiv -- WRONG
-- RIGHT: example : Rosetta.Source.Member.stmt .onlyOneEquiv := Rosetta.Source.Member.holds .onlyOneEquiv
