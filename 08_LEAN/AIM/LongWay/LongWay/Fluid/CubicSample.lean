-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.ViscousResponse

/-!
# The cubic sample: the grid's viscous response read at fourth order

The budget is `6^t` units. A unit's address is `t` hops (`MassShell.Hop`), and its reading on
axis `a` is the drift of its address, `x_a = MassShell.drift a`. The sample is built tick by
tick: one tick joins six bodies of equal count, one for each hop put in front of every address
(`sample`). It is one population taken whole.

With `N = 6^t`, `S2 = Σ x_a²`, `S4 = Σ x_a⁴` and `S22 = Σ x_a² x_b²` (`a ≠ b`):
`3·S2 = t·N`, `9·S22 = t·(t−1)·N` and `S4 − 3·S22 = S2`. The fourth-order table
`Σ x_a x_b x_c x_d` has the cubic shape `S22 × (pairings) + κ × (all four equal)` with
`κ = S4 − 3·S22`, so its contraction with a push is `ViscousResponse.cubicForm S22 S22 κ`.
The cubic coefficient read from the sample is `S2`: it is not zero, the form is Newtonian
exactly when `t = 0`, and against `η = S22` it stands at `(t − 1)·κ = 3·η`.
Everything is on lists, `TwoReadings.sum`, `ℤ` or a general commutative ring.
No statement here uses `Classical.choice`.

## Main statements
* `CubicSample.count_eq` — the sample has `6^t` units.
* `CubicSample.m1_zero` — the drift on every axis adds to zero over the sample.
* `CubicSample.m2_closed`, `m4_closed` — the second- and fourth-order tables, cleared.
* `CubicSample.three_S2`, `nine_S22`, `three_S4`, `cubic_eq_S2` — identity (a).
* `CubicSample.m4_shape`, `m4_zero_unless_paired` — the cubic shape of the fourth-order table.
* `CubicSample.response_cubic` — the contraction with any push is `cubicForm S22 S22 κ`.
* `CubicSample.read_cubic_sample`, `coefficients_read` — the cubic coefficient read is `S2`.
* `CubicSample.newtonian_iff_zero_ticks` — the response is Newtonian exactly when `t = 0`.
* `CubicSample.rate`, `rate_scaled` — `(t − 1)·κ = 3·η`, and at `t = L²·t₀`.
* `CubicSample.tilt` — a push that tilts the units by `xᵀ A x` changes `Σ x_a x_b` by the
  contraction.
* `CubicSample.cov_drift`, `stress_sample` — the second-order table is the covariance of the
  drifts, the part carried between bodies in `Stress.stress_flatten_equal`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace CubicSample

open TwoReadings MassShell ViscousResponse

/-! ## The sample -/

/-- the six hops -/
def hops : List Hop :=
  [((0 : Fin 3), true), ((0 : Fin 3), false), ((1 : Fin 3), true), ((1 : Fin 3), false),
   ((2 : Fin 3), true), ((2 : Fin 3), false)]

/-- The cubic sample, tick by tick: six bodies of equal count, one for each hop put in front of
every address of the sample before. -/
def sample : ℕ → List (List Hop)
  | 0 => [[]]
  | t + 1 => (hops.map fun h => (sample t).map (fun u => h :: u)).flatten

/-- the count of the sample, `N` -/
def count (t : ℕ) : ℤ := cnt (sample t)

/-- `Σ x_a` -/
def m1 (a : Fin 3) (t : ℕ) : ℤ := TwoReadings.sum (fun u => drift a u) (sample t)
/-- `Σ x_a x_b` -/
def m2 (a b : Fin 3) (t : ℕ) : ℤ := TwoReadings.sum (fun u => drift a u * drift b u) (sample t)
/-- `Σ x_a x_b x_c x_d`, the fourth-order table -/
def m4 (a b c d : Fin 3) (t : ℕ) : ℤ :=
  TwoReadings.sum (fun u => drift a u * drift b u * drift c u * drift d u) (sample t)

/-- one when the two axes are the same -/
def δ (a b : Fin 3) : ℤ := if a = b then 1 else 0
/-- one when the four axes are the same -/
def δ4 (a b c d : Fin 3) : ℤ := if a = b ∧ a = c ∧ a = d then 1 else 0
/-- the three ways four axes pair up -/
def pairing (a b c d : Fin 3) : ℤ := δ a b * δ c d + δ a c * δ b d + δ a d * δ b c

/-- A sum over the sample one tick on is the sum, over the sample, of the six hops put in front. -/
theorem sum_sample_succ {R : Type} [CommRing R] (f : List Hop → R) (t : ℕ) :
    TwoReadings.sum f (sample (t + 1))
      = TwoReadings.sum (fun u => TwoReadings.sum (fun h => f (h :: u)) hops) (sample t) := by
  rw [sample, sum_flatten, sum_map]
  simp only [sum_map]
  exact sum_comm (fun h u => f (h :: u)) (sample t) hops

/-! ## One hop: the six hops read at first to fourth order -/

theorem hop1 (a : Fin 3) : TwoReadings.sum (fun h => comp a h) hops = 0 := by
  revert a; decide
theorem hop2 (a b : Fin 3) : TwoReadings.sum (fun h => comp a h * comp b h) hops = 2 * δ a b := by
  revert a b; decide
theorem hop3 (a b c : Fin 3) :
    TwoReadings.sum (fun h => comp a h * comp b h * comp c h) hops = 0 := by
  revert a b c; decide
theorem hop4 (a b c d : Fin 3) :
    TwoReadings.sum (fun h => comp a h * comp b h * comp c h * comp d h) hops = 2 * δ4 a b c d := by
  revert a b c d; decide

theorem cnt_hops : (cnt hops : ℤ) = 6 := rfl

theorem inner1 (a : Fin 3) (xa : ℤ) :
    TwoReadings.sum (fun h => comp a h + xa) hops = 6 * xa := by
  simp only [sum_add, sum_const, hop1, cnt_hops]; ring

theorem inner2 (a b : Fin 3) (xa xb : ℤ) :
    TwoReadings.sum (fun h => (comp a h + xa) * (comp b h + xb)) hops
      = 2 * δ a b + 6 * (xa * xb) := by
  have e : (fun h => (comp a h + xa) * (comp b h + xb))
      = fun h => comp a h * comp b h + (xb * comp a h + (xa * comp b h + xa * xb)) :=
    funext fun h => by ring
  rw [e]
  simp only [sum_add, sum_mul_left, sum_const, hop2, hop1, cnt_hops]; ring

theorem inner4 (a b c d : Fin 3) (xa xb xc xd : ℤ) :
    TwoReadings.sum (fun h => (comp a h + xa) * (comp b h + xb) * (comp c h + xc) * (comp d h + xd))
        hops
      = 2 * δ4 a b c d
        + 2 * (δ a b * (xc * xd) + δ a c * (xb * xd) + δ a d * (xb * xc)
          + δ b c * (xa * xd) + δ b d * (xa * xc) + δ c d * (xa * xb))
        + 6 * (xa * xb * xc * xd) := by
  have e : (fun h => (comp a h + xa) * (comp b h + xb) * (comp c h + xc) * (comp d h + xd))
      = fun h => comp a h * comp b h * comp c h * comp d h
        + (xd * (comp a h * comp b h * comp c h) + (xc * (comp a h * comp b h * comp d h)
        + (xb * (comp a h * comp c h * comp d h) + (xa * (comp b h * comp c h * comp d h)
        + ((xc * xd) * (comp a h * comp b h) + ((xb * xd) * (comp a h * comp c h)
        + ((xb * xc) * (comp a h * comp d h) + ((xa * xd) * (comp b h * comp c h)
        + ((xa * xc) * (comp b h * comp d h) + ((xa * xb) * (comp c h * comp d h)
        + ((xb * xc * xd) * comp a h + ((xa * xc * xd) * comp b h
        + ((xa * xb * xd) * comp c h + ((xa * xb * xc) * comp d h
        + xa * xb * xc * xd)))))))))))))) :=
    funext fun h => by ring
  rw [e]
  simp only [sum_add, sum_mul_left, sum_const, hop4, hop3, hop2, hop1, cnt_hops]; ring

/-! ## One tick: the recurrences -/

theorem count_succ (t : ℕ) : count (t + 1) = 6 * count t := by
  simp only [count]
  rw [cnt_eq_sum, sum_sample_succ, cnt_eq_sum, ← sum_mul_left]
  exact congrArg (fun f => TwoReadings.sum f (sample t)) (funext fun _ => rfl)

theorem m1_succ (a : Fin 3) (t : ℕ) : m1 a (t + 1) = 6 * m1 a t := by
  simp only [m1]
  rw [sum_sample_succ]
  simp only [drift_cons, inner1]
  exact sum_mul_left 6 (fun u => drift a u) (sample t)

theorem m2_succ (a b : Fin 3) (t : ℕ) :
    m2 a b (t + 1) = 2 * δ a b * count t + 6 * m2 a b t := by
  simp only [m2, count]
  rw [sum_sample_succ]
  simp only [drift_cons, inner2, sum_add, sum_const, sum_mul_left]

theorem m4_succ (a b c d : Fin 3) (t : ℕ) :
    m4 a b c d (t + 1)
      = 2 * δ4 a b c d * count t
        + 2 * (δ a b * m2 c d t + δ a c * m2 b d t + δ a d * m2 b c t
          + δ b c * m2 a d t + δ b d * m2 a c t + δ c d * m2 a b t)
        + 6 * m4 a b c d t := by
  simp only [m4, m2, count]
  rw [sum_sample_succ]
  simp only [drift_cons, inner4, sum_add, sum_const, sum_mul_left]

/-! ## The closed forms -/

/-- The sample has `6^t` units. -/
theorem count_eq : ∀ t : ℕ, count t = 6 ^ t
  | 0 => rfl
  | t + 1 => by rw [count_succ, count_eq t]; ring

/-- The drift on every axis adds to zero over the sample. -/
theorem m1_zero (a : Fin 3) : ∀ t : ℕ, m1 a t = 0
  | 0 => by revert a; decide
  | t + 1 => by rw [m1_succ, m1_zero a t]; ring

theorem m2_zero (a b : Fin 3) : m2 a b 0 = 0 := by revert a b; decide
theorem m4_zero (a b c d : Fin 3) : m4 a b c d 0 = 0 := by revert a b c d; decide

/-- The second-order table: `3 · Σ x_a x_b = δ_ab · t · N`. -/
theorem m2_closed (a b : Fin 3) : ∀ t : ℕ, 3 * m2 a b t = δ a b * t * count t
  | 0 => by rw [m2_zero]; push_cast; ring
  | t + 1 => by
      have ih := m2_closed a b t
      rw [m2_succ, count_succ,
        show 3 * (2 * δ a b * count t + 6 * m2 a b t) = 6 * δ a b * count t + 6 * (3 * m2 a b t)
          by ring, ih]
      push_cast; ring

/-- The fourth-order table: `9 · Σ x_a x_b x_c x_d = t(t−1)N × (pairings) + 3tN × (all equal)`. -/
theorem m4_closed (a b c d : Fin 3) : ∀ t : ℕ,
    9 * m4 a b c d t
      = (t : ℤ) * ((t : ℤ) - 1) * count t * pairing a b c d + 3 * (t : ℤ) * count t * δ4 a b c d
  | 0 => by rw [m4_zero]; push_cast; ring
  | t + 1 => by
      have ih := m4_closed a b c d t
      have hab := m2_closed a b t
      have hac := m2_closed a c t
      have had := m2_closed a d t
      have hbc := m2_closed b c t
      have hbd := m2_closed b d t
      have hcd := m2_closed c d t
      rw [m4_succ, count_succ,
        show 9 * (2 * δ4 a b c d * count t
            + 2 * (δ a b * m2 c d t + δ a c * m2 b d t + δ a d * m2 b c t
              + δ b c * m2 a d t + δ b d * m2 a c t + δ c d * m2 a b t)
            + 6 * m4 a b c d t)
          = 18 * δ4 a b c d * count t
            + 6 * (δ a b * (3 * m2 c d t) + δ a c * (3 * m2 b d t) + δ a d * (3 * m2 b c t)
              + δ b c * (3 * m2 a d t) + δ b d * (3 * m2 a c t) + δ c d * (3 * m2 a b t))
            + 6 * (9 * m4 a b c d t) by ring,
        hab, hac, had, hbc, hbd, hcd, ih]
      push_cast
      simp only [pairing]; ring

/-! ## Identity (a) -/

theorem cancel3 {x y : ℤ} (h : 3 * x = 3 * y) : x = y := Int.eq_of_mul_eq_mul_left (by decide) h
theorem cancel9 {x y : ℤ} (h : 9 * x = 9 * y) : x = y := Int.eq_of_mul_eq_mul_left (by decide) h

theorem δ_self (a : Fin 3) : δ a a = 1 := by simp [δ]
theorem δ_ne {a b : Fin 3} (hab : a ≠ b) : δ a b = 0 := by simp [δ, hab]
theorem δ4_self (a : Fin 3) : δ4 a a a a = 1 := by simp [δ4]
theorem δ4_ne {a b : Fin 3} (hab : a ≠ b) : δ4 a a b b = 0 := by simp [δ4, hab]

/-- `3·S2 = t·N` on every axis. -/
theorem three_S2 (a : Fin 3) (t : ℕ) : 3 * m2 a a t = t * count t := by
  rw [m2_closed, δ_self]; ring

/-- the drifts on two different axes do not vary together -/
theorem m2_ne {a b : Fin 3} (hab : a ≠ b) (t : ℕ) : m2 a b t = 0 := by
  apply cancel3; rw [m2_closed, δ_ne hab]; ring

/-- `9·S22 = t·(t−1)·N` on every pair of different axes. -/
theorem nine_S22 {a b : Fin 3} (hab : a ≠ b) (t : ℕ) :
    9 * m4 a a b b t = (t : ℤ) * ((t : ℤ) - 1) * count t := by
  rw [m4_closed]; simp only [pairing, δ_self, δ_ne hab, δ4_ne hab]; ring

/-- `3·S4 = t²·N` on every axis. -/
theorem three_S4 (a : Fin 3) (t : ℕ) : 3 * m4 a a a a t = (t : ℤ) * t * count t := by
  apply cancel3
  have h := m4_closed a a a a t
  simp only [pairing, δ_self, δ4_self] at h
  rw [show 3 * (3 * m4 a a a a t) = 9 * m4 a a a a t by ring, h]; ring

/-- The cubic reading is the second-moment reading: `S4 − 3·S22 = S2`. -/
theorem cubic_eq_S2 {a b : Fin 3} (hab : a ≠ b) (t : ℕ) :
    m4 a a a a t - 3 * m4 a a b b t = m2 a a t := by
  apply cancel9
  have h4 := three_S4 a t
  have h22 := nine_S22 hab t
  have h2 := three_S2 a t
  rw [show 9 * (m4 a a a a t - 3 * m4 a a b b t) = 3 * (3 * m4 a a a a t) - 3 * (9 * m4 a a b b t)
    by ring, show 9 * m2 a a t = 3 * (3 * m2 a a t) by ring, h4, h22, h2]; ring

/-! ## The cubic shape and the response -/

/-- `S2`, read on axis 0 -/
def S2 (t : ℕ) : ℤ := m2 0 0 t
/-- `S4`, read on axis 0 -/
def S4 (t : ℕ) : ℤ := m4 0 0 0 0 t
/-- `S22`, read on axes 0 and 1: the coefficient `η` -/
def S22 (t : ℕ) : ℤ := m4 0 0 1 1 t
/-- the cubic coefficient `κ = S4 − 3·S22` -/
def kappa (t : ℕ) : ℤ := S4 t - 3 * S22 t

/-- The cubic coefficient is `S2`. -/
theorem kappa_eq_S2 (t : ℕ) : kappa t = S2 t := cubic_eq_S2 (by decide) t

theorem nine_kappa (t : ℕ) : 9 * kappa t = 3 * (t : ℤ) * count t := by
  rw [kappa_eq_S2, S2, show 9 * m2 0 0 t = 3 * (3 * m2 0 0 t) by ring, three_S2]; ring

/-- The fourth-order table has the cubic shape: `S22` on each pairing, `κ` when all four
axes are one. -/
theorem m4_shape (a b c d : Fin 3) (t : ℕ) :
    m4 a b c d t = S22 t * pairing a b c d + kappa t * δ4 a b c d := by
  apply cancel9
  have h := m4_closed a b c d t
  have h1 : 9 * S22 t = (t : ℤ) * ((t : ℤ) - 1) * count t := nine_S22 (by decide) t
  have hk := nine_kappa t
  rw [h, show 9 * (S22 t * pairing a b c d + kappa t * δ4 a b c d)
      = (9 * S22 t) * pairing a b c d + (9 * kappa t) * δ4 a b c d by ring, h1, hk]

theorem δ4_of_pairing : ∀ a b c d : Fin 3, pairing a b c d = 0 → δ4 a b c d = 0 := by decide

/-- The fourth-order table is zero unless its four axes pair up. -/
theorem m4_zero_unless_paired (a b c d : Fin 3) (t : ℕ) (hp : pairing a b c d = 0) :
    m4 a b c d t = 0 := by
  rw [m4_shape, hp, δ4_of_pairing a b c d hp]; ring

/-- a statement on the three axes is its three cases -/
theorem fin3_cases (P : Fin 3 → Prop) (h0 : P 0) (h1 : P 1) (h2 : P 2) : ∀ a, P a
  | ⟨0, _⟩ => h0
  | ⟨1, _⟩ => h1
  | ⟨2, _⟩ => h2
  | ⟨n + 3, h⟩ => absurd h (Nat.not_lt.mpr (Nat.le_add_left 3 n))

section Response
variable {R : Type} [CommRing R]

/-- the fourth-order table in a ring -/
def M (t : ℕ) (a b c d : Fin 3) : R := ((m4 a b c d t : ℤ) : R)

/-- the contraction of the fourth-order table with a push `A`: `Σ_c Σ_d M a b c d · A c d` -/
def response (t : ℕ) (A : Fin 3 → Fin 3 → R) (a b : Fin 3) : R :=
  M t a b 0 0 * A 0 0 + M t a b 0 1 * A 0 1 + M t a b 0 2 * A 0 2
  + M t a b 1 0 * A 1 0 + M t a b 1 1 * A 1 1 + M t a b 1 2 * A 1 2
  + M t a b 2 0 * A 2 0 + M t a b 2 1 * A 2 1 + M t a b 2 2 * A 2 2

/-- The contraction with any push is the cubic form with `η = ζ = S22` and `κ = S4 − 3·S22`. -/
theorem response_cubic (t : ℕ) (A : Fin 3 → Fin 3 → R) (a b : Fin 3) :
    response t A a b = cubicForm (S22 t : R) (S22 t : R) (kappa t : R) A a b := by
  have key : ∀ a b : Fin 3,
      response t A a b = cubicForm (S22 t : R) (S22 t : R) (kappa t : R) A a b := by
    apply fin3_cases <;> apply fin3_cases <;>
      (simp only [response, M, m4_shape, pairing, δ, δ4]; push_cast; simp [cubicForm, tr]; ring)
  exact key a b

/-- The cubic coefficient read from the sample by the three pushes is `S2`. -/
theorem read_cubic_sample (t : ℕ) :
    response t (extensionPush : Fin 3 → Fin 3 → R) 0 0 - 2 * response t shearPush 0 1
      - response t extensionPush 1 1 = (S2 t : R) := by
  rw [response_cubic, response_cubic, response_cubic, read_cubic, kappa_eq_S2]

/-- The response fixes its coefficients: `η = ζ = S22` and `κ = S2`. -/
theorem coefficients_read (t : ℕ) (η ζ κ : R)
    (fits : ∀ A a b, response t A a b = cubicForm η ζ κ A a b) :
    η = (S22 t : R) ∧ ζ = (S22 t : R) ∧ κ = (S2 t : R) := by
  have h := coefficients_unique (S22 t : R) (S22 t : R) (kappa t : R) η ζ κ
    (fun A a b => (response_cubic t A a b).symm.trans (fits A a b))
  rw [kappa_eq_S2] at h
  exact ⟨h.1.symm, h.2.1.symm, h.2.2.symm⟩

end Response

/-- `t·6^t` is zero only at no ticks -/
theorem ticks_zero (t : ℕ) (h : (t : ℤ) * 6 ^ t = 0) : t = 0 := by
  have h' : ((t * 6 ^ t : ℕ) : ℤ) = ((0 : ℕ) : ℤ) := by push_cast; exact h
  have hn : t * 6 ^ t = 0 := Int.ofNat.inj h'
  rcases Nat.mul_eq_zero.1 hn with ht | h6
  · exact ht
  · exact absurd h6 (Nat.pos_iff_ne_zero.1 (Nat.pow_pos (by decide)))

/-- The response read from the sample is Newtonian exactly when no tick has been taken. -/
theorem newtonian_iff_zero_ticks (t : ℕ) :
    (∀ (A : Fin 3 → Fin 3 → ℤ) (a b : Fin 3),
        response t A a b = cubicForm (S22 t) (S22 t) 0 A a b) ↔ t = 0 := by
  have hr : ∀ (A : Fin 3 → Fin 3 → ℤ) (a b : Fin 3),
      response t A a b = cubicForm (S22 t) (S22 t) (kappa t) A a b := fun A a b => by
    rw [response_cubic]; simp only [Int.cast_id]
  have h3 := three_S2 0 t
  rw [count_eq] at h3
  constructor
  · intro h
    have hk := (newtonian_iff (S22 t) (S22 t) (kappa t)).1
      (fun A a b => (hr A a b).symm.trans (h A a b))
    rw [kappa_eq_S2, S2] at hk
    rw [hk] at h3
    have h0 : (t : ℤ) * 6 ^ t = 0 := by rw [← h3]; ring
    exact ticks_zero t h0
  · intro ht
    subst ht
    intro A a b
    rw [hr]
    have hk : kappa 0 = 0 := by rw [kappa_eq_S2, S2, m2_zero]
    rw [hk]

/-- The rate between levels: `(t − 1)·κ = 3·η`. -/
theorem rate (t : ℕ) : ((t : ℤ) - 1) * kappa t = 3 * S22 t := by
  apply cancel9
  have hk := nine_kappa t
  have h1 : 9 * S22 t = (t : ℤ) * ((t : ℤ) - 1) * count t := nine_S22 (by decide) t
  rw [show 9 * (((t : ℤ) - 1) * kappa t) = ((t : ℤ) - 1) * (9 * kappa t) by ring,
    show 9 * (3 * S22 t) = 3 * (9 * S22 t) by ring, hk, h1]; ring

/-- The rate when the tick count is `L²·t₀`: `(L²t₀ − 1)·κ = 3·η`, and `3·S2 = L²t₀·N`. -/
theorem rate_scaled (L t₀ : ℕ) :
    ((L : ℤ) ^ 2 * t₀ - 1) * kappa (L ^ 2 * t₀) = 3 * S22 (L ^ 2 * t₀)
      ∧ 3 * S2 (L ^ 2 * t₀) = (L : ℤ) ^ 2 * t₀ * count (L ^ 2 * t₀) := by
  have h1 := rate (L ^ 2 * t₀)
  have h2 := three_S2 0 (L ^ 2 * t₀)
  push_cast at h1 h2
  exact ⟨h1, h2⟩

/-! ## The tie to the stress -/

/-- `xᵀ A x` on a unit -/
def quad (A : Fin 3 → Fin 3 → ℤ) (u : List Hop) : ℤ :=
  A 0 0 * (drift 0 u * drift 0 u) + A 0 1 * (drift 0 u * drift 1 u) + A 0 2 * (drift 0 u * drift 2 u)
  + A 1 0 * (drift 1 u * drift 0 u) + A 1 1 * (drift 1 u * drift 1 u) + A 1 2 * (drift 1 u * drift 2 u)
  + A 2 0 * (drift 2 u * drift 0 u) + A 2 1 * (drift 2 u * drift 1 u) + A 2 2 * (drift 2 u * drift 2 u)

/-- A push `A` that tilts every unit's weight from `w` to `w + xᵀ A x` changes the second-order
table `Σ x_a x_b` by exactly the contraction of the fourth-order table with `A`. -/
theorem tilt (w : ℤ) (A : Fin 3 → Fin 3 → ℤ) (a b : Fin 3) (t : ℕ) :
    TwoReadings.sum (fun u => (w + quad A u) * (drift a u * drift b u)) (sample t)
      = w * m2 a b t + response t A a b := by
  have e : (fun u => (w + quad A u) * (drift a u * drift b u))
      = fun u => w * (drift a u * drift b u)
        + (A 0 0 * (drift a u * drift b u * drift 0 u * drift 0 u)
        + (A 0 1 * (drift a u * drift b u * drift 0 u * drift 1 u)
        + (A 0 2 * (drift a u * drift b u * drift 0 u * drift 2 u)
        + (A 1 0 * (drift a u * drift b u * drift 1 u * drift 0 u)
        + (A 1 1 * (drift a u * drift b u * drift 1 u * drift 1 u)
        + (A 1 2 * (drift a u * drift b u * drift 1 u * drift 2 u)
        + (A 2 0 * (drift a u * drift b u * drift 2 u * drift 0 u)
        + (A 2 1 * (drift a u * drift b u * drift 2 u * drift 1 u)
        + A 2 2 * (drift a u * drift b u * drift 2 u * drift 2 u))))))))) := by
    funext u; simp only [quad]; ring
  rw [e]
  simp only [sum_add, sum_mul_left]
  simp only [response, M, m4, m2, Int.cast_id]
  ring

/-- The second-order table is the covariance of the drifts over the sample. -/
theorem cov_drift (a b : Fin 3) (t : ℕ) :
    cov (fun u => drift a u) (fun u => drift b u) (sample t) = count t * m2 a b t := by
  have ha := m1_zero a t
  have hb := m1_zero b t
  simp only [m1] at ha hb
  simp only [cov, ha, hb, count, m2]; ring

theorem length_sample : ∀ t : ℕ, ∀ u ∈ sample t, u.length = t
  | 0, u, hu => by simp only [sample, List.mem_singleton] at hu; rw [hu]; rfl
  | t + 1, u, hu => by
      simp only [sample, List.mem_flatten, List.mem_map] at hu
      obtain ⟨_, ⟨h, _, rfl⟩, hl⟩ := hu
      rw [List.mem_map] at hl
      obtain ⟨v, hv, rfl⟩ := hl
      simp only [List.length_cons, length_sample t v hv]

/-- All the hops of the sample, read as one tick: their stress is `N ×` the units' own stresses
added, plus `N ×` the second-order table, the part carried between the units. -/
theorem stress_sample (a b : Fin 3) (t : ℕ) :
    Stress.stress a b (sample t).flatten
      = cnt (sample t) * TwoReadings.sum (fun u => Stress.stress a b u) (sample t)
        + count t * m2 a b t := by
  rw [Stress.stress_flatten_equal a b (t : ℤ) (sample t)
    (fun u hu => by rw [length_sample t u hu]), cov_drift]

/-- A fixture beside the general statements: at two ticks, `S2 = 24`, `S22 = 8`, `S4 = 48`. -/
theorem fixture_two : S2 2 = 24 ∧ S22 2 = 8 ∧ S4 2 = 48 := by decide

end CubicSample
end Physics
end InformationTheory
