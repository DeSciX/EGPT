-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Gravity.InverseSquare
public import LongWay.Further.Partition

/-!
# One arrangement, any sub-population, any partition

The population is two lists `P`, `Q` of records of length `A` (any lists: the two whole swarms,
one orbit of the shift, one record each), read on the `A` cells. Each cell carries two readings:
how many records of `P` occupy it (`occupation P`) and how many of `Q`. The law of the
coincidences is carried through every level, with the carried term an exact covariance
(`TwoReadings.cov`), by the shape of the entropy proof: the population parts into
sub-populations, the window parts into halves, down to a budget of one.

* (U1) `sub_population`: `A × Σ_P Σ_Q coin = M_P × M_Q + cov (occupation P) (occupation Q)`.
* (U2) `uniform_left`, `uniform_right`: a reading constant over the cells carries no covariance
  (`Partition.cov_const_left`), so `A × T(P,Q) = M_P × M_Q` exactly. Corollaries: `law_again`
  (the whole law, re-derived), `swarm_left`, and `one_against_swarm`: ONE arrangement `p` against the whole
  swarm of the other, `A × Σ_q coin p q = numOnes p × m₂ × C(A, m₂)`.
* (U3) `cov_occupation_append`, `cov_records`, `cov_records_both`, `sub_population_records`:
  the carried term adds over any partition of the population, down to one record each, where it
  is `one_arrangement`'s covariance (`cell_reading_is_one_arrangement`).
* (U4) `window_cut`, `window_cut_coin`: any cut of the window of one pair, by
  `TwoReadings.cov_append`; `halves_join`, `halves_join_coin`: equal halves, one term per join.
* (U5) `cov_eq_between`, `down_to_one`: a window of `2^t` cells cut by halves `t` times:
  `2^t × coin p q = numOnes p × numOnes q + Partition.between t (bit ∘ fst) (bit ∘ snd) (zip p q)`,
  the between terms one per join, each weighed by `2` to its depth; `down_to_one_even_left`,
  `down_to_one_even_right`: when one record has equal mass in the two halves at every join (its
  `Partition.halfGaps` all zero), `2^t × coin p q = numOnes p × numOnes q`.

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace OneArrangement

open Records ThermalTick TwoReadings InverseSquare

/-! ## (U1) Any sub-population -/

/-- the occupation of a list of records at cell `i`: how many of the records occupy it -/
def occupation (P : List (List Bool)) (i : ℕ) : ℤ := sum (fun p => bit (occ p i)) P

theorem cnt_cells : ∀ A : ℕ, (cnt (cells A) : ℤ) = A
  | 0 => rfl
  | n + 1 => by
      show 1 + (cnt ((cells n).map Nat.succ) : ℤ) = ((n + 1 : ℕ) : ℤ)
      rw [cnt_map, cnt_cells n]; push_cast; ring

theorem mem_cells : ∀ {A i : ℕ}, i ∈ cells A → i < A
  | 0, _, h => absurd h List.not_mem_nil
  | A + 1, i, h => by
      have h' : i ∈ 0 :: (cells A).map Nat.succ := h
      rcases List.mem_cons.mp h' with e | h''
      · rw [e]; exact Nat.succ_pos A
      · obtain ⟨j, hj, e⟩ := List.mem_map.mp h''
        rw [← e]; exact Nat.succ_lt_succ (mem_cells hj)

/-- a record's mass, read cell by cell -/
theorem numOnes_cells : ∀ (A : ℕ) (p : List Bool), p.length = A →
    sum (fun i => bit (occ p i)) (cells A) = numOnes p
  | 0, [], _ => rfl
  | 0, _ :: _, hp => absurd hp (Nat.succ_ne_zero _)
  | _ + 1, [], hp => absurd hp (Nat.succ_ne_zero _).symm
  | A + 1, a :: p, hp => by
      show bit (occ (a :: p) 0) + sum (fun i => bit (occ (a :: p) i)) ((cells A).map Nat.succ) = _
      rw [sum_map, numOnes_cons]
      show bit a + sum (fun i => bit (occ p i)) (cells A) = _
      rw [numOnes_cells A p (Nat.succ.inj hp)]

/-- the occupation added over the cells is the population's mass -/
theorem sum_occupation_cells (A : ℕ) (P : List (List Bool)) (hP : ∀ p ∈ P, p.length = A) :
    sum (occupation P) (cells A) = sum (fun p => (numOnes p : ℤ)) P := by
  have e := sum_comm (fun p i => bit (occ p i)) (cells A) P
  rw [show sum (occupation P) (cells A)
      = sum (fun i => sum (fun p => bit (occ p i)) P) (cells A) from rfl, ← e]
  exact sum_congr_mem _ _ P (fun p hp => numOnes_cells A p (hP p hp))

/-- the product of the two occupations added over the cells is the coincidences of the two
sub-populations -/
theorem sum_occupation_mul (A : ℕ) (P Q : List (List Bool)) (hP : ∀ p ∈ P, p.length = A)
    (hQ : ∀ q ∈ Q, q.length = A) :
    sum (fun i => occupation P i * occupation Q i) (cells A)
      = sum (fun p => sum (fun q => (coin p q : ℤ)) Q) P := by
  symm
  have step : sum (fun p => sum (fun q => (coin p q : ℤ)) Q) P
      = sum (fun p => sum (fun i => bit (occ p i) * occupation Q i) (cells A)) P := by
    apply sum_congr_mem
    intro p hp
    have e : sum (fun q => (coin p q : ℤ)) Q
        = sum (fun q => sum (fun i => bit (occ p i) * bit (occ q i)) (cells A)) Q := by
      apply sum_congr_mem
      intro q hq
      exact coin_cells A p q (hP p hp) (hQ q hq)
    rw [e, sum_comm]
    exact congrArg (fun F => sum F (cells A)) (funext fun i => sum_mul_left _ _ _)
  rw [step, sum_comm]
  exact congrArg (fun F => sum F (cells A)) (funext fun i => sum_mul_right _ _ _)

/-- (U1) ANY SUB-POPULATION. For lists `P`, `Q` of records of length `A`: the area times the
coincidences of the two lists is the product of their masses plus the covariance (times `A²`)
of their occupations over the cells, carried exactly. `one_arrangement` is `P = [p]`, `Q = [q]`. -/
theorem sub_population (A : ℕ) (P Q : List (List Bool)) (hP : ∀ p ∈ P, p.length = A)
    (hQ : ∀ q ∈ Q, q.length = A) :
    (A : ℤ) * sum (fun p => sum (fun q => (coin p q : ℤ)) Q) P
      = sum (fun p => (numOnes p : ℤ)) P * sum (fun q => (numOnes q : ℤ)) Q
        + cov (occupation P) (occupation Q) (cells A) := by
  simp only [cov]
  rw [cnt_cells, sum_occupation_mul A P Q hP hQ, sum_occupation_cells A P hP,
    sum_occupation_cells A Q hQ]
  ring

/-! ## (U2) Uniformity discharges the carry -/

/-- (U2) THE CARRY DISCHARGED, LEFT. If the occupation of `P` is the same at every cell, the
law holds exactly for the pair of sub-populations, whatever `Q` is. -/
theorem uniform_left (A : ℕ) (P Q : List (List Bool)) (hP : ∀ p ∈ P, p.length = A)
    (hQ : ∀ q ∈ Q, q.length = A) (c : ℤ) (uniform : ∀ i, i < A → occupation P i = c) :
    (A : ℤ) * sum (fun p => sum (fun q => (coin p q : ℤ)) Q) P
      = sum (fun p => (numOnes p : ℤ)) P * sum (fun q => (numOnes q : ℤ)) Q := by
  rw [sub_population A P Q hP hQ,
    Partition.cov_const_left _ _ c _ (fun i hi => uniform i (mem_cells hi)), add_zero]

/-- (U2) THE CARRY DISCHARGED, RIGHT. If the occupation of `Q` is the same at every cell. -/
theorem uniform_right (A : ℕ) (P Q : List (List Bool)) (hP : ∀ p ∈ P, p.length = A)
    (hQ : ∀ q ∈ Q, q.length = A) (c : ℤ) (uniform : ∀ i, i < A → occupation Q i = c) :
    (A : ℤ) * sum (fun p => sum (fun q => (coin p q : ℤ)) Q) P
      = sum (fun p => (numOnes p : ℤ)) P * sum (fun q => (numOnes q : ℤ)) Q := by
  rw [sub_population A P Q hP hQ, cov_symm,
    Partition.cov_const_left _ _ c _ (fun i hi => uniform i (mem_cells hi)), add_zero]

/-- the swarm's mass, added over its arrangements: `m × C(A, m)` -/
theorem swarm_mass (A m : ℕ) :
    sum (fun p => (numOnes p : ℤ)) (swarm A m) = (m : ℤ) * (A.choose m : ℤ) := by
  rw [sum_congr_mem _ (fun _ => (m : ℤ)) _ (fun p hp => by
      show (numOnes p : ℤ) = m
      rw [keep_mass hp]), sum_const, swarm_count]

/-- the whole swarm's occupation is the same at every cell (`occCount_uniform`) -/
theorem swarm_uniform (A m : ℕ) :
    ∀ i, i < A → occupation (swarm A m) i = occupation (swarm A m) 0 := by
  intro i hi
  cases A with
  | zero => exact absurd hi (Nat.not_lt_zero i)
  | succ n => exact occCount_uniform n m i (Nat.le_of_lt_succ hi)

/-- (U2a) THE WHOLE SWARM AGAINST ANY LIST. -/
theorem swarm_left (A m₁ : ℕ) (Q : List (List Bool)) (hQ : ∀ q ∈ Q, q.length = A) :
    (A : ℤ) * sum (fun p => sum (fun q => (coin p q : ℤ)) Q) (swarm A m₁)
      = (m₁ : ℤ) * (A.choose m₁ : ℤ) * sum (fun q => (numOnes q : ℤ)) Q := by
  rw [uniform_left A (swarm A m₁) Q (fun p hp => len_swarm hp) hQ _ (swarm_uniform A m₁),
    swarm_mass]

/-- (U2a) THE LAW AGAIN, from U1 and U2: `A × T = m₁ × m₂ × C(A, m₁) × C(A, m₂)`. -/
theorem law_again (A m₁ m₂ : ℕ) :
    (A : ℤ) * total A m₁ m₂ = (m₁ : ℤ) * m₂ * (A.choose m₁ : ℤ) * (A.choose m₂ : ℤ) := by
  unfold total
  rw [swarm_left A m₁ (swarm A m₂) (fun q hq => len_swarm hq), swarm_mass]; ring

/-- (U2b) ONE ARRANGEMENT AGAINST THE WHOLE SWARM. For every single record `p` of length `A`:
`A × Σ_{q ∈ swarm A m₂} coin p q = numOnes p × m₂ × C(A, m₂)`, exactly, no average over `p`. -/
theorem one_against_swarm (A m₂ : ℕ) (p : List Bool) (hp : p.length = A) :
    (A : ℤ) * sum (fun q => (coin p q : ℤ)) (swarm A m₂)
      = (numOnes p : ℤ) * m₂ * (A.choose m₂ : ℤ) := by
  have h := uniform_right A [p] (swarm A m₂)
    (fun p' hp' => by rw [List.mem_singleton.mp hp']; exact hp)
    (fun q hq => len_swarm hq) _ (swarm_uniform A m₂)
  rw [sum_single, sum_single, swarm_mass] at h
  rw [h]; ring

/-! ## (U3) The partition of the population -/

theorem occupation_append (P P' : List (List Bool)) :
    occupation (P ++ P') = fun i => occupation P i + occupation P' i :=
  funext fun _ => sum_append _ P P'

/-- (U3) the carried term adds over any partition of the population -/
theorem cov_occupation_append (P P' : List (List Bool)) (g : ℕ → ℤ) (L : List ℕ) :
    cov (occupation (P ++ P')) g L = cov (occupation P) g L + cov (occupation P') g L := by
  rw [occupation_append]; exact cov_add_left _ _ _ _

/-- (U3) the covariance of a list of records is the sum of the single records' covariances -/
theorem cov_records (g : ℕ → ℤ) (L : List ℕ) : ∀ P : List (List Bool),
    cov (occupation P) g L = sum (fun p => cov (fun i => bit (occ p i)) g L) P
  | [] => Partition.cov_const_left _ g 0 L (fun _ _ => rfl)
  | p :: P => by
      have e : occupation (p :: P) = fun i => bit (occ p i) + occupation P i := rfl
      show _ = cov (fun i => bit (occ p i)) g L + sum (fun p => cov (fun i => bit (occ p i)) g L) P
      rw [e, cov_add_left, cov_records g L P]

/-- (U3) both sides parted down to one record each -/
theorem cov_records_both (L : List ℕ) (P Q : List (List Bool)) :
    cov (occupation P) (occupation Q) L
      = sum (fun p => sum (fun q => cov (fun i => bit (occ p i)) (fun i => bit (occ q i)) L) Q) P := by
  rw [cov_records (occupation Q) L P]
  apply sum_congr_mem
  intro p _
  show cov (fun i => bit (occ p i)) (occupation Q) L
    = sum (fun q => cov (fun i => bit (occ p i)) (fun i => bit (occ q i)) L) Q
  rw [cov_symm, cov_records _ L Q]
  apply sum_congr_mem
  intro q _
  exact cov_symm _ _ _

/-- (U3) a single pair's covariance over the cells is `one_arrangement`'s covariance -/
theorem cell_reading_is_one_arrangement (A : ℕ) (p q : List Bool) (hp : p.length = A)
    (hq : q.length = A) :
    cov (fun i => bit (occ p i)) (fun i => bit (occ q i)) (cells A)
      = cov (fun x : Bool × Bool => bit x.1) (fun x => bit x.2) (List.zip p q) := by
  simp only [cov]
  rw [cnt_cells, cnt_zip p q (hp.trans hq.symm), hp, ← coin_cells A p q hp hq, sum_prod_zip,
    numOnes_cells A p hp, numOnes_cells A q hq, sum_fst_zip p q (hp.trans hq.symm),
    sum_snd_zip p q (hp.trans hq.symm)]

/-- (U3) DOWN TO ONE RECORD. The carried term of two sub-populations is the sum, over every pair
of their records, of `one_arrangement`'s covariance. -/
theorem sub_population_records (A : ℕ) (P Q : List (List Bool)) (hP : ∀ p ∈ P, p.length = A)
    (hQ : ∀ q ∈ Q, q.length = A) :
    cov (occupation P) (occupation Q) (cells A)
      = sum (fun p => sum (fun q =>
          cov (fun x : Bool × Bool => bit x.1) (fun x => bit x.2) (List.zip p q)) Q) P := by
  rw [cov_records_both]
  apply sum_congr_mem
  intro p hp
  apply sum_congr_mem
  intro q hq
  exact cell_reading_is_one_arrangement A p q (hP p hp) (hQ q hq)

/-! ## (U4) The partition of the window, one arrangement -/

/-- (U4) ANY CUT OF THE WINDOW. `a = p₁.length`, `b = p₂.length`:
`a·b·cov(whole) = (a + b)·(b·cov(left) + a·cov(right)) + (a·m₂ − b·m₁)·(a·n₂ − b·n₁)`. -/
theorem window_cut (p₁ p₂ q₁ q₂ : List Bool) (h₁ : p₁.length = q₁.length)
    (h₂ : p₂.length = q₂.length) :
    (p₁.length : ℤ) * p₂.length
        * cov (fun x : Bool × Bool => bit x.1) (fun x => bit x.2) (List.zip (p₁ ++ p₂) (q₁ ++ q₂))
      = ((p₁.length : ℤ) + p₂.length)
          * (p₂.length * cov (fun x : Bool × Bool => bit x.1) (fun x => bit x.2) (List.zip p₁ q₁)
            + p₁.length * cov (fun x : Bool × Bool => bit x.1) (fun x => bit x.2) (List.zip p₂ q₂))
        + ((p₁.length : ℤ) * numOnes p₂ - p₂.length * numOnes p₁)
          * ((p₁.length : ℤ) * numOnes q₂ - p₂.length * numOnes q₁) := by
  rw [zip_append p₁ q₁ p₂ q₂ h₁]
  have w := cov_append (fun x : Bool × Bool => bit x.1) (fun x => bit x.2)
    (List.zip p₁ q₁) (List.zip p₂ q₂)
  rw [cnt_zip p₁ q₁ h₁, cnt_zip p₂ q₂ h₂, sum_fst_zip p₁ q₁ h₁, sum_fst_zip p₂ q₂ h₂,
    sum_snd_zip p₁ q₁ h₁, sum_snd_zip p₂ q₂ h₂] at w
  exact w

/-- a pair's covariance in coin and masses (`one_arrangement`) -/
theorem cov_zip_coin (p q : List Bool) (h : p.length = q.length) :
    cov (fun x : Bool × Bool => bit x.1) (fun x => bit x.2) (List.zip p q)
      = (p.length : ℤ) * coin p q - (numOnes p : ℤ) * numOnes q := by
  rw [one_arrangement p q h]; ring

/-- (U4) ANY CUT OF THE WINDOW, in coincidences and masses. -/
theorem window_cut_coin (p₁ p₂ q₁ q₂ : List Bool) (h₁ : p₁.length = q₁.length)
    (h₂ : p₂.length = q₂.length) :
    (p₁.length : ℤ) * p₂.length
        * ((p₁ ++ p₂).length * coin (p₁ ++ p₂) (q₁ ++ q₂)
          - (numOnes (p₁ ++ p₂) : ℤ) * numOnes (q₁ ++ q₂))
      = ((p₁.length : ℤ) + p₂.length)
          * (p₂.length * ((p₁.length : ℤ) * coin p₁ q₁ - (numOnes p₁ : ℤ) * numOnes q₁)
            + p₁.length * ((p₂.length : ℤ) * coin p₂ q₂ - (numOnes p₂ : ℤ) * numOnes q₂))
        + ((p₁.length : ℤ) * numOnes p₂ - p₂.length * numOnes p₁)
          * ((p₁.length : ℤ) * numOnes q₂ - p₂.length * numOnes q₁) := by
  have w := window_cut p₁ p₂ q₁ q₂ h₁ h₂
  have hl : (p₁ ++ p₂).length = (q₁ ++ q₂).length := by
    rw [List.length_append, List.length_append, h₁, h₂]
  rw [cov_zip_coin _ _ hl, cov_zip_coin _ _ h₁, cov_zip_coin _ _ h₂] at w
  exact w

/-- (U4) EQUAL HALVES. `cov(whole) = 2·(cov(left) + cov(right)) + (m₁ − m₂)·(n₁ − n₂)`: one
term per join, the product of the two records' relative masses across the cut. -/
theorem halves_join (p₁ p₂ q₁ q₂ : List Bool) (h₁ : p₁.length = q₁.length)
    (h₂ : p₂.length = q₂.length) (hh : p₁.length = p₂.length) :
    cov (fun x : Bool × Bool => bit x.1) (fun x => bit x.2) (List.zip (p₁ ++ p₂) (q₁ ++ q₂))
      = 2 * (cov (fun x : Bool × Bool => bit x.1) (fun x => bit x.2) (List.zip p₁ q₁)
          + cov (fun x : Bool × Bool => bit x.1) (fun x => bit x.2) (List.zip p₂ q₂))
        + ((numOnes p₁ : ℤ) - numOnes p₂) * ((numOnes q₁ : ℤ) - numOnes q₂) := by
  have hc : (cnt (List.zip p₁ q₁) : ℤ) = cnt (List.zip p₂ q₂) := by
    rw [cnt_zip p₁ q₁ h₁, cnt_zip p₂ q₂ h₂, hh]
  rw [zip_append p₁ q₁ p₂ q₂ h₁,
    Partition.cov_halves (fun x : Bool × Bool => bit x.1) (fun x => bit x.2) _ _ hc,
    sum_fst_zip p₁ q₁ h₁, sum_fst_zip p₂ q₂ h₂, sum_snd_zip p₁ q₁ h₁, sum_snd_zip p₂ q₂ h₂]

/-- (U4) EQUAL HALVES, in coincidences and masses. -/
theorem halves_join_coin (p₁ p₂ q₁ q₂ : List Bool) (h₁ : p₁.length = q₁.length)
    (h₂ : p₂.length = q₂.length) (hh : p₁.length = p₂.length) :
    (p₁ ++ p₂).length * (coin (p₁ ++ p₂) (q₁ ++ q₂) : ℤ)
        - (numOnes (p₁ ++ p₂) : ℤ) * numOnes (q₁ ++ q₂)
      = 2 * (((p₁.length : ℤ) * coin p₁ q₁ - (numOnes p₁ : ℤ) * numOnes q₁)
          + ((p₂.length : ℤ) * coin p₂ q₂ - (numOnes p₂ : ℤ) * numOnes q₂))
        + ((numOnes p₁ : ℤ) - numOnes p₂) * ((numOnes q₁ : ℤ) - numOnes q₂) := by
  have w := halves_join p₁ p₂ q₁ q₂ h₁ h₂ hh
  have hl : (p₁ ++ p₂).length = (q₁ ++ q₂).length := by
    rw [List.length_append, List.length_append, h₁, h₂]
  rw [cov_zip_coin _ _ hl, cov_zip_coin _ _ h₁, cov_zip_coin _ _ h₂] at w
  exact w

/-! ## (U5) Down to a budget of one -/

/-- (U5) the covariance of one pair over a window of `2^t` cells is its between total,
`Partition.between` on the zipped cells with the two occupancies -/
theorem cov_eq_between : ∀ (t : ℕ) (p q : List Bool), p.length = 2 ^ t → q.length = 2 ^ t →
    cov (fun x : Bool × Bool => bit x.1) (fun x => bit x.2) (List.zip p q)
      = Partition.between t (fun x : Bool × Bool => bit x.1) (fun x => bit x.2) (List.zip p q) :=
  fun t p q hp hq =>
    Partition.cov_eq_between _ _ t _ (by rw [List.length_zip, hp, hq, min_self])

/-- (U5) DOWN TO A BUDGET OF ONE. For one pair of records on a window of `2^t` cells:
`2^t × coin p q = numOnes p × numOnes q + between`, the between terms one per join. -/
theorem down_to_one (t : ℕ) (p q : List Bool) (hp : p.length = 2 ^ t) (hq : q.length = 2 ^ t) :
    (2 : ℤ) ^ t * coin p q
      = (numOnes p : ℤ) * numOnes q
        + Partition.between t (fun x : Bool × Bool => bit x.1) (fun x => bit x.2) (List.zip p q) := by
  have o := one_arrangement p q (hp.trans hq.symm)
  rw [cov_eq_between t p q hp hq, hp, Nat.cast_pow, Nat.cast_ofNat] at o
  exact o

/-- (U5) when `p` has equal mass in the two halves at every join (`Partition.halfGaps` of the
first occupancy all zero), the between total is zero -/
theorem between_even_left (t : ℕ) (p q : List Bool)
    (even : ∀ d ∈ Partition.halfGaps t (fun x : Bool × Bool => bit x.1) (List.zip p q), d = 0) :
    Partition.between t (fun x : Bool × Bool => bit x.1) (fun x => bit x.2) (List.zip p q) = 0 :=
  Partition.between_even_left _ _ t _ even

/-- (U5) the same, when `q` has equal mass in the two halves at every join -/
theorem between_even_right (t : ℕ) (p q : List Bool)
    (even : ∀ d ∈ Partition.halfGaps t (fun x : Bool × Bool => bit x.2) (List.zip p q), d = 0) :
    Partition.between t (fun x : Bool × Bool => bit x.1) (fun x => bit x.2) (List.zip p q) = 0 :=
  Partition.between_even_right _ _ t _ even

/-- (U5) THE CARRY ZERO FOR ONE ARRANGEMENT. If `p` has equal mass in the two halves at every
join, `2^t × coin p q = numOnes p × numOnes q`, for that one pair, whatever `q` is. -/
theorem down_to_one_even_left (t : ℕ) (p q : List Bool) (hp : p.length = 2 ^ t)
    (hq : q.length = 2 ^ t)
    (even : ∀ d ∈ Partition.halfGaps t (fun x : Bool × Bool => bit x.1) (List.zip p q), d = 0) :
    (2 : ℤ) ^ t * coin p q = (numOnes p : ℤ) * numOnes q := by
  rw [down_to_one t p q hp hq, between_even_left t p q even, add_zero]

/-- (U5) the same, when `q` has equal mass in the two halves at every join -/
theorem down_to_one_even_right (t : ℕ) (p q : List Bool) (hp : p.length = 2 ^ t)
    (hq : q.length = 2 ^ t)
    (even : ∀ d ∈ Partition.halfGaps t (fun x : Bool × Bool => bit x.2) (List.zip p q), d = 0) :
    (2 : ℤ) ^ t * coin p q = (numOnes p : ℤ) * numOnes q := by
  rw [down_to_one t p q hp hq, between_even_right t p q even, add_zero]

end OneArrangement
end Physics
end InformationTheory
