-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Source.ShareCut

/-!
# The rate stream: the digits are the carries of a stream that is its own board

A share is one stream of carries (the fractional digits). It generates an IMPLICIT stream, the
RATE STREAM, by the halving itself: of the units from `2^t` up to `2^(t+1)`, the first
`held + carry` are held, where `held` is what the budget of `2^t` holds and the carry is the
digit. So the budget of `2^(t+1)` units holds twice what the budget of `2^t` holds, plus the
carry, as a count of the stream's own choices.

* `rate_holds`: the rate stream's own record at the budget of `2^t` units holds exactly the count
  the share's first `t` digits spell (`EntropyOrder.fracSpell`). The stream IS the board, and what
  the board holds is what the digits spell. So the ratio of the rate stream to the budget, at
  every budget, is the spelled count over `2^t`, exactly; what the digits beyond the budget carry
  is the leftover.
* `fairStream`, `fair_holds`, `fair_unbiased`: the stream of the half (one whole unit at the first
  halving and none after) holds exactly half of every budget of at least two units: it is the
  unbiased source, with drift zero at every such budget.
* `splitRecord_unbiased_iff`, `fairBudgetEquiv`, `canonical_is_fair`: a budget given as held and
  left is fair exactly when the two parts are equal, and the fair budgets are the whole numbers,
  one for one.

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory

open EntropyOrder Physics.TickBudget

/-- the hops forward of two records joined are the hops forward of each -/
theorem forward_append' : ∀ p q : RandomWalkPath, forward (p ++ q) = forward p + forward q
  | [], q => by show forward q = 0 + forward q; rw [Int.zero_add]
  | b :: p, q => by
    show (if b then 1 else 0) + forward (p ++ q) = (if b then 1 else 0) + forward p + forward q
    rw [forward_append' p q, Int.add_assoc]

/-- the hops back of two records joined are the hops back of each -/
theorem back_append' : ∀ p q : RandomWalkPath, back (p ++ q) = back p + back q
  | [], q => by show back q = 0 + back q; rw [Int.zero_add]
  | b :: p, q => by
    show (if b then 0 else 1) + back (p ++ q) = (if b then 0 else 1) + back p + back q
    rw [back_append' p q, Int.add_assoc]

/-- the listing of `a + b` places is the listing of `a` places followed by `b` places shifted -/
theorem range_add' (a : ℕ) : ∀ b : ℕ, List.range (a + b) = List.range a ++ (List.range b).map (a + ·)
  | 0 => by rw [Nat.add_zero, List.range_zero, List.map_nil, List.append_nil]
  | b + 1 => by
    rw [← Nat.add_assoc, List.range_succ, range_add' a b, List.range_succ, List.map_append,
      List.append_assoc]
    rfl

/-- of the first `N` places, those below `k` are marked: the marked ones number the smaller of `k`
and `N` -/
theorem forward_first (k : ℕ) : ∀ N : ℕ,
    forward ((List.range N).map fun i => decide (i < k)) = ((min k N : ℕ) : ℤ)
  | 0 => by rw [Nat.min_zero]; rfl
  | N + 1 => by
    rw [List.range_succ, List.map_append, forward_append', forward_first k N]
    show ((min k N : ℕ) : ℤ) + ((if decide (N < k) then 1 else 0) + 0) = ((min k (N + 1) : ℕ) : ℤ)
    by_cases h : N < k
    · rw [decide_eq_true h]
      show ((min k N : ℕ) : ℤ) + (1 + 0) = ((min k (N + 1) : ℕ) : ℤ)
      omega
    · rw [decide_eq_false h]
      show ((min k N : ℕ) : ℤ) + (0 + 0) = ((min k (N + 1) : ℕ) : ℤ)
      omega

/-- THE RATE STREAM OF A STREAM OF CARRIES: place `0` is left; of the places from `2^t` up to
`2^(t+1)`, the first `held + carry` are held -/
def rateBits (s : ℕ → Bool) (n : ℕ) : Bool :=
  if n = 0 then false
  else decide (n - 2 ^ Nat.log2 n
    < fracSpell s (Nat.log2 n) + (s (2 * Nat.log2 n + 1)).toNat)

/-- on the places from `2^t` up to `2^(t+1)` the rate stream marks the first `held + carry` -/
theorem rateBits_upper (s : ℕ → Bool) (t : ℕ) (i : Fin (2 ^ t)) :
    rateBits s (2 ^ t + i.1) = decide (i.1 < fracSpell s t + (s (2 * t + 1)).toNat) := by
  have hi := i.2
  have hpos : 0 < 2 ^ t := Nat.pow_pos (by decide)
  have h0 : 2 ^ t + i.1 ≠ 0 := by omega
  have hlt : 2 ^ t + i.1 < 2 ^ (t + 1) := by rw [Nat.pow_succ]; omega
  have hlog : Nat.log2 (2 ^ t + i.1) = t :=
    Nat.le_antisymm (Nat.le_of_lt_succ ((Nat.log2_lt h0).mpr hlt))
      ((Nat.le_log2 h0).mpr (Nat.le_add_right _ _))
  unfold rateBits
  rw [if_neg h0, hlog, Nat.add_sub_cancel_left]

/-- **THE RATE STREAM HOLDS WHAT THE DIGITS SPELL**: of the budget of `2^t` units, the rate
stream's own choices hold exactly the count the first `t` carries spell -/
theorem rate_holds (s : ℕ → Bool) : ∀ t : ℕ,
    forward ((List.range (2 ^ t)).map (rateBits s)) = (fracSpell s t : ℤ)
  | 0 => by
    show forward ((List.range 1).map (rateBits s)) = ((0 : ℕ) : ℤ)
    rfl
  | t + 1 => by
    have ih := rate_holds s t
    have hlt := IIDParticleSource.fracSpell_lt s t
    have hb : (s (2 * t + 1)).toNat ≤ 1 := by
      cases s (2 * t + 1)
      · exact Nat.zero_le 1
      · exact Nat.le_refl 1
    have hk : fracSpell s t + (s (2 * t + 1)).toNat ≤ 2 ^ t := by omega
    have hsplit : 2 ^ (t + 1) = 2 ^ t + 2 ^ t := by rw [Nat.pow_succ]; omega
    have hupper : ((List.range (2 ^ t)).map (2 ^ t + ·)).map (rateBits s)
        = (List.range (2 ^ t)).map
            (fun i => decide (i < fracSpell s t + (s (2 * t + 1)).toNat)) := by
      rw [List.map_map]
      apply List.map_congr_left
      intro i hi
      exact rateBits_upper s t ⟨i, List.mem_range.mp hi⟩
    rw [hsplit, range_add', List.map_append, forward_append', ih, hupper,
      forward_first, Nat.min_eq_left hk]
    show (fracSpell s t : ℤ) + ((fracSpell s t + (s (2 * t + 1)).toNat : ℕ) : ℤ)
      = ((2 * fracSpell s t + (s (2 * t + 1)).toNat : ℕ) : ℤ)
    omega

/-- THE RATE STREAM, as a level-one object -/
def EntropyReal.rateStream (x : EntropyReal) : EntropyReal :=
  entropyRealEquivFunNat.symm (rateBits (bits x))

/-- **THE STREAM IS THE BOARD, AND IT HOLDS WHAT THE DIGITS SPELL**: the rate stream, as its own
source of the budget `2^t`, holds on its own record exactly what the share's digits spell there -/
theorem EntropyReal.rate_record_holds (x : EntropyReal) (t : ℕ) :
    forward (@IIDParticleSource.record t (x.rateStream.source t))
      = (@IIDParticleSource.ownShare t (x.source t) : ℤ) := by
  show forward ((List.range (2 ^ t)).map
      (entropyRealEquivFunNat (entropyRealEquivFunNat.symm (rateBits (bits x))))) = _
  rw [Equiv.apply_symm_apply]
  exact rate_holds (bits x) t

/-- the carries of the half: one whole unit at the first halving and none after -/
def halfCarries : ℕ → Bool := fun i => decide (i = 1)

theorem fracSpell_half : ∀ t : ℕ, fracSpell halfCarries (t + 1) = 2 ^ t
  | 0 => rfl
  | t + 1 => by
    have ih := fracSpell_half t
    have hd : halfCarries (2 * (t + 1) + 1) = false := decide_eq_false (by omega)
    show 2 * fracSpell halfCarries (t + 1) + (halfCarries (2 * (t + 1) + 1)).toNat = 2 ^ (t + 1)
    rw [ih, hd, Nat.pow_succ]
    show 2 * 2 ^ t + 0 = 2 ^ t * 2
    omega

/-- THE FAIR STREAM: the rate stream of the half -/
def fairStream : EntropyReal := entropyRealEquivFunNat.symm (rateBits halfCarries)

/-- the fair stream holds exactly half of every budget of at least two units -/
theorem fair_holds (t : ℕ) :
    forward (@IIDParticleSource.record (t + 1) (fairStream.source (t + 1))) = ((2 ^ t : ℕ) : ℤ) := by
  show forward ((List.range (2 ^ (t + 1))).map
      (entropyRealEquivFunNat (entropyRealEquivFunNat.symm (rateBits halfCarries)))) = _
  rw [Equiv.apply_symm_apply, rate_holds, fracSpell_half]

/-- **THE FAIR STREAM IS THE UNBIASED SOURCE**: at every budget of at least two units its own
record's drift is zero -/
theorem fair_unbiased (t : ℕ) :
    drift (@IIDParticleSource.record (t + 1) (fairStream.source (t + 1))) = 0 := by
  have hc := @IIDParticleSource.own_conservation (t + 1) (fairStream.source (t + 1))
  have hf := fair_holds t
  have hp : ((2 ^ (t + 1) : ℕ) : ℤ) = 2 * ((2 ^ t : ℕ) : ℤ) := by
    rw [Nat.pow_succ]; push_cast; omega
  unfold drift
  omega

/-! ## The fair budgets are the whole numbers

A budget of `p + q` flips given as `p` held and `q` left is the record of `p` trues then `q`
falses. It is unbiased exactly when `p = q`, and the unbiased ones are the whole numbers, one for
each count `n`, as `n` held and `n` left: the library's canonical source's own path
(`CanonicalIIDParticleSource.toCanonical`). -/

theorem forward_replicate_true : ∀ n : ℕ, forward (List.replicate n true) = (n : ℤ)
  | 0 => rfl
  | n + 1 => by
    show (1 : ℤ) + forward (List.replicate n true) = ((n + 1 : ℕ) : ℤ)
    rw [forward_replicate_true n]; omega

theorem forward_replicate_false : ∀ n : ℕ, forward (List.replicate n false) = 0
  | 0 => rfl
  | n + 1 => by
    show (0 : ℤ) + forward (List.replicate n false) = 0
    rw [forward_replicate_false n]; rfl

theorem back_replicate_true : ∀ n : ℕ, back (List.replicate n true) = 0
  | 0 => rfl
  | n + 1 => by
    show (0 : ℤ) + back (List.replicate n true) = 0
    rw [back_replicate_true n]; rfl

theorem back_replicate_false : ∀ n : ℕ, back (List.replicate n false) = (n : ℤ)
  | 0 => rfl
  | n + 1 => by
    show (1 : ℤ) + back (List.replicate n false) = ((n + 1 : ℕ) : ℤ)
    rw [back_replicate_false n]; omega

/-- THE RECORD OF A BUDGET GIVEN AS `p` HELD AND `q` LEFT -/
def splitRecord (p q : ℕ) : RandomWalkPath := List.replicate p true ++ List.replicate q false

/-- the record of `p` held and `q` left holds `p`, leaves `q`, and drifts by their difference -/
theorem splitRecord_drift (p q : ℕ) : drift (splitRecord p q) = (p : ℤ) - (q : ℤ) := by
  unfold drift splitRecord
  rw [forward_append', back_append', forward_replicate_true, forward_replicate_false,
    back_replicate_true, back_replicate_false]
  omega

/-- **A BUDGET IS FAIR EXACTLY WHEN ITS TWO PARTS ARE EQUAL** -/
theorem splitRecord_unbiased_iff (p q : ℕ) : drift (splitRecord p q) = 0 ↔ p = q := by
  rw [splitRecord_drift]
  constructor
  · intro h; omega
  · intro h; omega

/-- **THE FAIR BUDGETS ARE THE WHOLE NUMBERS**: the budgets given as held and left whose record is
unbiased are, one for one, the counts: the count `n` is `n` held and `n` left -/
def fairBudgetEquiv : EntropyNat ≃ {b : ℕ × ℕ // drift (splitRecord b.1 b.2) = 0} :=
  entropyNatEquivNat.trans
    { toFun := fun n => ⟨(n, n), (splitRecord_unbiased_iff n n).2 rfl⟩
      invFun := fun b => b.1.1
      left_inv := fun _ => rfl
      right_inv := fun b => by
        have h := (splitRecord_unbiased_iff b.1.1 b.1.2).1 b.2
        apply Subtype.ext
        show (b.1.1, b.1.1) = b.1
        rw [Prod.ext_iff]
        exact ⟨rfl, h⟩ }

/-- the canonical source's path at the count `n` is the fair budget of `n`, sorted -/
theorem canonical_is_fair (t : ℕ) [inst : CanonicalIIDParticleSource t] (n : ℕ) :
    inst.stream n = (splitRecord n n).mergeSort (fun a b => !a && b) :=
  inst.toCanonical n

end InformationTheory
