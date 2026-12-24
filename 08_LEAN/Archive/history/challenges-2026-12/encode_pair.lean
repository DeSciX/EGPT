import InformationTheory.Complexity.CNF
open InformationTheory
def cnfA : SyntacticCNF 1 := [[⟨0, false⟩]]
def cnfB : SyntacticCNF 1 := [[], []]
example : encodeCNF cnfA = encodeCNF cnfB := rfl
example : cnfA ≠ cnfB := by decide
#eval encodeCNF cnfA
#eval encodeCNF cnfB
#eval (evalCNF cnfA (Vector.replicate 1 false), evalCNF cnfB (Vector.replicate 1 false))
