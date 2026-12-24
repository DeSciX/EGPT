-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Source.ShortestCode
public import InformationTheory.Entropy.SourceCoding
import LongWay.Source.PopulationDrift

/-!
# The shortest code, tied to the real-valued source coding theorem (not core)

(D4) At whole-bit entropy, the real-valued theorems of `Entropy/SourceCoding.lean` read the
budget of `ShortestCode`: for every program, the Shannon entropy of the system the listing of depth
`complexity` tells apart is the program's information (`invSCT_entropy_of_program` at
`TwoStages.allAddr_length`), the source recovered from the program has that entropy
(`program_source_complexity_matches`, which is `ISCT_SCT_inverse_for_integer_entropy` at the
complexity), and that source is `complexity` fair sub-samples (`shortestCode_tie`).

EXCHANGE. The integer hook `sourceToEntropyNat` counts the same source by its choices, not its
sub-samples: on a fair source of `m` sub-samples (`p = q = 1`, two choices each) it returns
`m · 2`, the sample's `sample_size_num_choices` (`computableEntropyCeil_fair`,
`sourceToEntropyNat_exchange`); `sourceCodingForward` returns `m`. Rate: two choices per
sub-sample, both sides shown.

This file uses Mathlib's reals; it is outside the core.
-/

@[expose] public section

namespace InformationTheory
namespace ShortestCode

/-- **THE TIE (D4).** For every program: the Shannon entropy of the system the listing of depth
`complexity` tells apart is the program's information; the source recovered from the program has
that information; and that source is `complexity` fair sub-samples. -/
theorem shortestCode_tie (prog : ComputationalDescription) :
    shannonEntropyOfSystem (TwoStages.allAddr prog.complexity).length = programToEntropy prog ∧
    sourceCodingForward (programToSource prog) = programToEntropy prog ∧
    (programToSource prog).num_sub_samples = prog.complexity := by
  refine ⟨?_, program_source_complexity_matches prog, ?_⟩
  · rw [TwoStages.allAddr_length]
    exact invSCT_entropy_of_program prog
  · show Nat.ceil ((prog.complexity : ℕ) : ℝ) = prog.complexity
    exact Nat.ceil_natCast _

/-- the integer hook on a fair source of `m` sub-samples counts `m · 2` choices -/
theorem computableEntropyCeil_fair (m : ℕ) : computableEntropyCeil 1 1 m = m * 2 := by
  have hP : isPowerOfTwo_C (2 ^ (m * 2)) = true := by
    unfold isPowerOfTwo_C
    rw [ite_eq_right (Nat.pos_iff_ne_zero.1 (Nat.two_pow_pos _))]
    apply decide_eq_true
    show (2 ^ (m * 2)) &&& (2 ^ (m * 2) - 1) = 0
    -- bit by bit: `2^(m*2)` has only bit `m*2`, and `2^(m*2) - 1 < 2^(m*2)` lacks that bit
    apply Nat.eq_of_testBit_eq
    intro i
    rw [Nat.testBit_and, Nat.testBit_two_pow, Nat.zero_testBit]
    by_cases h : m * 2 = i
    · have hlt : 2 ^ (m * 2) - 1 < 2 ^ i := by
        rw [← h]
        exact Nat.sub_lt (Nat.two_pow_pos _) Nat.one_pos
      rw [decide_eq_true h, Nat.testBit_lt_two_pow hlt]
      rfl
    · rw [decide_eq_false h]
      rfl
  have hC : ((1 + 1) ^ (m * (1 + 1)) + 1 ^ (m * 1) * 1 ^ (m * 1) - 1) / (1 ^ (m * 1) * 1 ^ (m * 1))
      = 2 ^ (m * 2) := by
    rw [Nat.one_pow, Nat.one_mul, Nat.add_sub_cancel, Nat.div_one]
  unfold computableEntropyCeil
  rw [ite_eq_right (by decide), ite_eq_right (by decide)]
  show (if ((1 + 1) ^ (m * (1 + 1)) + 1 ^ (m * 1) * 1 ^ (m * 1) - 1) / (1 ^ (m * 1) * 1 ^ (m * 1)) = 0
      then 0 else if isPowerOfTwo_C (((1 + 1) ^ (m * (1 + 1)) + 1 ^ (m * 1) * 1 ^ (m * 1) - 1) /
        (1 ^ (m * 1) * 1 ^ (m * 1))) then Nat.log2 (((1 + 1) ^ (m * (1 + 1)) + 1 ^ (m * 1) *
          1 ^ (m * 1) - 1) / (1 ^ (m * 1) * 1 ^ (m * 1)))
      else Nat.log2 (((1 + 1) ^ (m * (1 + 1)) + 1 ^ (m * 1) * 1 ^ (m * 1) - 1) /
        (1 ^ (m * 1) * 1 ^ (m * 1))) + 1) = m * 2
  rw [hC, ite_eq_right (Nat.pos_iff_ne_zero.1 (Nat.two_pow_pos _)), hP, ite_eq_left rfl, log2_two_pow']

/-- **EXCHANGE.** The integer hook `sourceToEntropyNat` on the source recovered from a program
counts its choices: `sample_size_num_choices = complexity · 2`, where `sourceCodingForward` reads
`complexity` (`shortestCode_tie`). -/
theorem sourceToEntropyNat_exchange (prog : ComputationalDescription) :
    EntropyNat.toNat (sourceToEntropyNat (programToSource prog)) =
      (programToSource prog).sample_size_num_choices ∧
    (programToSource prog).sample_size_num_choices = prog.complexity * 2 := by
  have hm := (shortestCode_tie prog).2.2
  have hs : (programToSource prog).sample_size_num_choices = prog.complexity * 2 := by
    show (programToSource prog).num_sub_samples * (1 + 1) = _
    rw [hm]
  refine ⟨?_, hs⟩
  rw [hs, sourceToEntropyNat, EntropyNat.ofNat_toNat]
  show computableEntropyCeil 1 1 (programToSource prog).num_sub_samples = _
  rw [hm, computableEntropyCeil_fair]

end ShortestCode
end InformationTheory
