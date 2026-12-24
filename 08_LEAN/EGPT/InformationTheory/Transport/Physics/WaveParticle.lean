-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Physics.WaveParticle
public import InformationTheory.Physics.UniformSystems

/-!
# Transport of `InformationTheory.Physics.WaveParticle`

`waveParticleDualityDisproved` (core, free of choice) codes the Bose–Einstein states as multisets,
`SymFin N M`. This file reads it on the occupancy vectors `OmegaUD N M`, across
`udStateEquivMultiset : OmegaUD N M ≃ SymFin N M` (`Physics/UniformSystems.lean`). `OmegaUD` is a
subtype cut out by a `Finset.univ` sum over `Fin N`, which depends on `Classical.choice`, so this
corollary does too, by its statement.

## Declarations

* `waveParticleDualityDisproved_omegaUD` -- the same statement over `OmegaUD N M`.
-/

@[expose] public section

set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.unusedVariables false

namespace InformationTheory.Physics.WaveParticle

open InformationTheory InformationTheory.Physics.UniformSystems

/-- `waveParticleDualityDisproved` on the occupancy vectors: the Bose–Einstein states of `M`
quanta in `N` modes, as `OmegaUD N M`, are coded injectively by programs of length
`ceilLog2 (Nat.multichoose N M)`. The code is the core code after `udStateEquivMultiset`. -/
theorem waveParticleDualityDisproved_omegaUD (N M : ℕ) :
    ∃ code : OmegaUD N M → ComputerProgram, Function.Injective code ∧
      ∀ s, (code s).length = ceilLog2 (Nat.multichoose N M) :=
  let ⟨code, hinj, hlen⟩ := waveParticleDualityDisproved N M
  ⟨fun q => code (udStateEquivMultiset N M q), hinj.comp (udStateEquivMultiset N M).injective,
    fun q => hlen _⟩

end InformationTheory.Physics.WaveParticle
