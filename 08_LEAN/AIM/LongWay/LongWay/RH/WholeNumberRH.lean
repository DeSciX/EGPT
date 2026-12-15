-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.RH.BoardCovariance
public import InformationTheory.EntropyNumber.LFTA
public import LongWay.RH.OwnPrimes

/-!
# Whole-number RH

The statement `RiemannHypothesisWN`, in whole numbers, in two parts, and its proof.
No statement here uses `Classical.choice`.

1. **The modes are the unique prime families, given by the count itself.** The owner
   `EntropyNat.givesItsOwnPrimes : PosEntropyNat ≃ SourceRecord` is a bijection (a count has
   exactly one arrangement over its own atoms, and every record of atoms is the record of exactly
   one count), and the constructive logarithm of the count is the `log_add` fold of the
   logarithms of its own record (`lfta_C`'s content, read through `entropyNatEquivNat`).
2. **The covariance of the quanta and the modes on one information budget.** On the board of
   `t` levels (budget `2^t` units, box `k` holding `C(t,k)` of them), for every cost that adds
   on products, the budget's information is `t` times one flip's, and
   `N² × covariance(quanta, modes) = − N² × variance(quanta)`.

## Main statements
* `cost_by_prime_record` — a cost that adds on products is fixed by what it charges each
  prime family: the cost of `n` is the sum of the costs over its prime record.
* `RiemannHypothesisWN` — the statement.
* `riemannHypothesisWN_proved` — its proof.
-/

@[expose] public section

namespace InformationTheory
open LogRatio Conservation

variable {R : Type} [CommRing R]

/-- a cost that adds on products adds over a list -/
theorem cost_list_prod (c : PNat → R) (hc : ∀ a b, c (a * b) = c a + c b) :
    ∀ L : List PNat, c L.prod = (L.map c).sum
  | [] => by
      rw [List.prod_nil, List.map_nil, List.sum_nil]
      exact cost_one c hc
  | p :: L => by
      rw [List.prod_cons, hc, cost_list_prod c hc L, List.map_cons, List.sum_cons]

/-- A COST THAT ADDS ON PRODUCTS IS FIXED BY WHAT IT CHARGES EACH PRIME FAMILY: the cost of
`n` is the sum of the costs over its prime record. -/
theorem cost_by_prime_record (c : PNat → R) (hc : ∀ a b, c (a * b) = c a + c b) (n : ℕ+) :
    c n = ((primesToPNat (boseEquivC n).1).map c).sum := by
  rw [← cost_list_prod c hc, boseEquivC_apply, primesToPNat_factorListC_prod]

/-- **Whole-number RH.**
Part 1: the modes are the unique prime families, given by the count itself
(`EntropyNat.givesItsOwnPrimes` is a bijection, and the constructive logarithm of the count is
the fold of its own record's logarithms).
Part 2: on the board of `t` levels, for every cost that adds on products, the budget's
information is `t` times one flip's and the covariance of the quanta's and the modes'
information is minus the variance of the quanta's, both cleared of denominators. -/
def RiemannHypothesisWN : Prop :=
  (Function.Bijective EntropyNat.givesItsOwnPrimes ∧
    ∀ m : PosEntropyNat, logEquivPNat.symm ⟨EntropyNat.toNat m.1, m.2⟩ =
      log_add_list (primesToPNat ((EntropyNat.ownRecord m.1).map EntropyNat.toNat))) ∧
  ∀ (R : Type) [CommRing R] (c : PNat → R), (∀ a b, c (a * b) = c a + c b) → ∀ t : ℕ,
    LogRatio.read c (budget (boardUnits t)) = (t : R) * c 2 ∧
    units (board c t) * quantaModes (LogRatio.read c (budget (boardUnits t))) (board c t)
        - quanta (board c t) * modes (LogRatio.read c (budget (boardUnits t))) (board c t)
      = -(units (board c t) * quantaSq (board c t) - quanta (board c t) * quanta (board c t))

/-- **Whole-number RH is proved.** -/
theorem riemannHypothesisWN_proved : RiemannHypothesisWN :=
  ⟨⟨EntropyNat.givesItsOwnPrimes_bijective, EntropyNat.lfta_own⟩, fun _ _ c hc t =>
    ⟨read_board_budget c hc t, board_covariance_is_minus_variance c t⟩⟩

end InformationTheory
