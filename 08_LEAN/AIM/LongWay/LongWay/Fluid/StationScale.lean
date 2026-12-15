-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Fluid.CubicSample

/-!
# The station's rescaling: the level law on a row, and the tick from the cubic sample

A uniform row of `n` cells is the list of positions `0, 1, …, n − 1` (`row`). Its spread,
`N² ×` the variance (`TwoReadings.var`), is `n²(n² − 1)/12`, cleared: `12 × spread = n²(n² − 1)`.
The `n² − 1` is whole: it is the row's quantization, carried.

The level law (`TwoReadings.cov_flatten_equal`) on a row of `p·q` cells taken as `p` bodies of
`q`: the row's spread is `p²` times a body's spread plus `q⁴` times the spread of the `p`
centres. Cleared of `n²`, with `n = r·m` as `m` bodies of `r`:
`n² − 1 = r²(m² − 1) + (r² − 1)`: a level-free part and a carried part.

AN EXCHANGE OF UNITS. The constants `κ`, `L`, `β`, `a₀`, `τ₀` (and `V`, `ℓ`) are chosen units, not
readings of a budget: they are tied to the cell count `h` only by the exchange equations
`2h = κL`, `V = κL²` and `ℓ·L = 1` (so `ℓ` is `1/L`, given as data, and nothing is divided), with
cell size `a = a₀ℓ` and tick `τ = τ₀ℓ²`. The statements over them (`integrated_read`,
`spatial_read`, `temporal_read`, `length_exchange`, `tick_exchange`, `spatial_split`,
`temporal_split`, `volume_per_cell`) are exchanges of units, cross-multiplied, in any commutative
ring: length by `ℓ` and tick by `ℓ²` keep `2·h·a = κ·a₀` and `4·τ·h² = κ²·τ₀` fixed (the
level-free parts), and the row's quantization carries `−4a₀²ℓ²` (space) and `−4τ₀ℓ²` (time). What
is computed from the station is the row's spread (`spatial_row`, `temporal_row`, from `row` and
`spread`) and the tick count to cross `h` cells, `h²`, which is the cubic sample's `3·S2 = t·N` at
`t = h²` (`station_tick`).
No statement here uses `Classical.choice`.

## Main statements
* `StationScale.cnt_row`, `sum_row`, `sumSq_row`, `row_spread` — the row, cleared.
* `StationScale.flatten_blocks`, `level_row`, `level_split` — the level law on the row.
* `StationScale.integrated_read`, `spatial_read`, `temporal_read` — three exchanges of units.
* `StationScale.length_exchange`, `tick_exchange`, `spatial_split`, `temporal_split`,
  `volume_per_cell` — exchanges of units: the level-free and carried parts.
* `StationScale.spatial_row`, `temporal_row` — the row's spread, computed from `row`.
* `StationScale.station_tick` — the tick count `h²` and the cubic sample's `3·S2 = t·N`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace StationScale

open TwoReadings CubicSample

/-! ## Two cross-multiplied steps in any commutative ring -/

section Steps
variable {R : Type} [CommRing R]

theorem lc1 {a b c d : R} (h : c = d) (k : R) (e : a - b = k * (c - d)) : a = b := by
  rw [h, sub_self, mul_zero, sub_eq_zero] at e; exact e

theorem lc2 {a b c d c' d' : R} (h : c = d) (h' : c' = d') (k k' : R)
    (e : a - b = k * (c - d) + k' * (c' - d')) : a = b := by
  rw [h, h', sub_self, sub_self, mul_zero, mul_zero, add_zero, sub_eq_zero] at e; exact e

end Steps

/-! ## The row -/

/-- a uniform row of `n` cells, as the list of their positions -/
def row : ℕ → List ℤ
  | 0 => []
  | n + 1 => row n ++ [(n : ℤ)]

/-- `N² ×` the spread of a list of positions -/
def spread (L : List ℤ) : ℤ := var (fun x => x) L

theorem cnt_row : ∀ n : ℕ, (cnt (row n) : ℤ) = n
  | 0 => rfl
  | n + 1 => by
      rw [row, cnt_append, cnt_row n]
      simp only [cnt]; push_cast; ring

theorem sum_row : ∀ n : ℕ, 2 * TwoReadings.sum (fun x => x) (row n) = (n : ℤ) * ((n : ℤ) - 1)
  | 0 => rfl
  | n + 1 => by
      have ih := sum_row n
      rw [row, sum_append]
      simp only [TwoReadings.sum]
      push_cast
      exact lc1 ih 1 (by ring)

theorem sumSq_row : ∀ n : ℕ,
    6 * TwoReadings.sum (fun x => x * x) (row n) = (n : ℤ) * ((n : ℤ) - 1) * (2 * n - 1)
  | 0 => rfl
  | n + 1 => by
      have ih := sumSq_row n
      rw [row, sum_append]
      simp only [TwoReadings.sum]
      push_cast
      exact lc1 ih 1 (by ring)

/-- The row's spread: `12 × spread = n²(n² − 1)`. The `n² − 1` is the row's quantization. -/
theorem row_spread (n : ℕ) : 12 * spread (row n) = (n : ℤ) ^ 2 * ((n : ℤ) ^ 2 - 1) := by
  have h1 := sum_row n
  have h2 := sumSq_row n
  simp only [spread, var, cov, cnt_row]
  exact lc2 h2 h1 (2 * n)
    (-3 * (2 * TwoReadings.sum (fun x => x) (row n) + (n : ℤ) * ((n : ℤ) - 1))) (by ring)

/-! ## The level law on the row -/

theorem sum_affine (c k : ℤ) : ∀ L : List ℤ,
    TwoReadings.sum (fun x => c + k * x) L = c * cnt L + k * TwoReadings.sum (fun x => x) L
  | [] => by simp only [TwoReadings.sum, cnt]; ring
  | x :: L => by simp only [TwoReadings.sum, cnt, sum_affine c k L]; ring

theorem sumSq_affine (c k : ℤ) : ∀ L : List ℤ,
    TwoReadings.sum (fun x => (c + k * x) * (c + k * x)) L
      = c * c * cnt L + 2 * c * k * TwoReadings.sum (fun x => x) L
        + k * k * TwoReadings.sum (fun x => x * x) L
  | [] => by simp only [TwoReadings.sum, cnt]; ring
  | x :: L => by simp only [TwoReadings.sum, cnt, sumSq_affine c k L]; ring

/-- Moving and stretching the positions: the spread is multiplied by the stretch squared. -/
theorem cov_affine (c k : ℤ) (L : List ℤ) :
    cov (fun x => c + k * x) (fun x => c + k * x) L = k * k * spread L := by
  simp only [cov, spread, var, sum_affine, sumSq_affine]; ring

/-- A body moved along the row has the spread it had. -/
theorem spread_shift (c : ℤ) (L : List ℤ) : spread (L.map fun x => x + c) = spread L := by
  have e : (fun x : ℤ => x + c) = fun x => c + 1 * x := funext fun x => by ring
  simp only [spread, var]
  rw [cov_map, e, cov_affine]; simp only [spread, var]; ring

theorem row_add (k : ℕ) : ∀ m : ℕ, row (k + m) = row k ++ (row m).map (fun x => x + (k : ℤ))
  | 0 => by simp only [Nat.add_zero, row, List.map_nil, List.append_nil]
  | m + 1 => by
      have e : ((k + m : ℕ) : ℤ) = (m : ℤ) + k := by push_cast; ring
      rw [show k + (m + 1) = (k + m) + 1 from rfl, row, row_add k m, row, List.map_append,
        List.append_assoc, e]
      rfl

/-- `p` bodies of `q` cells each, the `j`-th moved by `j·q` -/
def blocks (p q : ℕ) : List (List ℤ) := (row p).map fun j => (row q).map fun x => x + j * q

theorem flatten_blocks (q : ℕ) : ∀ p : ℕ, (blocks p q).flatten = row (p * q)
  | 0 => by simp only [blocks, row, List.map_nil, List.flatten_nil, Nat.zero_mul]
  | p + 1 => by
      have e : ((p * q : ℕ) : ℤ) = (p : ℤ) * q := by push_cast; ring
      rw [blocks, row, List.map_append, List.flatten_append, ← blocks, flatten_blocks q p,
        Nat.succ_mul, row_add, e]
      simp only [List.map_cons, List.map_nil, List.flatten_cons, List.flatten_nil, List.append_nil]

theorem cnt_blocks (p q : ℕ) : (cnt (blocks p q) : ℤ) = p := by
  rw [blocks, cnt_map, cnt_row]

/-- THE LEVEL LAW ON THE ROW. A row of `p·q` cells, taken as `p` bodies of `q`: its spread is
`p²` times a body's spread plus `q⁴` times the spread of the `p` centres. -/
theorem level_row (p q : ℕ) :
    spread (row (p * q)) = (p : ℤ) * p * spread (row q) + (q : ℤ) ^ 4 * spread (row p) := by
  have law := cov_flatten_equal (fun x : ℤ => x) (fun x : ℤ => x) (q : ℤ) (blocks p q)
    (fun b hb => by
      simp only [blocks, List.mem_map] at hb
      obtain ⟨j, _, rfl⟩ := hb
      rw [cnt_map, cnt_row])
  rw [flatten_blocks] at law
  have within : TwoReadings.sum (fun b => cov (fun x : ℤ => x) (fun x => x) b) (blocks p q)
      = (p : ℤ) * spread (row q) := by
    rw [blocks, sum_map]
    have e : (fun j : ℤ => cov (fun x : ℤ => x) (fun x => x) ((row q).map fun x => x + j * q))
        = fun _ => spread (row q) := funext fun j => spread_shift (j * q) (row q)
    rw [e, sum_const, cnt_row]; ring
  have centres : cov (fun b => TwoReadings.sum (fun x : ℤ => x) b)
      (fun b => TwoReadings.sum (fun x : ℤ => x) b) (blocks p q)
        = (q : ℤ) ^ 4 * spread (row p) := by
    rw [blocks, cov_map]
    have e : (fun j : ℤ => TwoReadings.sum (fun x : ℤ => x) ((row q).map fun x => x + j * q))
        = fun j => TwoReadings.sum (fun x : ℤ => x) (row q) + ((q : ℤ) * q) * j := by
      funext j
      rw [sum_map, show (fun x : ℤ => x + j * q) = fun x => j * q + 1 * x from
        funext fun x => by ring, sum_affine, cnt_row]
      ring
    rw [e, cov_affine]; ring
  change cov (fun x : ℤ => x) (fun x => x) (row (p * q)) = _
  rw [law, cnt_blocks, within, centres]; ring

/-- The level law cleared of `n²`: with `n = r·m` as `m` bodies of `r`, the row's quantization
`n² − 1` is the centres' part `r²(m² − 1)` plus the part carried inside a body, `r² − 1`. -/
theorem level_split (r m : ℕ) :
    12 * spread (row (m * r)) = ((m : ℤ) * r) ^ 2 * ((r : ℤ) ^ 2 * ((m : ℤ) ^ 2 - 1) + ((r : ℤ) ^ 2 - 1))
      ∧ 12 * spread (row (m * r))
        = (m : ℤ) * m * (12 * spread (row r)) + (r : ℤ) ^ 4 * (12 * spread (row m)) := by
  have hl := level_row m r
  have hn := row_spread (m * r)
  push_cast at hn
  refine ⟨lc1 hn 1 (by ring), by rw [hl]; ring⟩

/-! ## Exchanges of units -/

section Station
variable {R : Type} [CommRing R]

/-- An exchange of units: in the chosen units `β`, `κ`, `L`, `V` tied by `2h = κL` and `V = κL²`,
`βh²/(2V) = βκ/8`, cross-multiplied: level-free. -/
theorem integrated_read (β κ L V : R) (h : ℕ) (hh : 2 * (h : R) = κ * L) (hV : V = κ * L ^ 2) :
    8 * (β * (h : R) ^ 2) = β * κ * (2 * V) := by
  rw [hV, show 8 * (β * (h : R) ^ 2) = 2 * β * (2 * (h : R)) ^ 2 by ring, hh]; ring

/-- An exchange of units: in the chosen units `κ`, `L`, `a₀`, `ℓ` tied by `2h = κL` and `ℓ·L = 1`,
`(a₀ℓ)²(h² − 1)/6 = a₀²(κ²L² − 4)/(24L²)`, cross-multiplied. -/
theorem spatial_read (κ L a₀ ℓ : R) (h : ℕ) (hh : 2 * (h : R) = κ * L) (hℓ : ℓ * L = 1) :
    24 * L ^ 2 * ((a₀ * ℓ) ^ 2 * ((h : R) ^ 2 - 1)) = 6 * a₀ ^ 2 * (κ ^ 2 * L ^ 2 - 4) := by
  rw [show 24 * L ^ 2 * ((a₀ * ℓ) ^ 2 * ((h : R) ^ 2 - 1))
      = 6 * a₀ ^ 2 * (ℓ * L) ^ 2 * ((2 * (h : R)) ^ 2 - 4) by ring, hℓ, hh]; ring

/-- An exchange of units: in the chosen units `β`, `κ`, `L`, `τ₀`, `ℓ`, `V` tied by `2h = κL`,
`ℓ·L = 1` and `V = κL²`, `β(τ₀ℓ²)h(h² − 1)/(6V) = βτ₀(κ²L² − 4)/(48L³)`, cross-multiplied. -/
theorem temporal_read (β κ L τ₀ ℓ V : R) (h : ℕ) (hh : 2 * (h : R) = κ * L) (hℓ : ℓ * L = 1)
    (hV : V = κ * L ^ 2) :
    48 * L ^ 3 * (β * (τ₀ * ℓ ^ 2) * h * ((h : R) ^ 2 - 1))
      = β * τ₀ * (κ ^ 2 * L ^ 2 - 4) * (6 * V) := by
  rw [hV, show 48 * L ^ 3 * (β * (τ₀ * ℓ ^ 2) * h * ((h : R) ^ 2 - 1))
      = 6 * β * τ₀ * (ℓ * L) ^ 2 * L * (2 * (h : R)) * ((2 * (h : R)) ^ 2 - 4) by ring, hℓ, hh]
  ring

/-- An exchange of units, length by `ℓ`: `2·h·(a₀ℓ) = κ·a₀`, level-free. -/
theorem length_exchange (κ L a₀ ℓ : R) (h : ℕ) (hh : 2 * (h : R) = κ * L) (hℓ : ℓ * L = 1) :
    2 * ((h : R) * (a₀ * ℓ)) = κ * a₀ := by
  rw [show 2 * ((h : R) * (a₀ * ℓ)) = (2 * (h : R)) * a₀ * ℓ by ring, hh,
    show κ * L * a₀ * ℓ = κ * a₀ * (ℓ * L) by ring, hℓ]; ring

/-- An exchange of units, tick by `ℓ²`: `4·(τ₀ℓ²)·h² = κ²·τ₀`, level-free. -/
theorem tick_exchange (κ L τ₀ ℓ : R) (h : ℕ) (hh : 2 * (h : R) = κ * L) (hℓ : ℓ * L = 1) :
    4 * ((τ₀ * ℓ ^ 2) * (h : R) ^ 2) = κ ^ 2 * τ₀ := by
  rw [show 4 * ((τ₀ * ℓ ^ 2) * (h : R) ^ 2) = τ₀ * ℓ ^ 2 * (2 * (h : R)) ^ 2 by ring, hh,
    show τ₀ * ℓ ^ 2 * (κ * L) ^ 2 = κ ^ 2 * τ₀ * (ℓ * L) ^ 2 by ring, hℓ]; ring

/-- An exchange of units in two parts: `4·(a₀ℓ)²(h² − 1)` is the level-free `(κa₀)²` and the
carried `−4a₀²ℓ²`, which is the row's quantization `−1` in the chosen unit of the cell. -/
theorem spatial_split (κ L a₀ ℓ : R) (h : ℕ) (hh : 2 * (h : R) = κ * L) (hℓ : ℓ * L = 1) :
    4 * ((a₀ * ℓ) ^ 2 * ((h : R) ^ 2 - 1)) = (κ * a₀) ^ 2 - 4 * a₀ ^ 2 * ℓ ^ 2 := by
  rw [← length_exchange κ L a₀ ℓ h hh hℓ]; ring

/-- An exchange of units in two parts: `4·(τ₀ℓ²)(h² − 1)` is the level-free `κ²τ₀` and the carried
`−4τ₀ℓ²`. -/
theorem temporal_split (κ L τ₀ ℓ : R) (h : ℕ) (hh : 2 * (h : R) = κ * L) (hℓ : ℓ * L = 1) :
    4 * ((τ₀ * ℓ ^ 2) * ((h : R) ^ 2 - 1)) = κ ^ 2 * τ₀ - 4 * τ₀ * ℓ ^ 2 := by
  rw [← tick_exchange κ L τ₀ ℓ h hh hℓ]; ring

/-- An exchange of units: in the chosen units `κ`, `L`, `ℓ`, `V` tied by `2h = κL`, `ℓ·L = 1` and
`V = κL²`, `V·ℓ = 2h`. -/
theorem volume_per_cell (κ L ℓ V : R) (h : ℕ) (hh : 2 * (h : R) = κ * L) (hℓ : ℓ * L = 1)
    (hV : V = κ * L ^ 2) : V * ℓ = 2 * h := by
  rw [hV, hh, show κ * L ^ 2 * ℓ = κ * L * (ℓ * L) by ring, hℓ]; ring

/-- The row's spread `W`, computed from `row h`, in any unit `a`: `a²(h² − 1)·h² = 12·a²·W`. -/
theorem spatial_row (a : R) (h : ℕ) :
    a ^ 2 * ((h : R) ^ 2 - 1) * (h : R) ^ 2 = 12 * a ^ 2 * ((spread (row h) : ℤ) : R) := by
  have e := congrArg (fun z : ℤ => (z : R)) (row_spread h)
  push_cast at e
  rw [show 12 * a ^ 2 * ((spread (row h) : ℤ) : R) = a ^ 2 * (12 * ((spread (row h) : ℤ) : R)) by
    ring, e]; ring

/-- The row's spread `W`, computed from `row h`, in any units `β`, `τ`: `βτh(h² − 1)·h = 12·β·τ·W`. -/
theorem temporal_row (β τ : R) (h : ℕ) :
    β * τ * h * ((h : R) ^ 2 - 1) * h = 12 * β * τ * ((spread (row h) : ℤ) : R) := by
  have e := congrArg (fun z : ℤ => (z : R)) (row_spread h)
  push_cast at e
  rw [show 12 * β * τ * ((spread (row h) : ℤ) : R) = β * τ * (12 * ((spread (row h) : ℤ) : R)) by
    ring, e]; ring

/-- The tick count, computed, and an exchange of units. The cubic sample's squared reach grows by
one hop's worth a tick (`3·S2 = t·N`, computed at `t = h²`); in the chosen units, with the tick
`τ₀ℓ²`, the time `τ·h²` is the level-free `κ²τ₀/4` (`tick_exchange`). -/
theorem station_tick (κ L τ₀ ℓ : R) (h : ℕ) (hh : 2 * (h : R) = κ * L) (hℓ : ℓ * L = 1)
    (a : Fin 3) :
    4 * ((τ₀ * ℓ ^ 2) * ((h ^ 2 : ℕ) : R)) = κ ^ 2 * τ₀
      ∧ 3 * m2 a a (h ^ 2) = ((h ^ 2 : ℕ) : ℤ) * count (h ^ 2) := by
  refine ⟨?_, three_S2 a (h ^ 2)⟩
  push_cast
  exact tick_exchange κ L τ₀ ℓ h hh hℓ

end Station

end StationScale
end Physics
end InformationTheory
