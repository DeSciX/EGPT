-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Gravity.InverseSquare

/-!
# The paper's grid as a window, and a space cut into windows

The inverse-square count (`InverseSquare.law`) depends on the window only through its number of
cells `A`. A `C × C` window listed row by row is a record of `A = C × C` flips (`grid_law`;
`C = 2r` is `InverseSquare.inverse_square`). A space cut into windows is a list of windows laid
end to end; an arrangement of two swarms on it is, window by window, a pair of records of the
window's length.

* (W5) `coin_append`, `coin_flatten`: the coincidences of the whole are the windows' added.
* (W5) `two_windows`, `level_windows`, `level_arrangement`: on one arrangement the whole's
  covariance of the two occupancies is the windows' own (weighed by the count) plus one term
  between windows: for two windows of `A` cells, the product of the two swarms' differences of
  mass between the windows (`TwoReadings.cov_append`); for `k` windows of `A` cells, the
  covariance over the windows of the two swarms' masses (`TwoReadings.cov_flatten_equal`). With
  `InverseSquare.one_arrangement` this is the whole's `area × coincidences = masses × masses +
  covariance` read through the windows'.
* (W5) `cut_law`: over every pair of arrangements of the whole of `k` windows of `A` cells,
  `(k·A) × total = m₁ × m₂ × W₁ × W₂`.

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace WindowLaw

open ThermalTick TwoReadings InverseSquare

/-! ## The paper's grid -/

/-- (W5) THE PAPER'S GRID AS A WINDOW. A `C × C` window listed row by row is a record of
`A = C × C` cells: `A × total = m₁ × m₂ × W₁ × W₂`, `W = C(C × C, m)`. -/
theorem grid_law (C m₁ m₂ : ℕ) :
    ((C * C : ℕ) : ℤ) * total (C * C) m₁ m₂
      = (m₁ : ℤ) * m₂ * ((C * C).choose m₁ : ℤ) * ((C * C).choose m₂ : ℤ) :=
  law (C * C) m₁ m₂

/-- (W5) A SPACE OF `k` WINDOWS OF `A` CELLS. Its whole is a record of `k × A` cells:
`(k·A) × total = m₁ × m₂ × W₁ × W₂`. -/
theorem cut_law (k A m₁ m₂ : ℕ) :
    ((k * A : ℕ) : ℤ) * total (k * A) m₁ m₂
      = (m₁ : ℤ) * m₂ * ((k * A).choose m₁ : ℤ) * ((k * A).choose m₂ : ℤ) :=
  law (k * A) m₁ m₂

/-! ## The coincidences add over windows -/

/-- (W5) the coincidences of two records laid end to end are the windows' added -/
theorem coin_append : ∀ (p q p' q' : List Bool), p.length = q.length →
    coin (p ++ p') (q ++ q') = coin p q + coin p' q'
  | [], [], _, _, _ => (Nat.zero_add _).symm
  | [], _ :: _, _, _, h => absurd h (Nat.succ_ne_zero _).symm
  | _ :: _, [], _, _, h => absurd h (Nat.succ_ne_zero _)
  | a :: p, b :: q, p', q', h => by
      show cond (a && b) 1 0 + coin (p ++ p') (q ++ q') = cond (a && b) 1 0 + coin p q + coin p' q'
      rw [coin_append p q p' q' (Nat.succ.inj h), Nat.add_assoc]

/-- (W5) THE WHOLE'S COINCIDENCES ARE THE WINDOWS' ADDED. A space cut into windows: `ws` lists, per
window, the two swarms' records there, of one length. -/
theorem coin_flatten : ∀ ws : List (List Bool × List Bool), (∀ w ∈ ws, w.1.length = w.2.length) →
    (coin (ws.map Prod.fst).flatten (ws.map Prod.snd).flatten : ℤ)
      = TwoReadings.sum (fun w => (coin w.1 w.2 : ℤ)) ws
  | [], _ => rfl
  | w :: ws, h => by
      rw [List.map_cons, List.map_cons, List.flatten_cons, List.flatten_cons,
        coin_append _ _ _ _ (h w (List.mem_cons_self ..)), Nat.cast_add,
        coin_flatten ws (fun v hv => h v (List.mem_cons_of_mem w hv))]
      rfl

/-! ## One arrangement, window by window -/

/-- the occupancy of the first swarm, cell by cell -/
abbrev occ₁ (x : Bool × Bool) : ℤ := bit x.1

/-- the occupancy of the second swarm, cell by cell -/
abbrev occ₂ (x : Bool × Bool) : ℤ := bit x.2

/-- (W5) TWO WINDOWS OF `A` CELLS. On one arrangement, the whole's covariance of the two
occupancies is the windows' own, weighed, plus the product of the two swarms' differences of
mass between the windows: `A·A·cov(whole) = 2A·(A·cov₁ + A·cov₂) + (A·m₁′ − A·m₁)(A·m₂′ − A·m₂)`;
and the whole's `2A × coincidences = M₁ × M₂ + cov(whole)`. -/
theorem two_windows (A : ℕ) (p q p' q' : List Bool) (hp : p.length = A) (hq : q.length = A)
    (hp' : p'.length = A) (hq' : q'.length = A) :
    (A : ℤ) * A * cov occ₁ occ₂ (List.zip (p ++ p') (q ++ q'))
        = ((A : ℤ) + A) * ((A : ℤ) * cov occ₁ occ₂ (List.zip p q) + (A : ℤ) * cov occ₁ occ₂ (List.zip p' q'))
          + ((A : ℤ) * numOnes p' - (A : ℤ) * numOnes p) * ((A : ℤ) * numOnes q' - (A : ℤ) * numOnes q)
      ∧ (((A : ℤ) + A) * coin (p ++ p') (q ++ q')
        = (numOnes (p ++ p') : ℤ) * numOnes (q ++ q') + cov occ₁ occ₂ (List.zip (p ++ p') (q ++ q'))) := by
  have hpq : p.length = q.length := by rw [hp, hq]
  have hpq' : p'.length = q'.length := by rw [hp', hq']
  refine ⟨?_, ?_⟩
  · have e := cov_append occ₁ occ₂ (List.zip p q) (List.zip p' q')
    rw [← zip_append p q p' q' hpq, cnt_zip p q hpq, cnt_zip p' q' hpq', hp, hp',
      sum_fst_zip p q hpq, sum_fst_zip p' q' hpq', sum_snd_zip p q hpq, sum_snd_zip p' q' hpq'] at e
    rw [e]
  · have e := one_arrangement (p ++ p') (q ++ q') (by rw [List.length_append, List.length_append, hpq, hpq'])
    rw [List.length_append, hp, hp', Nat.cast_add] at e
    exact e

/-- (W5) THE LEVEL LAW ON ONE ARRANGEMENT. A space cut into windows of `A` cells each: the whole's
covariance of the two occupancies is the count of windows times the windows' covariances added,
plus the covariance over the windows of the two swarms' masses. -/
theorem level_windows (A : ℕ) (ws : List (List Bool × List Bool))
    (hA : ∀ w ∈ ws, w.1.length = A ∧ w.2.length = A) :
    cov occ₁ occ₂ (List.zip (ws.map Prod.fst).flatten (ws.map Prod.snd).flatten)
      = cnt ws * TwoReadings.sum (fun w => cov occ₁ occ₂ (List.zip w.1 w.2)) ws
        + cov (fun w => (numOnes w.1 : ℤ)) (fun w => (numOnes w.2 : ℤ)) ws := by
  have hl : ∀ w ∈ ws, w.1.length = w.2.length := fun w hw => by rw [(hA w hw).1, (hA w hw).2]
  rw [zip_flatten ws hl]
  have equal : ∀ b ∈ ws.map (fun w => List.zip w.1 w.2), (cnt b : ℤ) = (A : ℤ) := by
    intro b hb
    obtain ⟨w, hw, e⟩ := List.mem_map.mp hb
    rw [← e, cnt_zip w.1 w.2 (hl w hw), (hA w hw).1]
  rw [cov_flatten_equal occ₁ occ₂ (A : ℤ) _ equal, cnt_map, sum_map, cov_map]
  refine congrArg (fun z => cnt ws * TwoReadings.sum (fun w => cov occ₁ occ₂ (List.zip w.1 w.2)) ws + z) ?_
  exact cov_congr_mem _ _ _ _ ws (fun w hw => sum_fst_zip w.1 w.2 (hl w hw))
    (fun w hw => sum_snd_zip w.1 w.2 (hl w hw))

/-- (W5) THE WHOLE'S LAW READ THROUGH ITS WINDOWS, on one arrangement: with `M₁`, `M₂` the whole
masses and `k` windows of `A` cells,
`(k·A) × Σ coinᵢ = M₁ × M₂ + k × Σ covᵢ + cov over the windows of (m₁ᵢ, m₂ᵢ)`. -/
theorem level_arrangement (A : ℕ) (ws : List (List Bool × List Bool))
    (hA : ∀ w ∈ ws, w.1.length = A ∧ w.2.length = A) :
    (cnt ws * (A : ℤ)) * TwoReadings.sum (fun w => (coin w.1 w.2 : ℤ)) ws
      = (numOnes (ws.map Prod.fst).flatten : ℤ) * numOnes (ws.map Prod.snd).flatten
        + (cnt ws * TwoReadings.sum (fun w => cov occ₁ occ₂ (List.zip w.1 w.2)) ws
          + cov (fun w => (numOnes w.1 : ℤ)) (fun w => (numOnes w.2 : ℤ)) ws) := by
  have hl : ∀ w ∈ ws, w.1.length = w.2.length := fun w hw => by rw [(hA w hw).1, (hA w hw).2]
  have len1 : ∀ vs : List (List Bool × List Bool), (∀ w ∈ vs, w.1.length = A ∧ w.2.length = A) →
      (((vs.map Prod.fst).flatten.length : ℕ) : ℤ) = cnt vs * (A : ℤ) := by
    intro vs
    induction vs with
    | nil => intro _; show ((0 : ℕ) : ℤ) = 0 * (A : ℤ); rw [Nat.cast_zero, zero_mul]
    | cons v vs ih =>
        intro h
        rw [List.map_cons, List.flatten_cons, List.length_append, Nat.cast_add,
          ih (fun w hw => h w (List.mem_cons_of_mem v hw)), (h v (List.mem_cons_self ..)).1]
        show (A : ℤ) + cnt vs * A = (1 + cnt vs) * A
        ring
  have hlen : (ws.map Prod.fst).flatten.length = (ws.map Prod.snd).flatten.length := by
    have : ∀ vs : List (List Bool × List Bool), (∀ w ∈ vs, w.1.length = w.2.length) →
        (vs.map Prod.fst).flatten.length = (vs.map Prod.snd).flatten.length := by
      intro vs
      induction vs with
      | nil => intro _; rfl
      | cons v vs ih =>
          intro h
          rw [List.map_cons, List.map_cons, List.flatten_cons, List.flatten_cons, List.length_append,
            List.length_append, h v (List.mem_cons_self ..), ih (fun w hw => h w (List.mem_cons_of_mem v hw))]
    exact this ws hl
  have e : (((ws.map Prod.fst).flatten.length : ℕ) : ℤ) * coin (ws.map Prod.fst).flatten (ws.map Prod.snd).flatten
      = (numOnes (ws.map Prod.fst).flatten : ℤ) * numOnes (ws.map Prod.snd).flatten
        + cov occ₁ occ₂ (List.zip (ws.map Prod.fst).flatten (ws.map Prod.snd).flatten) :=
    one_arrangement (ws.map Prod.fst).flatten (ws.map Prod.snd).flatten hlen
  rw [len1 ws hA, coin_flatten ws hl, level_windows A ws hA] at e
  exact e

end WindowLaw
end Physics
end InformationTheory
