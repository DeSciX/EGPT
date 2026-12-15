-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Traditional.ZetaIsStation

/-!
# The zeta function's finite windows as an instance of the class (not core)

`entropyConservation_zeta_windows`: the owners of `ZetaIsStation`, cited in one conjunction. This
module is outside the core and outside `EntropyConservation`: it works with Mathlib's complex
numbers and real logarithm.

## Main statements
* `entropyConservation_zeta_windows` — the zeta function's finite windows are an instance of the
  class, with the exact scale law between depths.
-/

@[expose] public section

namespace InformationTheory

open Finset
open Traditional

/-- **The zeta function's finite windows are an instance of the class.** The window of the primes
`S` at depth `t` is the sum, over the records of the lift of the station of its seats, of
`exp (−s · the record's weight)` (`ZetaIsStation.window_is_station`); the exact scale law between
depths: depth `t` is the product of the two-seat windows at the rates `2^j · s`, `j < t`
(`ZetaIsStation.window_levels`); a window vanishes exactly where one of its levels' two-seat
windows does (`ZetaIsStation.window_zero_iff`); the exact zeros of a two-seat mode
(`ZetaIsStation.two_seat_mode_zero_iff`).

WHAT IT DOES NOT SAY. It states nothing about `riemannZeta` in the critical strip, and it is not
Mathlib's `RiemannHypothesis`. -/
theorem entropyConservation_zeta_windows :
    (∀ (S : Finset Nat.Primes) (t : ℕ) (s : ℂ),
      Tie.window S t s
        = ((ZetaIsStation.seats S t).lift.window.map fun r =>
            Complex.exp (-s * (((ZetaIsStation.seats S t).lift.weight r : ℝ) : ℂ))).sum)
    ∧ (∀ (S : Finset Nat.Primes) (t : ℕ) (s : ℂ),
      Tie.window S t s = ∏ j ∈ range t, Tie.window S 1 (((2 ^ j : ℕ) : ℂ) * s))
    ∧ (∀ (S : Finset Nat.Primes) (t : ℕ) (s : ℂ),
      Tie.window S t s = 0 ↔ ∃ j < t, Tie.window S 1 (((2 ^ j : ℕ) : ℂ) * s) = 0)
    ∧ (∀ (p : Nat.Primes) (s' : ℂ),
      Tie.mode 1 s' p = 0 ↔ s'.re = 0 ∧ ((p : ℕ) : ℂ) ^ (-s') = -1) :=
  ⟨ZetaIsStation.window_is_station, ZetaIsStation.window_levels, ZetaIsStation.window_zero_iff,
    ZetaIsStation.two_seat_mode_zero_iff⟩

end InformationTheory
