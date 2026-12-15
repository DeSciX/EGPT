-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Further.BoardUnits

/-!
# The board's own duality: the parity pairing of the addresses, applied twice, is the budget

The units of a budget of `2^t` flips are the addresses `TwoStages.allAddr t`. Two addresses are
paired by the parity of their common ones: `chi a b` is `+1` when `a` and `b` share an even number
of ones and `−1` when they share an odd number, built one flip at a time (`sgn`: `−1` exactly when
both flips are ones). The transform `T t f a = Σ_b chi a b · f b` reads a reading `f` of the units
against the pairing.

## Main statements
* (D1) ORTHOGONALITY. `orth_self`: `Σ_b chi a b · chi b a = 2^t`; `orth_ne`: for `a ≠ c`,
  `Σ_b chi a b · chi b c = 0`; `orth`: both in one line. The product of the one-flip case
  (`1·1 + 1·1 = 2`, `1·1 + 1·(−1) = 0`), by recursion on the depth over `allAddr`.
* (D2) THE BUDGET. `T_T`: `T t (T t f) a = 2^t · f a`. Applied twice, the pairing returns the
  budget times the reading.
* (D3) THE BOARD FORM. `T_wt`: the transform of the enumerator `wt x y b = x^(zeros b) · y^(ones b)`
  at an address `a` is `(x + y)^(zeros a) · (x − y)^(ones a)`: a function of `a` only through its
  box (`T_wt_box`). `theta_board`: the board's own theta, `Σ_k C(t,k) y^k = (1 + y)^t`, through
  `BoardUnits.grouping`.

Sums are `TwoReadings.sum` over lists; no `Finset`. No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace BoardDuality

open TwoReadings

variable {R : Type} [CommRing R]

/-- one flip's sign in the pairing: `−1` exactly when both flips are ones -/
def sgn : Bool → Bool → R
  | true, true => -1
  | true, false => 1
  | false, true => 1
  | false, false => 1

/-- the parity pairing of two addresses: the product of the flips' signs -/
def chi : List Bool → List Bool → R
  | x :: a, y :: b => sgn x y * chi a b
  | _, _ => 1

/-- the transform of a reading against the pairing, over the `2^t` addresses -/
def T (t : ℕ) (f : List Bool → R) (a : List Bool) : R :=
  sum (fun b => chi a b * f b) (TwoStages.allAddr t)

theorem chi_cons (x y : Bool) (a b : List Bool) : (chi (x :: a) (y :: b) : R) = sgn x y * chi a b :=
  rfl

theorem sum_mul_const {α : Type} (k : R) (g : α → R) : ∀ L : List α,
    sum (fun x => k * g x) L = k * sum g L
  | [] => by simp only [sum]; ring
  | x :: L => by simp only [sum, sum_mul_const k g L]; ring

/-! ## (D1) Orthogonality -/

/-- one more flip: the pairing sum of depth `t + 1` is the one-flip factor times the sum of depth `t` -/
theorem pair_cons (t : ℕ) (x z : Bool) (a c : List Bool) :
    sum (fun b => chi (x :: a) b * chi b (z :: c)) (TwoStages.allAddr (t + 1))
      = (sgn x true * sgn true z + sgn x false * sgn false z)
          * sum (fun b => (chi a b * chi b c : R)) (TwoStages.allAddr t) := by
  rw [TwoStages.allAddr, sum_append, sum_map, sum_map]
  show sum (fun y => chi (x :: a) (true :: y) * chi (true :: y) (z :: c)) (TwoStages.allAddr t)
      + sum (fun y => chi (x :: a) (false :: y) * chi (false :: y) (z :: c)) (TwoStages.allAddr t) = _
  have h1 : sum (fun y => chi (x :: a) (true :: y) * chi (true :: y) (z :: c)) (TwoStages.allAddr t)
      = sgn x true * sgn true z * sum (fun b => (chi a b * chi b c : R)) (TwoStages.allAddr t) := by
    rw [← sum_mul_const]
    apply TwoReadings.sum_congr_mem
    intro y _
    rw [chi_cons, chi_cons]; ring
  have h0 : sum (fun y => chi (x :: a) (false :: y) * chi (false :: y) (z :: c)) (TwoStages.allAddr t)
      = sgn x false * sgn false z * sum (fun b => (chi a b * chi b c : R)) (TwoStages.allAddr t) := by
    rw [← sum_mul_const]
    apply TwoReadings.sum_congr_mem
    intro y _
    rw [chi_cons, chi_cons]; ring
  rw [h1, h0]; ring

/-- (D1) an address paired with itself over the budget: `2^t` -/
theorem orth_self : ∀ (t : ℕ) (a : List Bool), a.length = t →
    sum (fun b => (chi a b * chi b a : R)) (TwoStages.allAddr t) = 2 ^ t
  | 0, [], _ => by
      show (1 : R) * 1 + 0 = 2 ^ 0
      ring
  | t + 1, x :: a, h => by
      have ha : a.length = t := Nat.succ.inj h
      rw [pair_cons, orth_self t a ha]
      cases x
      · show ((1 : R) * 1 + 1 * 1) * 2 ^ t = 2 ^ (t + 1)
        ring
      · show ((-1 : R) * (-1) + 1 * 1) * 2 ^ t = 2 ^ (t + 1)
        ring

/-- (D1) two different addresses paired over the budget: `0` -/
theorem orth_ne : ∀ (t : ℕ) (a c : List Bool), a.length = t → c.length = t → a ≠ c →
    sum (fun b => (chi a b * chi b c : R)) (TwoStages.allAddr t) = 0
  | 0, [], [], _, _, hne => absurd rfl hne
  | t + 1, x :: a, z :: c, ha, hc, hne => by
      have ha' : a.length = t := Nat.succ.inj ha
      have hc' : c.length = t := Nat.succ.inj hc
      rw [pair_cons]
      cases x <;> cases z
      · rw [orth_ne t a c ha' hc' (fun h => hne (by rw [h]))]
        ring
      · show ((1 : R) * (-1) + 1 * 1) * sum (fun b => (chi a b * chi b c : R)) (TwoStages.allAddr t) = 0
        ring
      · show ((-1 : R) * 1 + 1 * 1) * sum (fun b => (chi a b * chi b c : R)) (TwoStages.allAddr t) = 0
        ring
      · rw [orth_ne t a c ha' hc' (fun h => hne (by rw [h]))]
        ring

/-- (D1) ORTHOGONALITY, in one line: `Σ_b chi a b · chi b c` is `2^t` if `a = c` and `0` otherwise -/
theorem orth (t : ℕ) (a c : List Bool) (ha : a.length = t) (hc : c.length = t) :
    sum (fun b => (chi a b * chi b c : R)) (TwoStages.allAddr t) = if a = c then 2 ^ t else 0 :=
  match decEq a c with
  | isFalse h => by rw [if_neg h]; exact orth_ne t a c ha hc h
  | isTrue h => by rw [if_pos h]; subst h; exact orth_self t a ha

/-! ## (D2) Applied twice, the transform is the budget -/

/-- the transform at an address of depth `t + 1`: two transforms of depth `t`, one per first flip -/
theorem T_cons (t : ℕ) (f : List Bool → R) (x : Bool) (a : List Bool) :
    T (t + 1) f (x :: a) = sgn x true * T t (fun b => f (true :: b)) a
      + sgn x false * T t (fun b => f (false :: b)) a := by
  unfold T
  rw [TwoStages.allAddr, sum_append, sum_map, sum_map, ← sum_mul_const, ← sum_mul_const]
  congr 1
  · apply TwoReadings.sum_congr_mem
    intro y _
    show sgn x true * chi a y * f (true :: y) = _
    ring
  · apply TwoReadings.sum_congr_mem
    intro y _
    show sgn x false * chi a y * f (false :: y) = _
    ring

/-- the transform is linear -/
theorem T_lin (t : ℕ) (k₁ k₂ : R) (f g : List Bool → R) (a : List Bool) :
    T t (fun b => k₁ * f b + k₂ * g b) a = k₁ * T t f a + k₂ * T t g a := by
  unfold T
  rw [← sum_mul_const, ← sum_mul_const, ← sum_add]
  apply TwoReadings.sum_congr_mem
  intro y _
  ring

/-- (D2) THE BUDGET. The pairing applied twice returns `2^t` times the reading -/
theorem T_T : ∀ (t : ℕ) (f : List Bool → R) (a : List Bool), a.length = t →
    T t (T t f) a = 2 ^ t * f a
  | 0, f, [], _ => by
      show (1 : R) * ((1 : R) * f [] + 0) + 0 = 2 ^ 0 * f []
      ring
  | t + 1, f, x :: a, h => by
      have ha : a.length = t := Nat.succ.inj h
      rw [T_cons]
      have e1 : (fun b => T (t + 1) f (true :: b))
          = (fun b => (-1 : R) * T t (fun c => f (true :: c)) b + 1 * T t (fun c => f (false :: c)) b) :=
        funext fun b => T_cons t f true b
      have e0 : (fun b => T (t + 1) f (false :: b))
          = (fun b => (1 : R) * T t (fun c => f (true :: c)) b + 1 * T t (fun c => f (false :: c)) b) :=
        funext fun b => T_cons t f false b
      rw [e1, e0, T_lin, T_lin, T_T t _ a ha, T_T t _ a ha]
      cases x
      · show (1 : R) * (-1 * (2 ^ t * f (true :: a)) + 1 * (2 ^ t * f (false :: a)))
            + 1 * (1 * (2 ^ t * f (true :: a)) + 1 * (2 ^ t * f (false :: a))) = 2 ^ (t + 1) * f (false :: a)
        ring
      · show (-1 : R) * (-1 * (2 ^ t * f (true :: a)) + 1 * (2 ^ t * f (false :: a)))
            + 1 * (1 * (2 ^ t * f (true :: a)) + 1 * (2 ^ t * f (false :: a))) = 2 ^ (t + 1) * f (true :: a)
        ring

/-! ## (D3) The board form -/

/-- the zeros of an address -/
def numZeros (a : List Bool) : ℕ := a.count false

theorem numZeros_true (a : List Bool) : numZeros (true :: a) = numZeros a :=
  List.count_cons_of_ne (by decide)

theorem numZeros_false (a : List Bool) : numZeros (false :: a) = numZeros a + 1 :=
  List.count_cons_self

/-- zeros and ones fill the address -/
theorem zeros_add_ones : ∀ a : List Bool, numZeros a + numOnes a = a.length
  | [] => rfl
  | true :: a => by
      rw [numZeros_true, Records.numOnes_true, List.length_cons, ← zeros_add_ones a, Nat.add_assoc]
  | false :: a => by
      rw [numZeros_false, Records.numOnes_false, List.length_cons, ← zeros_add_ones a,
        Nat.add_right_comm]

/-- the enumerator: an address read by its zeros and its ones -/
def wt (x y : R) (b : List Bool) : R := x ^ numZeros b * y ^ numOnes b

/-- (D3) the transform of the enumerator: `(x + y)^(zeros a) · (x − y)^(ones a)` -/
theorem T_wt (x y : R) : ∀ (t : ℕ) (a : List Bool), a.length = t →
    T t (wt x y) a = (x + y) ^ numZeros a * (x - y) ^ numOnes a
  | 0, [], _ => by
      show (1 : R) * (x ^ 0 * y ^ 0) + 0 = (x + y) ^ 0 * (x - y) ^ 0
      ring
  | t + 1, z :: a, h => by
      have ha : a.length = t := Nat.succ.inj h
      rw [T_cons]
      have e1 : (fun b => wt x y (true :: b)) = (fun b => y * wt x y b + 0 * wt x y b) :=
        funext fun b => by
          unfold wt
          rw [numZeros_true, Records.numOnes_true]; ring
      have e0 : (fun b => wt x y (false :: b)) = (fun b => x * wt x y b + 0 * wt x y b) :=
        funext fun b => by
          unfold wt
          rw [numZeros_false, Records.numOnes_false]; ring
      rw [e1, e0, T_lin, T_lin, T_wt x y t a ha]
      cases z
      · rw [numZeros_false, Records.numOnes_false]
        show (1 : R) * (y * ((x + y) ^ numZeros a * (x - y) ^ numOnes a)
            + 0 * ((x + y) ^ numZeros a * (x - y) ^ numOnes a))
          + 1 * (x * ((x + y) ^ numZeros a * (x - y) ^ numOnes a)
            + 0 * ((x + y) ^ numZeros a * (x - y) ^ numOnes a)) = _
        ring
      · rw [numZeros_true, Records.numOnes_true]
        show (-1 : R) * (y * ((x + y) ^ numZeros a * (x - y) ^ numOnes a)
            + 0 * ((x + y) ^ numZeros a * (x - y) ^ numOnes a))
          + 1 * (x * ((x + y) ^ numZeros a * (x - y) ^ numOnes a)
            + 0 * ((x + y) ^ numZeros a * (x - y) ^ numOnes a)) = _
        ring

/-- (D3) the transform of the enumerator depends on the address only through its box -/
theorem T_wt_box (x y : R) (t : ℕ) (a a' : List Bool) (ha : a.length = t) (ha' : a'.length = t)
    (hbox : numOnes a = numOnes a') : T t (wt x y) a = T t (wt x y) a' := by
  have hz : numZeros a = numZeros a' := by
    have h1 := zeros_add_ones a
    have h2 := zeros_add_ones a'
    rw [ha, hbox] at h1
    rw [ha', ← h1] at h2
    exact (Nat.add_right_cancel h2).symm
  rw [T_wt x y t a ha, T_wt x y t a' ha', hz, hbox]

/-- the ones of the addresses, enumerated: `Σ_b y^(ones b) = (1 + y)^t` -/
theorem ones_enumerated (y : R) : ∀ t : ℕ,
    sum (fun b => y ^ numOnes b) (TwoStages.allAddr t) = (1 + y) ^ t
  | 0 => by
      show y ^ 0 + (0 : R) = (1 + y) ^ 0
      ring
  | t + 1 => by
      rw [TwoStages.allAddr, sum_append, sum_map, sum_map]
      show sum (fun b => y ^ numOnes (true :: b)) (TwoStages.allAddr t)
        + sum (fun b => y ^ numOnes (false :: b)) (TwoStages.allAddr t) = _
      have e1 : (fun b => y ^ numOnes (true :: b)) = (fun b => y * y ^ numOnes b) :=
        funext fun b => by rw [Records.numOnes_true]; ring
      have e0 : (fun b => y ^ numOnes (false :: b)) = (fun b => y ^ numOnes b) :=
        funext fun b => by rw [Records.numOnes_false]
      rw [e1, e0, sum_mul_const, ones_enumerated y t]
      ring

/-- (D3) THE BOARD'S OWN THETA: `Σ_{k ≤ t} C(t,k) · y^k = (1 + y)^t`, the units grouped into boxes -/
theorem theta_board (y : R) (t : ℕ) : BoardUnits.wsum t (fun k => y ^ k) (t + 1) = (1 + y) ^ t := by
  rw [← BoardUnits.grouping, ones_enumerated]

end BoardDuality
end InformationTheory
