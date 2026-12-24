-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Complexity.CNFIsStation
public import InformationTheory.Complexity.UTM

/-!
# Transport of `LongWay.Complexity.CNFIsStation`

The reading of the formula's tape through the UTM's time complexity. `time_tape` is free of
choice, as is its owner `timeComplexity_eq_length`, but it reads `Complexity.UTM`, which is not a
core module, so this one line sits here; the core file states the tape's length
(`CNFIsStation.tape_length`).
-/

@[expose] public section

namespace InformationTheory
namespace CNFIsStation

variable {k : ℕ}

/-- (K3) the time complexity of the formula's tape is the header plus the tape station's total
(`timeComplexity_eq_length`, the owner, with `tape_length`) -/
theorem time_tape (cnf : SyntacticCNF k) :
    timeComplexity (cnfAsProgram cnf) = (k + 2) + (tapeStation cnf).total := by
  rw [timeComplexity_eq_length, tape_length]

end CNFIsStation
end InformationTheory
