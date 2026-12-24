# PPNP (archived)

The earlier `PPNP` library, moved here from `Lean/PPNP/` and `Lean/PPNP.lean`. Its imports now name the Archive modules (`Archive.*`, `Archive.PPNP.*`). It is not imported by `Lean/Archive.lean`, no lake target builds it, and it is not part of the core.

Each file is superseded by a core capstone:

| File | Superseded by (core) |
|---|---|
| `Proofs/EGPT_PequalsNP.lean` (`P`, `L_SAT_in_P`, `P_eq_NP : P = NP_def`) | `InformationTheory.P_eq_NP : P_def = NP_def` (`Lean/EGPT/InformationTheory/Complexity/SetRFL.lean`) and `InformationTheory.P_eq_NP_info : P = NP` (`Complexity/PPNP.lean`). The core states P = NP in these two pairings, not as `P = NP_def` |
| `Proofs/WaveParticleDualityDisproved.lean` | `InformationTheory.Physics.WaveParticle.waveParticleDualityDisproved` (`Physics/WaveParticle.lean`): an injective code of length `ceilLog2 (Nat.multichoose N M)` for every `N M` |
| `Proofs/Rota_All_Entropy_Is_Shannon_Entropy.lean`, `Proofs/RET_Sketch.lean` | `InformationTheory.rota_all_entropy_scaled_shannon` and `entropy_of_fair_coin_is_one_bit` (`EntropyNumber/RotaEntropy.lean`) |
| `Proofs/EGPTNumberSystem.lean` | `InformationTheory.entropyNatEquivNat` (`EntropyNumber/Basic.lean`), `Nat_L` (`EntropyNumber/Hierarchy.lean`), `entropyRealEquivReal` (`Transport/EntropyNumber/Real.lean`) |
| `Dev/Dev.lean` | `fta_via_information` (`Transport/EntropyNumber/LFTA.lean`), `entropy_uniform_logb_factorization`, `total_entropy_from_classes_eq_shannon_formula`, `primeGenerator` (`EntropyNumber/RotaEntropy.lean`), `factorial_information_decomposition`, `factorial_information_increment` (`Transport/EntropyNumber/PrimeAtoms.lean`) |
| `Dev/scratch.lean` | `shannonEntropyNNReal_maxUniform` (`Entropy/Concrete.lean`) for its one theorem; its other definitions are work-in-progress constructions with no counterpart |
