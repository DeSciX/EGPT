-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.ThermalTick
public import LongWay.Common.TwoReadings
public import Mathlib.Data.PNat.Basic

/-!
# The inverse-square form as a count over the whole state space

The state space is a grid of `A` cells. An arrangement of a swarm is a RECORD of `A` flips
(`List Bool`): a cell is occupied (`true`) or not. Single occupancy is what a record is. The
swarm's mass `m` is the number of occupied cells (`numOnes`). The arrangements of mass `m` are
the records of `TwoStages.allAddr A` with `m` trues (`Records.swarm`); there are `C(A, m)` of them
(`Records.swarm_count`).

A COINCIDENCE of two arrangements is a cell occupied in both (`coin`). The population is every
pair of arrangements of two swarms of masses `m₁`, `m₂`, taken whole: `C(A, m₁) × C(A, m₂)` pairs
(`population_count`). `total A m₁ m₂` adds the coincidences over the population, by
`TwoReadings.sum`. Nothing is divided, nothing is sampled and no probability appears.

* (G1) `one_arrangement`: on one pair of records, `A × coin = m₁ × m₂ + cov`, the covariance of
  the two occupancies over the cells (`TwoReadings.cov` on the zipped cells), carried exactly.
* (G2) `occ_count`: among the records of `n + 1` cells with `f + 1` trues, those with any given
  cell occupied number `C(n, f)`, for every cell, by recursion on `allAddr` and Pascal's rule;
  `share`: `(n + 1) × C(n, f) = (f + 1) × C(n + 1, f + 1)`, one unit's share.
* (G3) `law`: `A × total = m₁ × m₂ × C(A, m₁) × C(A, m₂)` at every `A`, `m₁`, `m₂`; with
  `A = (2r) × (2r)`, `inverse_square`: `4 × r × r × total = m₁ × m₂ × W₁ × W₂`. The coincidences
  per pair of arrangements stand to the product of the masses as one stands to the area: the
  form of the inverse-square law, exact, at every size.
* (G4) `law_in_information`: for any cost that adds on products,
  `c(2r) + c(2r) + c(T) = c(m₁) + c(m₂) + c(W₁) + c(W₂)`.
* (G5) `shiftEquiv`, `shifted_total`: the rotation of a ring of cells is an `Equiv` of records
  keeping the length and the mass; the coincidences of records rotated by any two amounts (the
  same-target events of two hop classes) total `total` again over the population.

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace InverseSquare

open Records ThermalTick TwoReadings
open TwoStages (allAddr)

/-! ## Readings of a cell -/

/-- a cell read as a whole number: occupied 1, empty 0 -/
def bit (b : Bool) : ℤ := cond b 1 0

theorem bit_sq (b : Bool) : bit b * bit b = bit b := by cases b <;> rfl

theorem numOnes_cons (b : Bool) (p : RandomWalkPath) :
    (numOnes (b :: p) : ℤ) = bit b + numOnes p := by
  cases b
  · rw [numOnes_false]; show (numOnes p : ℤ) = 0 + numOnes p; ring
  · rw [numOnes_true]; show ((numOnes p + 1 : ℕ) : ℤ) = 1 + numOnes p; push_cast; ring

/-! ## (G1) One arrangement -/

/-- the coincidences of two records: the cells occupied in both -/
def coin : List Bool → List Bool → ℕ
  | [], _ => 0
  | _ :: _, [] => 0
  | a :: p, b :: q => cond (a && b) 1 0 + coin p q

theorem coin_cons (a b : Bool) (p q : List Bool) :
    (coin (a :: p) (b :: q) : ℤ) = bit a * bit b + coin p q := by
  show ((cond (a && b) 1 0 + coin p q : ℕ) : ℤ) = _
  rw [Nat.cast_add]
  cases a <;> cases b <;> rfl

theorem sum_fst_zip : ∀ p q : List Bool, p.length = q.length →
    sum (fun x : Bool × Bool => bit x.1) (List.zip p q) = numOnes p
  | [], [], _ => rfl
  | [], _ :: _, h => absurd h (Nat.succ_ne_zero _).symm
  | _ :: _, [], h => absurd h (Nat.succ_ne_zero _)
  | a :: p, _ :: q, h => by
      show bit a + sum (fun x : Bool × Bool => bit x.1) (List.zip p q) = _
      rw [sum_fst_zip p q (Nat.succ.inj h), numOnes_cons]

theorem sum_snd_zip : ∀ p q : List Bool, p.length = q.length →
    sum (fun x : Bool × Bool => bit x.2) (List.zip p q) = numOnes q
  | [], [], _ => rfl
  | [], _ :: _, h => absurd h (Nat.succ_ne_zero _).symm
  | _ :: _, [], h => absurd h (Nat.succ_ne_zero _)
  | _ :: p, b :: q, h => by
      show bit b + sum (fun x : Bool × Bool => bit x.2) (List.zip p q) = _
      rw [sum_snd_zip p q (Nat.succ.inj h), numOnes_cons]

theorem sum_prod_zip : ∀ p q : List Bool,
    sum (fun x : Bool × Bool => bit x.1 * bit x.2) (List.zip p q) = coin p q
  | [], _ => rfl
  | _ :: _, [] => rfl
  | a :: p, b :: q => by
      show bit a * bit b + sum (fun x : Bool × Bool => bit x.1 * bit x.2) (List.zip p q) = _
      rw [sum_prod_zip p q, coin_cons]

/-- (G1) ONE ARRANGEMENT. For two records of one length `A`, read cell by cell:
`A × coin p q = numOnes p × numOnes q + cov`, the covariance (times `A²`) of the two occupancies
over the cells. On one arrangement the inverse-square count holds up to that covariance,
carried exactly. -/
theorem one_arrangement (p q : List Bool) (h : p.length = q.length) :
    (p.length : ℤ) * coin p q
      = (numOnes p : ℤ) * numOnes q
        + cov (fun x : Bool × Bool => bit x.1) (fun x => bit x.2) (List.zip p q) := by
  simp only [cov]
  rw [cnt_zip p q h, sum_prod_zip, sum_fst_zip p q h, sum_snd_zip p q h]; ring

/-! ## (G2) One cell -/

/-- the reading of cell `i` of a record (`false` past its end) -/
def occ : List Bool → ℕ → Bool
  | [], _ => false
  | b :: _, 0 => b
  | _ :: p, i + 1 => occ p i

/-- the records of `L` with `m` trues that occupy cell `i`, counted -/
def occCount (i m : ℕ) (L : List RandomWalkPath) : ℤ := sum (fun p => bit (occ p i)) (keep m L)

theorem occ_of_empty : ∀ (p : RandomWalkPath) (i : ℕ), numOnes p = 0 → occ p i = false
  | [], _, _ => rfl
  | true :: p, _, h => by rw [numOnes_true] at h; exact absurd h (Nat.succ_ne_zero _)
  | false :: _, 0, _ => rfl
  | false :: p, i + 1, h => by rw [numOnes_false] at h; exact occ_of_empty p i h

/-- a swarm of mass zero occupies no cell -/
theorem occCount_zero (i : ℕ) : ∀ L : List RandomWalkPath, occCount i 0 L = 0
  | [] => rfl
  | p :: L => by
      have ih := occCount_zero i L
      unfold occCount at ih ⊢
      cases h : Nat.beq (numOnes p) 0
      · simp only [keep, h, Bool.cond_false]; exact ih
      · simp only [keep, h, Bool.cond_true]
        show bit (occ p i) + sum (fun p => bit (occ p i)) (keep 0 L) = 0
        rw [ih, occ_of_empty p i (Nat.eq_of_beq_eq_true h)]; rfl

theorem occCount_succ_records (i f n : ℕ) :
    occCount i (f + 1) (allAddr (n + 1))
      = sum (fun p => bit (occ (true :: p) i)) (keep f (allAddr n))
        + sum (fun p => bit (occ (false :: p) i)) (keep (f + 1) (allAddr n)) := by
  unfold occCount; rw [keep_records_succ, sum_append, sum_map, sum_map]

/-- (G2) ONE CELL. Among the records of `n + 1` cells with `f + 1` trues, those with cell `i`
occupied number `C(n, f)`, for every cell `i ≤ n`: by recursion on `allAddr`, Pascal's rule. -/
theorem occ_count : ∀ n f i : ℕ, i ≤ n → occCount i (f + 1) (allAddr (n + 1)) = (n.choose f : ℤ)
  | n, f, 0, _ => by
      rw [occCount_succ_records]
      show sum (fun _ => (1 : ℤ)) (keep f (allAddr n))
          + sum (fun _ => (0 : ℤ)) (keep (f + 1) (allAddr n)) = _
      rw [sum_const, sum_const, cnt_keep, records_choose]; ring
  | 0, _, j + 1, h => absurd h (Nat.not_succ_le_zero j)
  | n + 1, 0, j + 1, h => by
      rw [occCount_succ_records]
      show occCount j 0 (allAddr (n + 1)) + occCount j (0 + 1) (allAddr (n + 1)) = _
      rw [occCount_zero, occ_count n 0 j (Nat.le_of_succ_le_succ h), Nat.choose_zero_right,
        Nat.choose_zero_right]; ring
  | n + 1, f + 1, j + 1, h => by
      rw [occCount_succ_records]
      show occCount j (f + 1) (allAddr (n + 1)) + occCount j (f + 1 + 1) (allAddr (n + 1)) = _
      rw [occ_count n f j (Nat.le_of_succ_le_succ h), occ_count n (f + 1) j (Nat.le_of_succ_le_succ h),
        Nat.choose_succ_succ]; push_cast; ring

/-- (G2) ONE UNIT'S SHARE. `(n + 1) × C(n, f) = (f + 1) × C(n + 1, f + 1)`, by recursion and
Pascal's rule; nothing subtracted. -/
theorem share : ∀ n f : ℕ, (n + 1) * n.choose f = (f + 1) * (n + 1).choose (f + 1)
  | 0, 0 => rfl
  | 0, _ + 1 => rfl
  | n + 1, 0 => by
      have ih : (n + 1) * n.choose 0 = (0 + 1) * (n + 1).choose (0 + 1) := share n 0
      rw [Nat.choose_zero_right] at ih
      calc (n + 1 + 1) * (n + 1).choose 0 = 1 + (n + 1) * 1 := by rw [Nat.choose_zero_right]; ring
        _ = 1 + (0 + 1) * (n + 1).choose (0 + 1) := by rw [ih]
        _ = (0 + 1) * (n + 1 + 1).choose (0 + 1) := by
          rw [Nat.choose_succ_succ (n + 1) 0, Nat.choose_zero_right]; ring
  | n + 1, f + 1 => by
      have h1 := share n f
      have h2 := share n (f + 1)
      have hc : (n + 1).choose (f + 1) = n.choose f + n.choose (f + 1) := Nat.choose_succ_succ n f
      rw [Nat.choose_succ_succ (n + 1) (f + 1)]
      calc (n + 1 + 1) * (n + 1).choose (f + 1)
          = (n + 1) * n.choose f + (n + 1) * n.choose (f + 1) + (n + 1).choose (f + 1) := by
            rw [hc]; ring
        _ = (f + 1) * (n + 1).choose (f + 1) + (f + 1 + 1) * (n + 1).choose (f + 1 + 1)
              + (n + 1).choose (f + 1) := by rw [h1, h2]
        _ = (f + 1 + 1) * ((n + 1).choose (f + 1) + (n + 1).choose (f + 1 + 1)) := by ring

/-- every cell carries the same count -/
theorem occCount_uniform (n m i : ℕ) (hi : i ≤ n) :
    occCount i m (allAddr (n + 1)) = occCount 0 m (allAddr (n + 1)) := by
  cases m with
  | zero => rw [occCount_zero, occCount_zero]
  | succ f => rw [occ_count n f i hi, occ_count n f 0 (Nat.zero_le n)]

/-- (G2) the cell count times the area is the mass times the arrangements -/
theorem per_cell (n m i : ℕ) (hi : i ≤ n) :
    ((n + 1 : ℕ) : ℤ) * occCount i m (allAddr (n + 1)) = (m : ℤ) * ((n + 1).choose m : ℤ) := by
  cases m with
  | zero => rw [occCount_zero, mul_zero, Nat.cast_zero, zero_mul]
  | succ f => rw [occ_count n f i hi, ← Nat.cast_mul, ← Nat.cast_mul, share]

/-! ## (G3) The law -/

/-- the cells `0, …, A − 1` of the grid, listed by recursion -/
def cells : ℕ → List ℕ
  | 0 => []
  | n + 1 => 0 :: (cells n).map Nat.succ

theorem sum_cells_const : ∀ (n : ℕ) (F : ℕ → ℤ) (c : ℤ), (∀ i, i < n → F i = c) →
    sum F (cells n) = (n : ℤ) * c
  | 0, _, c, _ => by show (0 : ℤ) = ((0 : ℕ) : ℤ) * c; push_cast; ring
  | n + 1, F, c, h => by
      show F 0 + sum F ((cells n).map Nat.succ) = ((n + 1 : ℕ) : ℤ) * c
      rw [sum_map, h 0 (Nat.succ_pos n),
        sum_cells_const n (fun i => F (Nat.succ i)) c (fun i hi => h (i + 1) (Nat.succ_lt_succ hi))]
      push_cast; ring

/-- the coincidences of two records of length `A`, cell by cell -/
theorem coin_cells : ∀ (A : ℕ) (p q : List Bool), p.length = A → q.length = A →
    (coin p q : ℤ) = sum (fun i => bit (occ p i) * bit (occ q i)) (cells A)
  | 0, [], [], _, _ => rfl
  | 0, _ :: _, _, hp, _ => absurd hp (Nat.succ_ne_zero _)
  | 0, [], _ :: _, _, hq => absurd hq (Nat.succ_ne_zero _)
  | _ + 1, [], _, hp, _ => absurd hp (Nat.succ_ne_zero _).symm
  | _ + 1, _ :: _, [], _, hq => absurd hq (Nat.succ_ne_zero _).symm
  | A + 1, a :: p, b :: q, hp, hq => by
      rw [coin_cons, coin_cells A p q (Nat.succ.inj hp) (Nat.succ.inj hq)]
      show _ = bit a * bit b
        + sum (fun i => bit (occ (a :: p) i) * bit (occ (b :: q) i)) ((cells A).map Nat.succ)
      have e : (fun y => bit (occ (a :: p) (Nat.succ y)) * bit (occ (b :: q) (Nat.succ y)))
          = (fun i => bit (occ p i) * bit (occ q i)) := rfl
      rw [sum_map, e]

/-- the coincidences of the records of two swarms read through two relabellings `σ`, `τ` of
their cells, added over the whole population of pairs -/
def totalBy (σ τ : List Bool → List Bool) (A m₁ m₂ : ℕ) : ℤ :=
  sum (fun p => sum (fun q => (coin (σ p) (τ q) : ℤ)) (swarm A m₂)) (swarm A m₁)

/-- THE POPULATION'S TOTAL. The coincidences of every pair of arrangements of two swarms of
masses `m₁`, `m₂` on `A` cells, added. -/
def total (A m₁ m₂ : ℕ) : ℤ :=
  sum (fun p => sum (fun q => (coin p q : ℤ)) (swarm A m₂)) (swarm A m₁)

/-- the population is `C(A, m₁) × C(A, m₂)` pairs -/
theorem population_count (A m₁ m₂ : ℕ) :
    sum (fun _ => sum (fun _ => (1 : ℤ)) (swarm A m₂)) (swarm A m₁)
      = (A.choose m₁ : ℤ) * (A.choose m₂ : ℤ) := by
  rw [sum_const, sum_const, swarm_count, swarm_count]; ring

theorem total_eq (A m₁ m₂ : ℕ) : total A m₁ m₂ = totalBy id id A m₁ m₂ := rfl

/-- the population's total, cell by cell: the sum over cells of the product of the two swarms'
counts at the cell -/
theorem totalBy_cells (σ τ : List Bool → List Bool) (hσ : ∀ p, (σ p).length = p.length)
    (hτ : ∀ p, (τ p).length = p.length) (A m₁ m₂ : ℕ) :
    totalBy σ τ A m₁ m₂
      = sum (fun i => sum (fun p => bit (occ (σ p) i)) (swarm A m₁)
          * sum (fun q => bit (occ (τ q) i)) (swarm A m₂)) (cells A) := by
  unfold totalBy
  have step : sum (fun p => sum (fun q => (coin (σ p) (τ q) : ℤ)) (swarm A m₂)) (swarm A m₁)
      = sum (fun p => sum (fun i => bit (occ (σ p) i)
          * sum (fun q => bit (occ (τ q) i)) (swarm A m₂)) (cells A)) (swarm A m₁) := by
    apply sum_congr_mem
    intro p hp
    have e : sum (fun q => (coin (σ p) (τ q) : ℤ)) (swarm A m₂)
        = sum (fun q => sum (fun i => bit (occ (σ p) i) * bit (occ (τ q) i)) (cells A))
            (swarm A m₂) := by
      apply sum_congr_mem
      intro q hq
      exact coin_cells A (σ p) (τ q) (by rw [hσ, len_swarm hp]) (by rw [hτ, len_swarm hq])
    rw [e, sum_comm]
    exact congrArg (fun F => sum F (cells A)) (funext fun i => sum_mul_left _ _ _)
  rw [step, sum_comm]
  exact congrArg (fun F => sum F (cells A)) (funext fun i => sum_mul_right _ _ _)

theorem total_succ (n m₁ m₂ : ℕ) :
    total (n + 1) m₁ m₂
      = ((n + 1 : ℕ) : ℤ) * (occCount 0 m₁ (allAddr (n + 1)) * occCount 0 m₂ (allAddr (n + 1))) := by
  rw [total_eq, totalBy_cells id id (fun _ => rfl) (fun _ => rfl)]
  exact sum_cells_const (n + 1) _ _ (fun i hi => by
    show occCount i m₁ (allAddr (n + 1)) * occCount i m₂ (allAddr (n + 1)) = _
    rw [occCount_uniform n m₁ i (Nat.le_of_lt_succ hi), occCount_uniform n m₂ i (Nat.le_of_lt_succ hi)])

theorem zero_share : ∀ m : ℕ, (m : ℤ) * ((Nat.choose 0 m : ℕ) : ℤ) = 0
  | 0 => by rw [Nat.cast_zero, zero_mul]
  | f + 1 => by rw [Nat.choose_zero_succ, Nat.cast_zero, mul_zero]

/-- (G3) THE LAW. Over the whole population of pairs of arrangements, the area times the total
coincidences is the product of the masses times the product of the arrangement counts:
`A × T = m₁ × m₂ × W₁ × W₂`, `W = C(A, m)`, at every `A`, `m₁`, `m₂`. -/
theorem law (A m₁ m₂ : ℕ) :
    (A : ℤ) * total A m₁ m₂ = (m₁ : ℤ) * m₂ * (A.choose m₁ : ℤ) * (A.choose m₂ : ℤ) := by
  cases A with
  | zero =>
      calc ((0 : ℕ) : ℤ) * total 0 m₁ m₂ = 0 := by rw [Nat.cast_zero, zero_mul]
        _ = ((m₁ : ℤ) * ((Nat.choose 0 m₁ : ℕ) : ℤ)) * ((m₂ : ℤ) * ((Nat.choose 0 m₂ : ℕ) : ℤ)) := by
          rw [zero_share m₁, zero_mul]
        _ = _ := by ring
  | succ n =>
      rw [total_succ]
      calc ((n + 1 : ℕ) : ℤ) * (((n + 1 : ℕ) : ℤ)
              * (occCount 0 m₁ (allAddr (n + 1)) * occCount 0 m₂ (allAddr (n + 1))))
          = (((n + 1 : ℕ) : ℤ) * occCount 0 m₁ (allAddr (n + 1)))
              * (((n + 1 : ℕ) : ℤ) * occCount 0 m₂ (allAddr (n + 1))) := by ring
        _ = ((m₁ : ℤ) * ((n + 1).choose m₁ : ℤ)) * ((m₂ : ℤ) * ((n + 1).choose m₂ : ℤ)) := by
          rw [per_cell n m₁ 0 (Nat.zero_le n), per_cell n m₂ 0 (Nat.zero_le n)]
        _ = _ := by ring

/-- (G3) THE INVERSE-SQUARE FORM. On a grid of `(2r) × (2r)` cells:
`4 × r × r × T = m₁ × m₂ × W₁ × W₂`. -/
theorem inverse_square (r m₁ m₂ : ℕ) :
    4 * (r : ℤ) * r * total (2 * r * (2 * r)) m₁ m₂
      = (m₁ : ℤ) * m₂ * ((2 * r * (2 * r)).choose m₁ : ℤ) * ((2 * r * (2 * r)).choose m₂ : ℤ) := by
  calc 4 * (r : ℤ) * r * total (2 * r * (2 * r)) m₁ m₂
      = ((2 * r * (2 * r) : ℕ) : ℤ) * total (2 * r * (2 * r)) m₁ m₂ := by push_cast; ring
    _ = _ := law _ m₁ m₂

/-! ## (G4) In information -/

/-- (G4) THE LAW IN INFORMATION. For every cost `c` that adds on products, with values in any
additive commutative monoid: the information of the total plus twice the information of the
side `2r` is the information of the two masses and the two arrangement counts. The distance
enters as minus twice its information. -/
theorem law_in_information {M : Type} [AddCommMonoid M] (c : ℕ+ → M)
    (add : ∀ a b, c (a * b) = c a + c b) (r m₁ m₂ W₁ W₂ T : ℕ+)
    (hW₁ : (W₁ : ℕ) = (((2 * r : ℕ+) : ℕ) * ((2 * r : ℕ+) : ℕ)).choose m₁)
    (hW₂ : (W₂ : ℕ) = (((2 * r : ℕ+) : ℕ) * ((2 * r : ℕ+) : ℕ)).choose m₂)
    (hT : ((T : ℕ) : ℤ) = total (((2 * r : ℕ+) : ℕ) * ((2 * r : ℕ+) : ℕ)) m₁ m₂) :
    c (2 * r) + c (2 * r) + c T = c m₁ + c m₂ + c W₁ + c W₂ := by
  have hZ := law (((2 * r : ℕ+) : ℕ) * ((2 * r : ℕ+) : ℕ)) m₁ m₂
  rw [← hT, ← hW₁, ← hW₂] at hZ
  have hn : ((2 * r : ℕ+) : ℕ) * ((2 * r : ℕ+) : ℕ) * (T : ℕ)
      = (m₁ : ℕ) * (m₂ : ℕ) * (W₁ : ℕ) * (W₂ : ℕ) := by
    apply Int.ofNat.inj
    show (((((2 * r : ℕ+) : ℕ) * ((2 * r : ℕ+) : ℕ) * (T : ℕ) : ℕ)) : ℤ)
      = ((((m₁ : ℕ) * (m₂ : ℕ) * (W₁ : ℕ) * (W₂ : ℕ) : ℕ)) : ℤ)
    rw [Nat.cast_mul] at hZ
    simp only [Nat.cast_mul]
    exact hZ
  have hP : (2 * r) * (2 * r) * T = m₁ * m₂ * W₁ * W₂ := PNat.eq hn
  have h := congrArg c hP
  rw [add ((2 * r) * (2 * r)) T, add (2 * r) (2 * r), add (m₁ * m₂ * W₁) W₂, add (m₁ * m₂) W₁,
    add m₁ m₂] at h
  exact h

/-- (G4) for a cost with values in a commutative ring: `c(T) + 2 × c(2r) = c(m₁) + c(m₂) + c(W₁) + c(W₂)` -/
theorem law_in_information_ring {R : Type} [CommRing R] (c : ℕ+ → R)
    (add : ∀ a b, c (a * b) = c a + c b) (r m₁ m₂ W₁ W₂ T : ℕ+)
    (hW₁ : (W₁ : ℕ) = (((2 * r : ℕ+) : ℕ) * ((2 * r : ℕ+) : ℕ)).choose m₁)
    (hW₂ : (W₂ : ℕ) = (((2 * r : ℕ+) : ℕ) * ((2 * r : ℕ+) : ℕ)).choose m₂)
    (hT : ((T : ℕ) : ℤ) = total (((2 * r : ℕ+) : ℕ) * ((2 * r : ℕ+) : ℕ)) m₁ m₂) :
    c T + 2 * c (2 * r) = c m₁ + c m₂ + c W₁ + c W₂ := by
  rw [← law_in_information c add r m₁ m₂ W₁ W₂ T hW₁ hW₂ hT]; ring

/-! ## (G5) The two kinds of event: the ring shift -/

/-- one step of the ring of cells: the content of cell `i + 1` comes to cell `i`, and that of
cell `0` to the last cell -/
def shift : List Bool → List Bool
  | [] => []
  | a :: p => p ++ [a]

/-- `k` steps of the ring -/
def shiftN : ℕ → List Bool → List Bool
  | 0, p => p
  | k + 1, p => shift (shiftN k p)

/-- the last entry and the rest of a record that opens with `a` -/
def lastInit : Bool → List Bool → Bool × List Bool
  | a, [] => (a, [])
  | a, b :: p => ((lastInit b p).1, a :: (lastInit b p).2)

/-- one step of the ring the other way -/
def unshift : List Bool → List Bool
  | [] => []
  | a :: p => (lastInit a p).1 :: (lastInit a p).2

theorem lastInit_append : ∀ (a : Bool) (p : List Bool), (lastInit a p).2 ++ [(lastInit a p).1] = a :: p
  | _, [] => rfl
  | a, b :: p => by
      show a :: ((lastInit b p).2 ++ [(lastInit b p).1]) = a :: b :: p
      rw [lastInit_append b p]

theorem lastInit_snoc : ∀ (x : Bool) (p : List Bool) (a : Bool), lastInit x (p ++ [a]) = (a, x :: p)
  | _, [], _ => rfl
  | x, b :: p, a => by
      show ((lastInit b (p ++ [a])).1, x :: (lastInit b (p ++ [a])).2) = (a, x :: b :: p)
      rw [lastInit_snoc b p a]

theorem shift_unshift : ∀ p : List Bool, shift (unshift p) = p
  | [] => rfl
  | a :: p => lastInit_append a p

theorem unshift_shift : ∀ p : List Bool, unshift (shift p) = p
  | [] => rfl
  | [_] => rfl
  | a :: b :: p => by
      show (lastInit b (p ++ [a])).1 :: (lastInit b (p ++ [a])).2 = a :: b :: p
      rw [lastInit_snoc]

/-- (G5) the ring shift is a bijection of the records -/
def shiftEquiv : List Bool ≃ List Bool := ⟨shift, unshift, unshift_shift, shift_unshift⟩

theorem length_shift : ∀ p : List Bool, (shift p).length = p.length
  | [] => rfl
  | a :: p => by show (p ++ [a]).length = p.length + 1; rw [List.length_append]; rfl

theorem length_shiftN : ∀ (k : ℕ) (p : List Bool), (shiftN k p).length = p.length
  | 0, _ => rfl
  | k + 1, p => by show (shift (shiftN k p)).length = _; rw [length_shift, length_shiftN k p]

theorem length_unshift (p : List Bool) : (unshift p).length = p.length := by
  rw [← length_shift (unshift p), shift_unshift]

theorem numOnes_snoc : ∀ (p : List Bool) (a : Bool), (numOnes (p ++ [a]) : ℤ) = numOnes p + bit a
  | [], a => by
      rw [List.nil_append, numOnes_cons]
      show bit a + ((numOnes ([] : List Bool) : ℕ) : ℤ) = ((numOnes ([] : List Bool) : ℕ) : ℤ) + bit a
      ring
  | b :: p, a => by rw [List.cons_append, numOnes_cons, numOnes_cons, numOnes_snoc p a]; ring

/-- (G5) the ring shift keeps the mass -/
theorem numOnes_shift : ∀ p : List Bool, numOnes (shift p) = numOnes p
  | [] => rfl
  | a :: p => by
      apply Int.ofNat.inj
      show ((numOnes (p ++ [a]) : ℕ) : ℤ) = ((numOnes (a :: p) : ℕ) : ℤ)
      rw [numOnes_snoc, numOnes_cons]; ring

theorem occ_append_lt : ∀ (p : List Bool) (a : Bool) (i : ℕ), i < p.length → occ (p ++ [a]) i = occ p i
  | [], _, i, h => absurd h (Nat.not_lt_zero i)
  | _ :: _, _, 0, _ => rfl
  | _ :: p, a, i + 1, h => occ_append_lt p a i (Nat.lt_of_succ_lt_succ h)

theorem occ_append_len : ∀ (p : List Bool) (a : Bool), occ (p ++ [a]) p.length = a
  | [], _ => rfl
  | _ :: p, a => occ_append_len p a

theorem occ_shift_lt {n i : ℕ} : ∀ {p : List Bool}, p.length = n + 1 → i < n →
    occ (shift p) i = occ p (i + 1)
  | [], h, _ => absurd h (Nat.succ_ne_zero _).symm
  | a :: p, h, hi => by
      show occ (p ++ [a]) i = occ p i
      exact occ_append_lt p a i (by rw [Nat.succ.inj h]; exact hi)

theorem occ_shift_last {n : ℕ} : ∀ {p : List Bool}, p.length = n + 1 → occ (shift p) n = occ p 0
  | [], h => absurd h (Nat.succ_ne_zero _).symm
  | a :: p, h => by
      show occ (p ++ [a]) n = a
      rw [← Nat.succ.inj h]; exact occ_append_len p a

/-- every cell of the shifted records carries the same count as the cells of the records -/
theorem occCount_shiftN (n m : ℕ) : ∀ (k i : ℕ), i ≤ n →
    sum (fun p => bit (occ (shiftN k p) i)) (swarm (n + 1) m) = occCount 0 m (allAddr (n + 1))
  | 0, i, hi => occCount_uniform n m i hi
  | k + 1, i, hi => by
      rcases Nat.lt_or_eq_of_le hi with hlt | heq
      · rw [sum_congr_mem _ (fun p => bit (occ (shiftN k p) (i + 1))) _ (fun p hp => by
            show bit (occ (shift (shiftN k p)) i) = _
            rw [occ_shift_lt (by rw [length_shiftN, len_swarm hp]) hlt])]
        exact occCount_shiftN n m k (i + 1) hlt
      · rw [heq, sum_congr_mem _ (fun p => bit (occ (shiftN k p) 0)) _ (fun p hp => by
            show bit (occ (shift (shiftN k p)) n) = _
            rw [occ_shift_last (by rw [length_shiftN, len_swarm hp])])]
        exact occCount_shiftN n m k 0 (Nat.zero_le n)

/-- (G5) THE SAME-TARGET EVENTS. On a ring of `A` cells, a hop class whose units all hop the same
way has its targets at its record shifted. The coincidences of the two swarms' records shifted by
any two amounts `a` and `b` (the events of two units moving to one cell), added over the whole
population, are the population's total coincidences again. -/
theorem shifted_total (A m₁ m₂ a b : ℕ) :
    totalBy (shiftN a) (shiftN b) A m₁ m₂ = total A m₁ m₂ := by
  rw [totalBy_cells (shiftN a) (shiftN b) (length_shiftN a) (length_shiftN b)]
  cases A with
  | zero => rw [total_eq, totalBy_cells id id (fun _ => rfl) (fun _ => rfl)]; rfl
  | succ n =>
      rw [total_succ]
      exact sum_cells_const (n + 1) _ _ (fun i hi => by
        rw [occCount_shiftN n m₁ a i (Nat.le_of_lt_succ hi), occCount_shiftN n m₂ b i (Nat.le_of_lt_succ hi)])

end InverseSquare
end Physics
end InformationTheory
