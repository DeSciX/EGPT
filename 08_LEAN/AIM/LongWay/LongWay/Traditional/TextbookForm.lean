-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Further.AllTime
public import LongWay.Further.ConservationForm
public import LongWay.Traditional.FieldReal
public import LongWay.Traditional.DifferentialForm

/-!
# Traditional: every tick for a real state, and the textbook form with the whole tensor

This file is in the standard dress (`Traditional/`), outside the core: it uses Mathlib's reals and
derivative, and its statements print `Classical.choice` (through the library's
`entropyRealEquivReal`, and Mathlib's analysis).

* (X3) A REAL STATE AT EVERY TICK. `tickRealN n : ℝ ≃ ℝ` is `tickN n` conjugated by
  `FieldReal.fieldEquivReal`: a bijection of the reals for every `n`, with
  `tickRealN (m + n) r = tickRealN m (tickRealN n r)` (`tickRealN_add`),
  `tickRealN (n + 1) r = tickReal (tickRealN n r)` (`tickRealN_succ`), every real state at tick
  `n` the image of exactly one real state at tick `0` (`exists_unique_start_real`). The laws of
  `AllTime` hold for a real state verbatim (`drift_at_real`, `flux_at_real`, `count_at_real`,
  `window_drift_at_real`, `window_flux_at_real`), and no reading exceeds one bit
  (`channel_at_real`, `channel_bit_at_real`, `drift_sq_at_real`).
* (Y5) THE TEXTBOOK FORM WITH THE WHOLE TENSOR. The off-diagonal bridge (`off_bridge`): if the
  grid's off-diagonal flux `Π_ab`, `a ≠ b`, is sampled at a scale `h ≠ 0` as `h²·Q`, then `Q = 0`,
  since the grid's reading is `0` (`ConservationForm.off_diagonal_zero`). Hence
  (`differential_form_tensor`) for fields `G` (drift on `b`) and `Q a` (the flux `Π_ab`) on
  positions `X : Fin 3 → ℝ`, where each off-diagonal field is a sampled grid reading, the
  per-axis differential form of `DifferentialForm.differential_form` is
  `2·∂ₜG = −2·Σ_a ∂_a Q_a + ∂_b²G`, the sum over all three axes: the conservation form with the
  whole tensor, its two off-diagonal terms zero by substitution of the bridge.

SHOWN: the conservation form with the whole flux tensor in the differential dress, the off-diagonal
fields being zero by the bridge; X1 and X2 for a real state, by transport.
NOT claimed: anything about real fields beyond the transport and the stated sampling hypotheses;
that such fields exist or are smooth; that the stress law is the Newtonian one at every depth.
-/

@[expose] public section

set_option linter.style.longLine false
set_option linter.style.header false
set_option linter.style.emptyLine false

namespace InformationTheory
namespace Physics
namespace TextbookForm

open Filter Topology MassShell InverseSquare LatticeEquation Window FieldLevel AllTime FieldReal
  LocalBalance Stress

/-! ## (X3) A real state at every tick -/

/-- (X3) the tick taken `n` times on the reals -/
noncomputable def tickRealN (n : ℕ) : ℝ ≃ ℝ :=
  fieldEquivReal.symm.trans ((tickN n).trans fieldEquivReal)

theorem tickRealN_read (n : ℕ) (r : ℝ) :
    fieldEquivReal.symm (tickRealN n r) = tickN n (fieldEquivReal.symm r) :=
  Equiv.symm_apply_apply _ _

theorem tickRealN_succ (n : ℕ) (r : ℝ) : tickRealN (n + 1) r = tickReal (tickRealN n r) := by
  show fieldEquivReal (tick (tickN n (fieldEquivReal.symm r)))
    = fieldEquivReal (tickEquiv (fieldEquivReal.symm (fieldEquivReal (tickN n (fieldEquivReal.symm r)))))
  rw [Equiv.symm_apply_apply]
  rfl

/-- (X3) `tickRealN (m + n) = tickRealN m ∘ tickRealN n` -/
theorem tickRealN_add (m n : ℕ) (r : ℝ) : tickRealN (m + n) r = tickRealN m (tickRealN n r) := by
  show fieldEquivReal (tickN (m + n) (fieldEquivReal.symm r))
    = fieldEquivReal (tickN m (fieldEquivReal.symm (fieldEquivReal (tickN n (fieldEquivReal.symm r)))))
  rw [Equiv.symm_apply_apply, tickN_add]

/-- (X3) every real state at tick `n` is the image of exactly one real state at tick `0` -/
theorem exists_unique_start_real (n : ℕ) (q : ℝ) : ∃! r : ℝ, tickRealN n r = q :=
  ⟨(tickRealN n).symm q, (tickRealN n).apply_symm_apply q,
    fun r h => by rw [← h, Equiv.symm_apply_apply]⟩

theorem drift_at_real (n : ℕ) (r : ℝ) (b : Fin 3) (x : Fin 3 → ℤ) :
    2 * (driftR (tickRealN (n + 1) r) b x - driftR (tickRealN n r) b x)
      = (fluxR (tickRealN n r) b (below b x) - fluxR (tickRealN n r) b (above b x))
        + (driftR (tickRealN n r) b (below b x) - 2 * driftR (tickRealN n r) b x
            + driftR (tickRealN n r) b (above b x)) := by
  rw [tickRealN_succ]; exact drift_equation_real _ b x

theorem flux_at_real (n : ℕ) (r : ℝ) (b : Fin 3) (x : Fin 3 → ℤ) :
    2 * (fluxR (tickRealN (n + 1) r) b x - fluxR (tickRealN n r) b x)
      = (driftR (tickRealN n r) b (below b x) - driftR (tickRealN n r) b (above b x))
        + (fluxR (tickRealN n r) b (below b x) - 2 * fluxR (tickRealN n r) b x
            + fluxR (tickRealN n r) b (above b x)) := by
  rw [tickRealN_succ]; exact flux_equation_real _ b x

theorem count_at_real (n : ℕ) (r : ℝ) (x : Fin 3 → ℤ) :
    2 * (countR (tickRealN (n + 1) r) x - countR (tickRealN n r) x)
      = ((driftR (tickRealN n r) 0 (below 0 x) - driftR (tickRealN n r) 0 (above 0 x))
          + (fluxR (tickRealN n r) 0 (below 0 x) - 2 * fluxR (tickRealN n r) 0 x
              + fluxR (tickRealN n r) 0 (above 0 x)))
        + ((driftR (tickRealN n r) 1 (below 1 x) - driftR (tickRealN n r) 1 (above 1 x))
          + (fluxR (tickRealN n r) 1 (below 1 x) - 2 * fluxR (tickRealN n r) 1 x
              + fluxR (tickRealN n r) 1 (above 1 x)))
        + ((driftR (tickRealN n r) 2 (below 2 x) - driftR (tickRealN n r) 2 (above 2 x))
          + (fluxR (tickRealN n r) 2 (below 2 x) - 2 * fluxR (tickRealN n r) 2 x
              + fluxR (tickRealN n r) 2 (above 2 x))) := by
  rw [tickRealN_succ]; exact count_equation_real _ x

theorem window_drift_at_real (n : ℕ) (r : ℝ) (b : Fin 3) (k : ℕ) (x : Fin 3 → ℤ) :
    windowDriftR (tickRealN (n + 1) r) b (run b k x) - windowDriftR (tickRealN n r) b (run b k x)
      = wallDriftR (tickRealN n r) b x - wallDriftR (tickRealN n r) b (walk b k x) := by
  rw [tickRealN_succ]; exact window_drift_real _ b k x

/-- (X3) the run's count of a real state at tick `n`: only the two wall terms -/
theorem window_flux_at_real (n : ℕ) (r : ℝ) (b : Fin 3) (k : ℕ) (x : Fin 3 → ℤ) :
    windowFluxF (fieldEquivReal.symm (tickRealN (n + 1) r)) b (run b k x)
        - windowFluxF (fieldEquivReal.symm (tickRealN n r)) b (run b k x)
      = wallFluxF (fieldEquivReal.symm (tickRealN n r)) b x
        - wallFluxF (fieldEquivReal.symm (tickRealN n r)) b (walk b k x) := by
  rw [tickRealN_read, tickRealN_read]; exact window_flux_at n _ b k x

theorem channel_at_real (n : ℕ) (r : ℝ) (x : Fin 3 → ℤ) (h : Hop) :
    bit (fieldEquivReal.symm (tickRealN n r) x h) * bit (fieldEquivReal.symm (tickRealN n r) x h)
      = bit (fieldEquivReal.symm (tickRealN n r) x h) :=
  field_channels _ h x

theorem channel_bit_at_real (n : ℕ) (r : ℝ) (x : Fin 3 → ℤ) (h : Hop) :
    bit (fieldEquivReal.symm (tickRealN n r) x h) = 0
      ∨ bit (fieldEquivReal.symm (tickRealN n r) x h) = 1 := by
  rw [tickRealN_read]; exact channel_bit_at n _ x h

theorem drift_sq_at_real (n : ℕ) (r : ℝ) (b : Fin 3) (x : Fin 3 → ℤ) :
    driftR (tickRealN n r) b x * driftR (tickRealN n r) b x
      = fluxR (tickRealN n r) b x
        - 2 * (fwdF (fieldEquivReal.symm (tickRealN n r)) b x
            * bwdF (fieldEquivReal.symm (tickRealN n r)) b x) := by
  unfold driftR fluxR; rw [tickRealN_read]; exact drift_sq_at n _ b x

/-! ## (Y5) The textbook form with the whole tensor -/

/-- (Y5) THE OFF-DIAGONAL BRIDGE: the grid's flux `Π_ab`, `a ≠ b`, sampled at a scale `h ≠ 0` as
`h²·Q`, gives `Q = 0`. -/
theorem off_bridge (a b : Fin 3) (hab : a ≠ b) (z : Fin 3 → ℤ) (s : List Placed) {h Q : ℝ}
    (hh : h ≠ 0) (p : (fluxDensity a b z s : ℝ) = h ^ 2 * Q) : Q = 0 := by
  rw [(ConservationForm.off_diagonal_zero a b hab).2 z s, Int.cast_zero] at p
  exact (mul_eq_zero.mp p.symm).resolve_left (pow_ne_zero 2 hh)

/-- the position `X` moved on axis `a` to `y` -/
def along (X : Fin 3 → ℝ) (a : Fin 3) (y : ℝ) : Fin 3 → ℝ := Function.update X a y

/-- (Y5) THE TEXTBOOK FORM WITH THE WHOLE FLUX TENSOR. `G` is the drift on `b` and `Q a` the flux
`Π_ab`, as fields of position and time. If the sampled law holds on axis `b` at every scale
`0 < h < ε` (as `DifferentialForm.differential_form`) and each off-diagonal field is, at every
position and time, a sampled grid reading of `Π_ab` at some scale `h ≠ 0`, then
`2·∂ₜG = −2·Σ_a ∂_a Q_a + ∂_b²G` at `(X, t)`. -/
theorem differential_form_tensor (b : Fin 3) {G : (Fin 3 → ℝ) → ℝ → ℝ}
    {Q : Fin 3 → (Fin 3 → ℝ) → ℝ → ℝ} {X : Fin 3 → ℝ} {t ε : ℝ} (hε : 0 < ε)
    (hlaw : ∀ h : ℝ, 0 < h → h < ε →
      2 * (G X (t + h ^ 2) - G X t)
        = h * (Q b (along X b (X b - h)) t - Q b (along X b (X b + h)) t)
          + (G (along X b (X b - h)) t - 2 * G X t + G (along X b (X b + h)) t))
    (hsample : ∀ a, a ≠ b → ∀ Y τ, ∃ (h : ℝ) (z : Fin 3 → ℤ) (s : List Placed),
      h ≠ 0 ∧ (fluxDensity a b z s : ℝ) = h ^ 2 * Q a Y τ)
    (hGt : DifferentiableAt ℝ (fun τ => G X τ) t)
    (hQ : DifferentiableAt ℝ (fun y => Q b (along X b y) t) (X b))
    (hG1 : ∀ᶠ y in 𝓝 (X b), DifferentiableAt ℝ (fun y => G (along X b y) t) y)
    (hG2 : DifferentiableAt ℝ (deriv (fun y => G (along X b y) t)) (X b)) :
    2 * deriv (fun τ => G X τ) t
      = -2 * (deriv (fun y => Q 0 (along X 0 y) t) (X 0) + deriv (fun y => Q 1 (along X 1 y) t) (X 1)
          + deriv (fun y => Q 2 (along X 2 y) t) (X 2))
        + deriv (deriv (fun y => G (along X b y) t)) (X b) := by
  have hX : along X b (X b) = X := Function.update_eq_self b X
  -- the off-diagonal fields are zero, so their derivatives are
  have off : ∀ a, a ≠ b → deriv (fun y => Q a (along X a y) t) (X a) = 0 := by
    intro a hab
    have z : (fun y => Q a (along X a y) t) = fun _ => (0 : ℝ) := by
      funext y
      obtain ⟨h, z, s, hh, p⟩ := hsample a hab (along X a y) t
      exact off_bridge a b hab z s hh p
    rw [z, deriv_const]
  -- the diagonal: the per-axis differential form
  have diag : 2 * deriv (fun τ => G (along X b (X b)) τ) t
      = -2 * deriv (fun y => Q b (along X b y) t) (X b)
        + deriv (deriv (fun y => G (along X b y) t)) (X b) := by
    refine DifferentialForm.differential_form (G := fun y τ => G (along X b y) τ)
      (Q := fun y τ => Q b (along X b y) τ) (x := X b) (t := t) hε (fun h h0 h1 => ?_) ?_ hQ hG1 hG2
    · show 2 * (G (along X b (X b)) (t + h ^ 2) - G (along X b (X b)) t)
          = h * (Q b (along X b (X b - h)) t - Q b (along X b (X b + h)) t)
            + (G (along X b (X b - h)) t - 2 * G (along X b (X b)) t + G (along X b (X b + h)) t)
      rw [hX]; exact hlaw h h0 h1
    · show DifferentiableAt ℝ (fun τ => G (along X b (X b)) τ) t
      rw [hX]; exact hGt
  rw [hX] at diag
  -- the sum over the three axes is its one diagonal term
  have sum : (∑ a : Fin 3, deriv (fun y => Q a (along X a y) t) (X a))
      = deriv (fun y => Q b (along X b y) t) (X b) :=
    Finset.sum_eq_single b (fun a _ hab => off a hab) (fun hb => absurd (Finset.mem_univ b) hb)
  rw [Fin.sum_univ_three] at sum
  rw [sum, diag]

end TextbookForm
end Physics
end InformationTheory
