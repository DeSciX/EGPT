-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.FieldLevel

/-!
# The state of the whole grid at every tick, forward and back

The population is the channels of the whole grid; a state is a `FieldLevel.Field`. The tick is a
bijection of fields (`FieldLevel.tickEquiv`), so its iterates are bijections too.

* (X1) ALL TICKS. `tickN n : Field ≃ Field` is the tick taken `n` times (`tickN 0` the identity,
  `tickN (n + 1) φ = tick (tickN n φ)`, by `rfl`), and `tickN (m + n) φ = tickN m (tickN n φ)`
  (`tickN_add`, and as Equivs `tickN_add_equiv`). For every starting field the state at tick `n`
  exists (it is `tickN n φ`), and every state at tick `n` is the image of exactly one field at
  tick `0` (`exists_unique_start`). Backward: the state `n` ticks before `ψ` is
  `(tickN n).symm ψ`; one tick carries the state `n + 1` ticks back to the state `n` ticks back
  (`tick_back`). Every law of `FieldLevel` holds at every tick `n` (`drift_at`, `flux_at`,
  `count_at`, `window_drift_at`, `window_flux_at`), and backward (`drift_back`).
* (X2) NO READING EXCEEDS ONE BIT, AT ANY TICK. Every channel reading of the state at tick `n` is
  its own square (`channel_at`), and is `0` or `1` (`channel_bit_at`); the forward and back
  readings are their own squares (`fwd_at`, `bwd_at`), and the drift squared is the flux less twice
  the head-on pairs: `g² = Π − 2·ρ₊·ρ₋` (`drift_sq_at`). The count over any run changes in one tick
  by its two wall terms only (`window_flux_at`).
* (X3) EVERY LAW OVER `n` TICKS. Twice the change of the drift at a cell from tick `0` to tick `n`
  is the right side of `drift_at` added over the ticks `0, …, n − 1` (`drift_total`); likewise the
  flux (`flux_total`) and the count (`count_total`); the change of a run's drift and count from
  tick `0` to tick `n` is its two wall terms added over the ticks (`window_drift_total`,
  `window_flux_total`). By induction on `n` with `TwoReadings.sum` over `List.range n`.

Every statement is an identity or an Equiv. No inequality, limit or real number is used, and no
statement here uses `Classical.choice`.

## Main statements
* `AllTime.tickN`, `tickN_add`, `tickN_add_equiv`, `exists_unique_start`, `tick_back` — (X1).
* `AllTime.drift_at`, `flux_at`, `count_at`, `window_drift_at`, `window_flux_at`, `drift_back` — (X1).
* `AllTime.channel_at`, `channel_bit_at`, `fwd_at`, `bwd_at`, `drift_sq_at` — (X2).
* `AllTime.drift_total`, `flux_total`, `count_total`, `window_drift_total`, `window_flux_total` —
  (X3).
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace AllTime

open MassShell InverseSquare LatticeEquation Window FieldLevel

/-! ## (X1) Every tick -/

/-- the tick taken `n` times: a bijection of fields -/
def tickN : ℕ → (Field ≃ Field)
  | 0 => Equiv.refl Field
  | n + 1 => (tickN n).trans tickEquiv

theorem tickN_zero (φ : Field) : tickN 0 φ = φ := rfl

theorem tickN_succ (n : ℕ) (φ : Field) : tickN (n + 1) φ = tick (tickN n φ) := rfl

/-- the tick commutes with its iterates -/
theorem tick_comm : ∀ (k : ℕ) (ψ : Field), tick (tickN k ψ) = tickN k (tick ψ)
  | 0, _ => rfl
  | k + 1, ψ => by
      show tick (tick (tickN k ψ)) = tick (tickN k (tick ψ))
      rw [tick_comm k ψ]

/-- (X1) `tickN (m + n) = tickN m ∘ tickN n` -/
theorem tickN_add (m : ℕ) : ∀ (n : ℕ) (φ : Field), tickN (m + n) φ = tickN m (tickN n φ)
  | 0, φ => rfl
  | n + 1, φ => by
      show tick (tickN (m + n) φ) = tickN m (tick (tickN n φ))
      rw [tickN_add m n φ, tick_comm]

/-- (X1) the same, as Equivs -/
theorem tickN_add_equiv (m n : ℕ) : tickN (m + n) = (tickN n).trans (tickN m) :=
  Equiv.ext fun φ => tickN_add m n φ

/-- (X1) EXISTENCE AND UNIQUENESS: every state at tick `n` is the image of exactly one field at
tick `0`. -/
theorem exists_unique_start (n : ℕ) (ψ : Field) : ∃! φ : Field, tickN n φ = ψ :=
  ⟨(tickN n).symm ψ, (tickN n).apply_symm_apply ψ,
    fun φ h => by rw [← h, Equiv.symm_apply_apply]⟩

/-- (X1) backward: one tick carries the state `n + 1` ticks before `ψ` to the state `n` ticks
before it -/
theorem tick_back (n : ℕ) (ψ : Field) : tick ((tickN (n + 1)).symm ψ) = (tickN n).symm ψ := by
  apply (tickN n).injective
  rw [← tick_comm, Equiv.apply_symm_apply]
  exact (tickN (n + 1)).apply_symm_apply ψ

/-- (X1) the drift's law at tick `n` -/
theorem drift_at (n : ℕ) (φ : Field) (b : Fin 3) (x : Fin 3 → ℤ) :
    2 * (driftF (tickN (n + 1) φ) b x - driftF (tickN n φ) b x)
      = (fluxF (tickN n φ) b (below b x) - fluxF (tickN n φ) b (above b x))
        + (driftF (tickN n φ) b (below b x) - 2 * driftF (tickN n φ) b x
            + driftF (tickN n φ) b (above b x)) :=
  drift_equation (tickN n φ) b x

/-- (X1) the flux's law at tick `n` -/
theorem flux_at (n : ℕ) (φ : Field) (b : Fin 3) (x : Fin 3 → ℤ) :
    2 * (fluxF (tickN (n + 1) φ) b x - fluxF (tickN n φ) b x)
      = (driftF (tickN n φ) b (below b x) - driftF (tickN n φ) b (above b x))
        + (fluxF (tickN n φ) b (below b x) - 2 * fluxF (tickN n φ) b x
            + fluxF (tickN n φ) b (above b x)) :=
  flux_equation (tickN n φ) b x

/-- (X1) the count's law at tick `n` -/
theorem count_at (n : ℕ) (φ : Field) (x : Fin 3 → ℤ) :
    2 * (countF (tickN (n + 1) φ) x - countF (tickN n φ) x)
      = ((driftF (tickN n φ) 0 (below 0 x) - driftF (tickN n φ) 0 (above 0 x))
          + (fluxF (tickN n φ) 0 (below 0 x) - 2 * fluxF (tickN n φ) 0 x
              + fluxF (tickN n φ) 0 (above 0 x)))
        + ((driftF (tickN n φ) 1 (below 1 x) - driftF (tickN n φ) 1 (above 1 x))
          + (fluxF (tickN n φ) 1 (below 1 x) - 2 * fluxF (tickN n φ) 1 x
              + fluxF (tickN n φ) 1 (above 1 x)))
        + ((driftF (tickN n φ) 2 (below 2 x) - driftF (tickN n φ) 2 (above 2 x))
          + (fluxF (tickN n φ) 2 (below 2 x) - 2 * fluxF (tickN n φ) 2 x
              + fluxF (tickN n φ) 2 (above 2 x))) :=
  count_equation (tickN n φ) x

/-- (X1) the run's drift at tick `n`: only the two wall terms -/
theorem window_drift_at (n : ℕ) (φ : Field) (b : Fin 3) (k : ℕ) (x : Fin 3 → ℤ) :
    windowDriftF (tickN (n + 1) φ) b (run b k x) - windowDriftF (tickN n φ) b (run b k x)
      = wallDriftF (tickN n φ) b x - wallDriftF (tickN n φ) b (walk b k x) :=
  window_drift (tickN n φ) b k x

/-- (X1, X2) the run's count at tick `n`: only the two wall terms -/
theorem window_flux_at (n : ℕ) (φ : Field) (b : Fin 3) (k : ℕ) (x : Fin 3 → ℤ) :
    windowFluxF (tickN (n + 1) φ) b (run b k x) - windowFluxF (tickN n φ) b (run b k x)
      = wallFluxF (tickN n φ) b x - wallFluxF (tickN n φ) b (walk b k x) :=
  window_flux (tickN n φ) b k x

/-- (X1) the drift's law backward: between the states `n + 1` and `n` ticks before `ψ` -/
theorem drift_back (n : ℕ) (ψ : Field) (b : Fin 3) (x : Fin 3 → ℤ) :
    2 * (driftF ((tickN n).symm ψ) b x - driftF ((tickN (n + 1)).symm ψ) b x)
      = (fluxF ((tickN (n + 1)).symm ψ) b (below b x) - fluxF ((tickN (n + 1)).symm ψ) b (above b x))
        + (driftF ((tickN (n + 1)).symm ψ) b (below b x) - 2 * driftF ((tickN (n + 1)).symm ψ) b x
            + driftF ((tickN (n + 1)).symm ψ) b (above b x)) := by
  rw [← tick_back n ψ]
  exact drift_equation _ b x

/-! ## (X3) The laws added over `n` ticks -/

/-- (X3) THE DRIFT OVER `n` TICKS: twice the change of the drift at `x` from tick `0` to tick `n`
is the right side of `drift_at` added over the ticks `0, …, n − 1` -/
theorem drift_total (φ : Field) (b : Fin 3) (x : Fin 3 → ℤ) : ∀ n : ℕ,
    2 * (driftF (tickN n φ) b x - driftF φ b x)
      = TwoReadings.sum (fun k => (fluxF (tickN k φ) b (below b x) - fluxF (tickN k φ) b (above b x))
          + (driftF (tickN k φ) b (below b x) - 2 * driftF (tickN k φ) b x
              + driftF (tickN k φ) b (above b x))) (List.range n)
  | 0 => by show 2 * (driftF φ b x - driftF φ b x) = 0; ring
  | n + 1 => by
      rw [List.range_succ, TwoReadings.sum_append, TwoReadings.sum_single, ← drift_total φ b x n,
        ← drift_at n φ b x]
      ring

/-- (X3) THE FLUX OVER `n` TICKS: the right side of `flux_at` added over the ticks -/
theorem flux_total (φ : Field) (b : Fin 3) (x : Fin 3 → ℤ) : ∀ n : ℕ,
    2 * (fluxF (tickN n φ) b x - fluxF φ b x)
      = TwoReadings.sum (fun k => (driftF (tickN k φ) b (below b x) - driftF (tickN k φ) b (above b x))
          + (fluxF (tickN k φ) b (below b x) - 2 * fluxF (tickN k φ) b x
              + fluxF (tickN k φ) b (above b x))) (List.range n)
  | 0 => by show 2 * (fluxF φ b x - fluxF φ b x) = 0; ring
  | n + 1 => by
      rw [List.range_succ, TwoReadings.sum_append, TwoReadings.sum_single, ← flux_total φ b x n,
        ← flux_at n φ b x]
      ring

/-- (X3) THE COUNT OVER `n` TICKS: the right side of `count_at` added over the ticks -/
theorem count_total (φ : Field) (x : Fin 3 → ℤ) : ∀ n : ℕ,
    2 * (countF (tickN n φ) x - countF φ x)
      = TwoReadings.sum (fun k =>
          ((driftF (tickN k φ) 0 (below 0 x) - driftF (tickN k φ) 0 (above 0 x))
            + (fluxF (tickN k φ) 0 (below 0 x) - 2 * fluxF (tickN k φ) 0 x
                + fluxF (tickN k φ) 0 (above 0 x)))
          + ((driftF (tickN k φ) 1 (below 1 x) - driftF (tickN k φ) 1 (above 1 x))
            + (fluxF (tickN k φ) 1 (below 1 x) - 2 * fluxF (tickN k φ) 1 x
                + fluxF (tickN k φ) 1 (above 1 x)))
          + ((driftF (tickN k φ) 2 (below 2 x) - driftF (tickN k φ) 2 (above 2 x))
            + (fluxF (tickN k φ) 2 (below 2 x) - 2 * fluxF (tickN k φ) 2 x
                + fluxF (tickN k φ) 2 (above 2 x)))) (List.range n)
  | 0 => by show 2 * (countF φ x - countF φ x) = 0; ring
  | n + 1 => by
      rw [List.range_succ, TwoReadings.sum_append, TwoReadings.sum_single, ← count_total φ x n,
        ← count_at n φ x]
      ring

/-- (X3) THE RUN'S DRIFT OVER `n` TICKS: the change from tick `0` to tick `n` is the two wall terms
added over the ticks -/
theorem window_drift_total (φ : Field) (b : Fin 3) (k : ℕ) (x : Fin 3 → ℤ) : ∀ n : ℕ,
    windowDriftF (tickN n φ) b (run b k x) - windowDriftF φ b (run b k x)
      = TwoReadings.sum (fun j => wallDriftF (tickN j φ) b x - wallDriftF (tickN j φ) b (walk b k x))
          (List.range n)
  | 0 => by show windowDriftF φ b (run b k x) - windowDriftF φ b (run b k x) = 0; ring
  | n + 1 => by
      rw [List.range_succ, TwoReadings.sum_append, TwoReadings.sum_single,
        ← window_drift_total φ b k x n, ← window_drift_at n φ b k x]
      ring

/-- (X3) THE RUN'S COUNT OVER `n` TICKS: the change from tick `0` to tick `n` is the two wall terms
added over the ticks -/
theorem window_flux_total (φ : Field) (b : Fin 3) (k : ℕ) (x : Fin 3 → ℤ) : ∀ n : ℕ,
    windowFluxF (tickN n φ) b (run b k x) - windowFluxF φ b (run b k x)
      = TwoReadings.sum (fun j => wallFluxF (tickN j φ) b x - wallFluxF (tickN j φ) b (walk b k x))
          (List.range n)
  | 0 => by show windowFluxF φ b (run b k x) - windowFluxF φ b (run b k x) = 0; ring
  | n + 1 => by
      rw [List.range_succ, TwoReadings.sum_append, TwoReadings.sum_single,
        ← window_flux_total φ b k x n, ← window_flux_at n φ b k x]
      ring

/-! ## (X2) No reading exceeds one bit -/

/-- (X2) every channel reading at tick `n` is its own square -/
theorem channel_at (n : ℕ) (φ : Field) (x : Fin 3 → ℤ) (h : Hop) :
    bit (tickN n φ x h) * bit (tickN n φ x h) = bit (tickN n φ x h) :=
  field_channels (tickN n φ) h x

/-- (X2) every channel reading at tick `n` is `0` or `1` -/
theorem channel_bit_at (n : ℕ) (φ : Field) (x : Fin 3 → ℤ) (h : Hop) :
    bit (tickN n φ x h) = 0 ∨ bit (tickN n φ x h) = 1 := by
  cases tickN n φ x h
  · exact Or.inl rfl
  · exact Or.inr rfl

/-- (X2) the forward reading at tick `n` is its own square -/
theorem fwd_at (n : ℕ) (φ : Field) (b : Fin 3) (x : Fin 3 → ℤ) :
    fwdF (tickN n φ) b x * fwdF (tickN n φ) b x = fwdF (tickN n φ) b x :=
  bit_sq _

/-- (X2) the back reading at tick `n` is its own square -/
theorem bwd_at (n : ℕ) (φ : Field) (b : Fin 3) (x : Fin 3 → ℤ) :
    bwdF (tickN n φ) b x * bwdF (tickN n φ) b x = bwdF (tickN n φ) b x :=
  bit_sq _

/-- (X2) the drift squared at tick `n` is the flux less twice the head-on pairs -/
theorem drift_sq_at (n : ℕ) (φ : Field) (b : Fin 3) (x : Fin 3 → ℤ) :
    driftF (tickN n φ) b x * driftF (tickN n φ) b x
      = fluxF (tickN n φ) b x - 2 * (fwdF (tickN n φ) b x * bwdF (tickN n φ) b x) := by
  rw [flux_pairs]; ring

end AllTime
end Physics
end InformationTheory
