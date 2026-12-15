-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Common.TicketCuts
public import InformationTheory.EntropyNumber.Int
public import LongWay.Emc2.TickBudget

/-!
# The ticket read from its centre: station and shadow, the half turn, the part within

A cut of a ticket of length `2n` read from its centre is a signed offset `d`: the SHADOW holds
`n − d` and the STATION `n + d`, and together they hold the whole budget `2n`. Turning the
ticket end for end is a half turn, `d ↦ −d`, which is `Prod.swap` on the cut. The cuts of `2n`
with the shadow below the centre are indexed by the cuts `(a, e)` of `n`: offset `e`, shadow
`a = n − e`, station `n + e`.

Nothing divided; no `Finset` sums; primality is `TicketCuts.pr` (choice-free trial division).

## Main statements
* C1 CENTRE: `cutsFrom_add`, `cutsFrom_turn`, `centre_split`, `cuts_by_offsets`, `place_turn`,
  `r_centre` (`r(2n) = pr(n)·pr(n) + 2·h(n)`).
* C2 STATION AND SHADOW HOLD THE BUDGET: `place_budget`, `place_reads`, `signed_turn`,
  `offset_budget`, `entropyInt_offset_budget`, `entropyIntEquivInt_false`,
  `entropyIntEquivInt_true`.
* C3 THE EVEN–ODD SPLIT: `good_offset_parity`, `station_parity`, `h_even_offsets`, `h_parity`,
  `par_step_one`, `par_step_two`.
* C4 THE PART WITHIN: `primes_length_eq`, `rlen_mul`, `rlen_prime`, `prime_of_rlen_one`,
  `good_iff_rlen_two`, `within_eq`, `tick_within`, `good_offset_iff_within`.
* C5 THE BOOKS ONE BUS AT A TIME: `bus_lines_up`, `bus_never_both`, `dv_lines_up`,
  `bus_count`, `bus_count_mirror`, `bus_both_of_dvd`, `bus_both_of_not_dvd`.
* C6 THE SYMMETRIC STEP: `cuts_step_centre`, `h_step_two`, `step_term_split`.
* Part D: `bus_own_prime_count`, `bus_line_neither`, `two_bus_neither` (D1, the neither-prime
  cuts on one bus's line, exact when the bus divides the length); `r_step_centre` (D2);
  `rlen_row`, `within_record_total` (D3, the
  total of the parts' record lengths over the offsets).
-/

@[expose] public section

namespace InformationTheory
namespace TicketMirror

open TwoReadings TicketCuts

/-! ## Helpers on `if` -/

theorem ite_yes {c : Prop} [hd : Decidable c] (hc : c) (x y : ℤ) : (if c then x else y) = x := by
  cases hd with
  | isTrue _ => rfl
  | isFalse hn => exact absurd hc hn

theorem ite_no {c : Prop} [hd : Decidable c] (hc : ¬ c) (x y : ℤ) : (if c then x else y) = y := by
  cases hd with
  | isTrue h => exact absurd h hc
  | isFalse _ => rfl

/-- the mirror on the cuts, for any reading of a piece: the second pieces carry the same total as
the first pieces -/
theorem sum_snd_eq_sum_fst (u : ℕ → ℤ) (m : ℕ) :
    sum (fun c => u c.2) (cuts m) = sum (fun c => u c.1) (cuts m) := by
  have h : sum (fun c => u c.2) (cuts m) = sum (fun c => u c.1) ((cuts m).map Prod.swap) := by
    rw [sum_map]; rfl
  rw [h]; unfold cuts; rw [cuts_swap, sum_reverse]

/-! ## C1. CENTRE -/

/-- a run of cuts splits where the first part reaches `a + b` -/
theorem cutsFrom_add : ∀ (b a c : ℕ),
    cutsFrom a (b + c) = (cutsFrom a b).map (fun x => (x.1, x.2 + c)) ++ cutsFrom (a + b) c
  | 0, a, c => by
      rw [Nat.zero_add, Nat.add_zero]; rfl
  | b + 1, a, c => by
      rw [show b + 1 + c = (b + c) + 1 by omega]
      show (a, b + c + 1) :: cutsFrom (a + 1) (b + c)
        = ((a, b + 1) :: cutsFrom (a + 1) b).map (fun x => (x.1, x.2 + c)) ++ cutsFrom (a + (b + 1)) c
      rw [cutsFrom_add b (a + 1) c, List.map_cons, List.cons_append,
        show a + 1 + b = a + (b + 1) by omega, show b + 1 + c = b + c + 1 by omega]

/-- the half turn of a run of cuts that starts at `a + 1`: read from the other end it is the run
from `1` with the second part carried `a` further -/
theorem cutsFrom_turn (a : ℕ) : ∀ b : ℕ,
    ((cutsFrom (a + 1) b).map Prod.swap).reverse = (cutsFrom 1 b).map (fun c => (c.1, c.2 + a))
  | 0 => rfl
  | b + 1 => by
      have ih := cutsFrom_turn a b
      rw [cutsFrom_snoc b (a + 1), List.map_append, List.reverse_append, List.map_map]
      have hm : (cutsFrom (a + 1) b).map (Prod.swap ∘ fun c => (c.1, c.2 + 1))
          = ((cutsFrom (a + 1) b).map Prod.swap).map (fun c => (c.1 + 1, c.2)) := by
        rw [List.map_map]; rfl
      rw [hm, ← List.map_reverse (f := fun c : ℕ × ℕ => (c.1 + 1, c.2))
        (l := List.map Prod.swap (cutsFrom (a + 1) b)), ih,
        show cutsFrom 1 (b + 1) = (1, b + 1) :: cutsFrom (1 + 1) b from rfl, cutsFrom_succ_left b 1]
      simp only [List.map_cons, List.map_nil, List.reverse_cons, List.reverse_nil, List.nil_append,
        List.map_map, List.cons_append]
      refine congrArg₂ List.cons ?_ ?_
      · show (1, a + 1 + b) = (1, b + 1 + a)
        rw [show a + 1 + b = b + 1 + a by omega]
      · apply List.map_congr_left; intro c _; rfl

/-- the half: the cuts of `2n` whose shadow is below the centre, one for each cut `(a, e)` of `n`:
offset `e`, shadow `a`, station `n + e` -/
def half (n : ℕ) : List (ℕ × ℕ) := (cuts n).map (fun c => (c.1, c.2 + n))

/-- C1. THE CUTS OF `2n` READ FROM THE CENTRE: the half, the centre cut `(n, n)`, and the half
turned end for end. Here `n = k + 1`. -/
theorem centre_split (k : ℕ) :
    cuts (2 * (k + 1)) = half (k + 1) ++ (k + 1, k + 1) :: ((half (k + 1)).map Prod.swap).reverse := by
  have hturn : cutsFrom (k + 1 + 1) k = ((half (k + 1)).map Prod.swap).reverse := by
    have h := cutsFrom_turn (k + 1) k
    have h2 : (((cutsFrom (k + 1 + 1) k).map Prod.swap).reverse.reverse).map Prod.swap
        = (((cutsFrom 1 k).map (fun c => (c.1, c.2 + (k + 1)))).reverse).map Prod.swap := by
      rw [h]
    rw [List.reverse_reverse, List.map_map] at h2
    have hid : (Prod.swap ∘ Prod.swap : ℕ × ℕ → ℕ × ℕ) = id := funext fun c => rfl
    rw [hid, List.map_id] at h2
    rw [h2, List.map_reverse]
    rfl
  unfold cuts
  rw [show 2 * (k + 1) - 1 = k + (k + 1) by omega, cutsFrom_add k 1 (k + 1),
    show cutsFrom (1 + k) (k + 1) = (1 + k, k + 1) :: cutsFrom (1 + k + 1) k from rfl,
    show 1 + k = k + 1 by omega, hturn]
  rfl

/-- `h(n)`: the good cuts with the shadow below the centre, read by offset -/
def halfR (n : ℕ) : ℤ := sum (fun c => pr c.1 * pr (c.2 + n)) (cuts n)

/-- C1. `r(2n) = pr(n)·pr(n) + 2·h(n)`: the whole rotation is the centre cut plus twice the
half count. Here `n = k + 1`. -/
theorem r_centre (k : ℕ) : r (2 * (k + 1)) = pr (k + 1) * pr (k + 1) + 2 * halfR (k + 1) := by
  unfold r
  rw [centre_split, sum_append]
  show _ + (f (k + 1, k + 1) * g (k + 1, k + 1) + _) = _
  rw [sum_reverse, sum_map]
  have hs : sum (fun y => f y.swap * g y.swap) (half (k + 1)) = sum (fun c => f c * g c) (half (k + 1)) :=
    sum_congr_mem _ _ _ (fun c _ => fg_swap c)
  rw [hs]
  have hh : sum (fun c => f c * g c) (half (k + 1)) = halfR (k + 1) := by
    unfold half halfR; rw [sum_map]; rfl
  rw [hh]
  show halfR (k + 1) + (pr (k + 1) * pr (k + 1) + halfR (k + 1)) = _
  ring

/-- a signed offset: a magnitude and a side (`true`: the station ahead of the centre) -/
def place (n : ℕ) : ℕ × Bool → ℕ × ℕ
  | (e, true) => (n - e, n + e)
  | (e, false) => (n + e, n - e)

/-- the half turn changes the side, and that is the mirror of the cut -/
theorem place_turn (n e : ℕ) (s : Bool) : place n (e, !s) = (place n (e, s)).swap := by
  cases s <;> rfl

/-- the signed offsets `−(n − 1) … n − 1`, as magnitudes with a side; `0` once -/
def offsets (n : ℕ) : List (ℕ × Bool) :=
  (cuts n).map (fun c => (c.2, true)) ++ (0, true) :: ((cuts n).map (fun c => (c.2, false))).reverse

/-- C1. The cuts of `2n` are the signed offsets, placed. Here `n = k + 1`. -/
theorem cuts_by_offsets (k : ℕ) : cuts (2 * (k + 1)) = (offsets (k + 1)).map (place (k + 1)) := by
  rw [centre_split]
  unfold offsets half
  rw [List.map_append, List.map_cons, List.map_reverse]
  simp only [List.map_map]
  have h1 : (cuts (k + 1)).map (place (k + 1) ∘ fun c => (c.2, true))
      = (cuts (k + 1)).map (fun c => (c.1, c.2 + (k + 1))) := by
    apply List.map_congr_left
    intro c hc
    have := (mem_cuts _ c).mp hc
    show (k + 1 - c.2, k + 1 + c.2) = (c.1, c.2 + (k + 1))
    rw [Prod.mk.injEq]; exact ⟨by omega, by omega⟩
  have h2 : (cuts (k + 1)).map (place (k + 1) ∘ fun c => (c.2, false))
      = (cuts (k + 1)).map (Prod.swap ∘ fun c => (c.1, c.2 + (k + 1))) := by
    apply List.map_congr_left
    intro c hc
    have := (mem_cuts _ c).mp hc
    show (k + 1 + c.2, k + 1 - c.2) = (c.2 + (k + 1), c.1)
    rw [Prod.mk.injEq]; exact ⟨by omega, by omega⟩
  rw [h1, h2]
  rfl

/-! ## C2. STATION AND SHADOW HOLD THE BUDGET -/

/-- the signed value of an offset, in `ℤ` -/
def signed : ℕ × Bool → ℤ
  | (e, true) => e
  | (e, false) => -e

theorem signed_turn (e : ℕ) (s : Bool) : signed (e, !s) = -signed (e, s) := by
  cases s
  · show (e : ℤ) = -(-(e : ℤ)); rw [Int.neg_neg]
  · rfl

/-- the shadow reads `n − d`, the station `n + d` -/
theorem place_reads (n : ℕ) (x : ℕ × Bool) (hx : x.1 ≤ n) :
    ((place n x).1 : ℤ) = n - signed x ∧ ((place n x).2 : ℤ) = n + signed x := by
  obtain ⟨e, s⟩ := x
  cases s
  · show ((n + e : ℕ) : ℤ) = n - -(e : ℤ) ∧ ((n - e : ℕ) : ℤ) = n + -(e : ℤ)
    have he : e ≤ n := hx
    rw [Int.ofNat_sub he]; push_cast; constructor <;> ring
  · show ((n - e : ℕ) : ℤ) = n - (e : ℤ) ∧ ((n + e : ℕ) : ℤ) = n + (e : ℤ)
    have he : e ≤ n := hx
    rw [Int.ofNat_sub he]; push_cast; constructor <;> ring

/-- C2. Station and shadow hold the whole budget `2n`. -/
theorem place_budget (n : ℕ) (x : ℕ × Bool) (hx : x.1 ≤ n) :
    (place n x).1 + (place n x).2 = 2 * n := by
  obtain ⟨e, s⟩ := x
  have he : e ≤ n := hx
  cases s
  · show n + e + (n - e) = 2 * n; omega
  · show n - e + (n + e) = 2 * n; omega

/-- C2 on `ℤ`: shadow `n − d` and station `n + d` hold `2n`, and the half turn swaps them -/
theorem offset_budget (n : ℕ) (d : ℤ) :
    ((n : ℤ) - d) + ((n : ℤ) + d) = 2 * n ∧ ((n : ℤ) - (-d), (n : ℤ) + (-d)) = ((n : ℤ) + d, (n : ℤ) - d) := by
  refine ⟨by ring, ?_⟩
  rw [Prod.mk.injEq]; exact ⟨by ring, by ring⟩

/-- C2 through the library's `EntropyInt ≃ ℤ` (which prints no choice): the offset read as an
entropy integer -/
theorem entropyInt_offset_budget (n : ℕ) (x : EntropyInt) :
    ((n : ℤ) - entropyIntEquivInt x) + ((n : ℤ) + entropyIntEquivInt x) = 2 * n :=
  (offset_budget n _).1

/-- the library's sign convention: side `false` is the magnitude -/
theorem entropyIntEquivInt_false (x : EntropyNat) :
    entropyIntEquivInt (x, false) = Int.ofNat (entropyNatEquivNat x) := rfl

/-- the library's sign convention: side `true` is `−(magnitude + 1)` -/
theorem entropyIntEquivInt_true (x : EntropyNat) :
    entropyIntEquivInt (x, true) = Int.negSucc (entropyNatEquivNat x) := rfl

/-! ## C3. THE EVEN–ODD SPLIT -/

/-- the parity reading: `1` when odd -/
def par (k : ℕ) : ℤ := ((k % 2 : ℕ) : ℤ)

theorem even_not_prime {k : ℕ} (hk : 3 ≤ k) (he : k % 2 = 0) : ¬ Nat.Prime k := by
  intro hp
  rcases hp.eq_one_or_self_of_dvd 2 (Nat.dvd_of_mod_eq_zero he) with h | h
  · omega
  · omega

theorem pr_even {k : ℕ} (hk : 3 ≤ k) (he : k % 2 = 0) : pr k = 0 := by
  rcases pr_cases k with h | h
  · exact h
  · exact absurd ((pr_eq_one_iff k).mp h) (even_not_prime hk he)

theorem odd_of_prime_ne_two {a : ℕ} (ha : Nat.Prime a) (h2 : a ≠ 2) : a % 2 = 1 := by
  rcases Nat.mod_two_eq_zero_or_one a with h | h
  · exact absurd ha (even_not_prime (by have := ha.two_le; omega) h)
  · exact h

/-- C3. If the shadow `a = n − e` and the station `n + e` are both prime and the shadow is not
`2`, the offset and the centre have opposite parity. -/
theorem good_offset_parity {a e n : ℕ} (ha : Nat.Prime a) (_hs : Nat.Prime (n + e)) (h2 : a ≠ 2)
    (hae : a + e = n) : (e + n) % 2 = 1 := by
  have := odd_of_prime_ne_two ha h2
  omega

/-- C3, the station alone: on a cut of `n`, a prime station `n + e` makes `e` and `n` of opposite
parity (the station is at least `3`). -/
theorem station_parity {a e n : ℕ} (ha : 1 ≤ a) (he : 1 ≤ e) (hae : a + e = n)
    (hs : Nat.Prime (n + e)) : (e + n) % 2 = 1 := by
  rcases Nat.mod_two_eq_zero_or_one (e + n) with h | h
  · exact absurd hs (even_not_prime (by omega) (by omega))
  · exact h

/-- C3. The offsets of the centre's own parity carry nothing (the cut `(2, 2n − 2)` included). -/
theorem h_even_offsets (n : ℕ) :
    sum (fun c => pr c.1 * pr (c.2 + n) * (1 - par (c.2 + n))) (cuts n) = 0 := by
  apply sum_zero_mem
  intro c hc
  obtain ⟨h1, h2, h3⟩ := (mem_cuts n c).mp hc
  unfold par
  rcases Nat.mod_two_eq_zero_or_one (c.2 + n) with hm | hm
  · rw [pr_even (by omega) hm]; ring
  · rw [hm]; push_cast; ring

/-- C3. `h(n)` is carried by the offsets of parity opposite to the centre's. -/
theorem h_parity (n : ℕ) : halfR n = sum (fun c => pr c.1 * pr (c.2 + n) * par (c.2 + n)) (cuts n) := by
  have h0 := h_even_offsets n
  have hsplit : sum (fun c => pr c.1 * pr (c.2 + n)) (cuts n)
      = sum (fun c => pr c.1 * pr (c.2 + n) * par (c.2 + n)) (cuts n)
        + sum (fun c => pr c.1 * pr (c.2 + n) * (1 - par (c.2 + n))) (cuts n) := by
    rw [← sum_add]
    apply sum_congr_mem
    intro c _; ring
  unfold halfR; rw [hsplit, h0, Int.add_zero]

/-- moving the centre by one turns the parity class of every offset over -/
theorem par_step_one (e n : ℕ) : par (e + (n + 1)) = 1 - par (e + n) := by
  unfold par
  rcases Nat.mod_two_eq_zero_or_one (e + n) with h | h
  · rw [h, show (e + (n + 1)) % 2 = 1 by omega]; rfl
  · rw [h, show (e + (n + 1)) % 2 = 0 by omega]; rfl

/-- moving the centre by two keeps the parity class of every offset -/
theorem par_step_two (e n : ℕ) : par (e + (n + 2)) = par (e + n) := by
  unfold par; rw [show (e + (n + 2)) % 2 = (e + n) % 2 by omega]

/-! ## C4. THE PART WITHIN -/

/-- two lists of primes with one product have one length (no `List.erase`, which prints choice) -/
theorem primes_length_eq : ∀ (L1 L2 : List ℕ), (∀ p ∈ L1, Nat.Prime p) → (∀ p ∈ L2, Nat.Prime p) →
    L1.prod = L2.prod → L1.length = L2.length
  | [], L2, _, h2, hp => by
      rw [eq_nil_of_prod_eq_one L2 h2 (by rw [← hp, List.prod_nil])]
  | p :: L1, L2, h1, h2, hp => by
      have hpp : Nat.Prime p := h1 p (List.mem_cons_self ..)
      have hdvd : p ∣ L2.prod := by rw [← hp, List.prod_cons]; exact Nat.dvd_mul_right p _
      obtain ⟨s, t, rfl⟩ := List.append_of_mem (mem_of_prime_dvd_prod hpp L2 h2 hdvd)
      have hprod : L1.prod = (s ++ t).prod := by
        rw [List.prod_cons, List.prod_append, List.prod_cons] at hp
        rw [List.prod_append]
        apply Nat.eq_of_mul_eq_mul_left hpp.pos
        rw [hp]; ring
      have hst : ∀ q ∈ s ++ t, Nat.Prime q := by
        intro q hq
        rcases List.mem_append.mp hq with hq | hq
        · exact h2 q (List.mem_append.mpr (Or.inl hq))
        · exact h2 q (List.mem_append.mpr (Or.inr (List.mem_cons_of_mem _ hq)))
      have := primes_length_eq L1 (s ++ t) (fun q hq => h1 q (List.mem_cons_of_mem _ hq)) hst hprod
      rw [List.length_cons, List.length_append, List.length_cons, this, List.length_append]; omega

/-- the length of a number's prime record (`factorListC`, the forward map of `boseEquivC`) -/
def rlen (m : ℕ) : ℕ := (factorListC m).length

/-- C4. THE RECORD'S LENGTH ADDS ON PRODUCTS. -/
theorem rlen_mul {a b : ℕ} (ha : 0 < a) (hb : 0 < b) : rlen (a * b) = rlen a + rlen b := by
  unfold rlen
  rw [← List.length_append]
  apply primes_length_eq
  · exact factorListC_primes _
  · intro p hp
    rcases List.mem_append.mp hp with h | h
    · exact factorListC_primes _ p h
    · exact factorListC_primes _ p h
  · rw [List.prod_append, factorListC_prod (Nat.mul_pos ha hb), factorListC_prod ha,
      factorListC_prod hb]

theorem rlen_one : rlen 1 = 0 := by unfold rlen; rw [factorListC_one]; rfl

theorem rlen_prime {p : ℕ} (hp : Nat.Prime p) : rlen p = 1 := by
  unfold rlen
  have := primes_length_eq (factorListC p) [p] (factorListC_primes p)
    (fun q hq => by rw [List.mem_singleton.mp hq]; exact hp)
    (by rw [factorListC_prod hp.pos, List.prod_singleton])
  rw [this]; rfl

theorem rlen_pos {m : ℕ} (hm : 2 ≤ m) : 1 ≤ rlen m := by
  unfold rlen
  match hL : factorListC m with
  | [] =>
      have := factorListC_prod (n := m) (by omega)
      rw [hL, List.prod_nil] at this; omega
  | _ :: _ => rw [List.length_cons]; omega

theorem prime_of_rlen_one {m : ℕ} (hm : 0 < m) (h : rlen m = 1) : Nat.Prime m := by
  unfold rlen at h
  match hL : factorListC m with
  | [] => rw [hL] at h; exact absurd h (by decide)
  | [q] =>
      have hp := factorListC_primes m q (by rw [hL]; exact List.mem_singleton_self q)
      have hprod := factorListC_prod hm
      rw [hL, List.prod_singleton] at hprod
      rw [← hprod]; exact hp
  | _ :: _ :: _ => rw [hL, List.length_cons, List.length_cons] at h; omega

/-- C4. A cut with both pieces at least `2` is good exactly when the product of its pieces has a
prime record of length two. -/
theorem good_iff_rlen_two {a b : ℕ} (ha : 2 ≤ a) (hb : 2 ≤ b) :
    (Nat.Prime a ∧ Nat.Prime b) ↔ rlen (a * b) = 2 := by
  rw [rlen_mul (by omega) (by omega)]
  constructor
  · rintro ⟨hpa, hpb⟩; rw [rlen_prime hpa, rlen_prime hpb]
  · intro h
    have h1 := rlen_pos ha
    have h2 := rlen_pos hb
    exact ⟨prime_of_rlen_one (by omega) (by omega), prime_of_rlen_one (by omega) (by omega)⟩

/-- C4. `(n + e)·(n − e) + e² = n²`: the part within, written without subtraction -/
theorem within_eq {a e n : ℕ} (hae : a + e = n) : a * (n + e) + e * e = n * n := by
  subst hae; ring

/-- the tick with `s` hops forward and `a` back -/
def tick (s a : ℕ) : RandomWalkPath := List.replicate s true ++ List.replicate a false

theorem forward_tick : ∀ s a : ℕ, Physics.TickBudget.forward (tick s a) = s
  | 0, 0 => rfl
  | 0, a + 1 => by
      have := forward_tick 0 a
      unfold tick at this ⊢
      show 0 + Physics.TickBudget.forward (List.replicate 0 true ++ List.replicate a false) = _
      rw [this]; rfl
  | s + 1, a => by
      have := forward_tick s a
      unfold tick at this ⊢
      show 1 + Physics.TickBudget.forward (List.replicate s true ++ List.replicate a false) = _
      rw [this]; push_cast; ring

theorem back_tick : ∀ s a : ℕ, Physics.TickBudget.back (tick s a) = a
  | 0, 0 => rfl
  | 0, a + 1 => by
      have := back_tick 0 a
      unfold tick at this ⊢
      show 1 + Physics.TickBudget.back (List.replicate 0 true ++ List.replicate a false) = _
      rw [this]; push_cast; ring
  | s + 1, a => by
      have := back_tick s a
      unfold tick at this ⊢
      show 0 + Physics.TickBudget.back (List.replicate s true ++ List.replicate a false) = _
      rw [this]; ring

/-- C4 tied to the tick: the station's `n + e` hops forward and the shadow's `a = n − e` hops back
make a tick of `2n` hops with drift `2e`, and `TickBudget.budget_sq` reads
`(2n)² − (2e)² = 4 · (n + e) · a`: four times the part within. -/
theorem tick_within {a e n : ℕ} (hae : a + e = n) :
    ((tick (n + e) a).length : ℤ) = 2 * n ∧ Physics.TickBudget.drift (tick (n + e) a) = 2 * e ∧
      ((tick (n + e) a).length : ℤ) * (tick (n + e) a).length
        - Physics.TickBudget.drift (tick (n + e) a) * Physics.TickBudget.drift (tick (n + e) a)
        = 4 * (((n + e : ℕ) : ℤ) * a) := by
  have hb := Physics.TickBudget.budget_sq (tick (n + e) a)
  unfold Physics.TickBudget.pairs at hb
  rw [forward_tick, back_tick] at hb
  have hl : ((tick (n + e) a).length : ℤ) = 2 * n := by
    unfold tick; rw [List.length_append, List.length_replicate, List.length_replicate]
    push_cast; rw [← hae]; push_cast; ring
  have hd : Physics.TickBudget.drift (tick (n + e) a) = 2 * e := by
    unfold Physics.TickBudget.drift; rw [forward_tick, back_tick, ← hae]; push_cast; ring
  exact ⟨hl, hd, hb⟩

/-- C4. On a cut `(a, e)` of `n` with the shadow at least `2`, the cut `(n − e, n + e)` of `2n` is
good exactly when the part within, `n² − e²`, has a prime record of length two. -/
theorem good_offset_iff_within {a e n : ℕ} (hae : a + e = n) (ha : 2 ≤ a) :
    (Nat.Prime a ∧ Nat.Prime (n + e)) ↔ rlen (n * n - e * e) = 2 := by
  rw [← within_eq hae, Nat.add_sub_cancel]
  exact good_iff_rlen_two ha (by omega)

/-! ## C5. THE BOOKS ONE BUS AT A TIME -/

/-- C5. When the bus divides the length, it stops at one piece exactly when it stops at the other. -/
theorem bus_lines_up {p a b : ℕ} (h : p ∣ a + b) : p ∣ a ↔ p ∣ b :=
  ⟨fun ha => (Nat.dvd_add_right ha).mp h, fun hb => (Nat.dvd_add_left hb).mp h⟩

/-- C5. When the bus does not divide the length, it never stops at both pieces. -/
theorem bus_never_both {p a b : ℕ} (h : ¬ p ∣ a + b) : ¬ (p ∣ a ∧ p ∣ b) :=
  fun ⟨ha, hb⟩ => h (Nat.dvd_add ha hb)

/-- the bus reading: `1` when bus `p` stops at `k` -/
def dv (p k : ℕ) : ℤ := if k % p = 0 then 1 else 0

theorem dv_cases (p k : ℕ) : (k % p = 0 ∧ dv p k = 1) ∨ (k % p ≠ 0 ∧ dv p k = 0) := by
  unfold dv
  match Nat.decEq (k % p) 0 with
  | isTrue hk => exact Or.inl ⟨hk, ite_yes hk _ _⟩
  | isFalse hk => exact Or.inr ⟨hk, ite_no hk _ _⟩

theorem dv_mul_self (p k : ℕ) : dv p k * dv p k = dv p k := by
  rcases dv_cases p k with ⟨_, h⟩ | ⟨_, h⟩ <;> rw [h] <;> rfl

theorem dv_lines_up {p a b : ℕ} (h : p ∣ a + b) : dv p a = dv p b := by
  have key := bus_lines_up h
  rcases dv_cases p a with ⟨ha, ha'⟩ | ⟨ha, ha'⟩
  · have hb : b % p = 0 := Nat.mod_eq_zero_of_dvd (key.mp (Nat.dvd_of_mod_eq_zero ha))
    rcases dv_cases p b with ⟨_, hb'⟩ | ⟨hb2, _⟩
    · rw [ha', hb']
    · exact absurd hb hb2
  · have hb : b % p ≠ 0 := fun hb => ha (Nat.mod_eq_zero_of_dvd (key.mpr (Nat.dvd_of_mod_eq_zero hb)))
    rcases dv_cases p b with ⟨hb2, _⟩ | ⟨_, hb'⟩
    · exact absurd hb2 hb
    · rw [ha', hb']

theorem dv_never_both {p a b : ℕ} (h : ¬ p ∣ a + b) : dv p a * dv p b = 0 := by
  rcases dv_cases p a with ⟨ha, _⟩ | ⟨_, ha'⟩
  · rcases dv_cases p b with ⟨hb, _⟩ | ⟨_, hb'⟩
    · exact absurd ⟨Nat.dvd_of_mod_eq_zero ha, Nat.dvd_of_mod_eq_zero hb⟩ (bus_never_both h)
    · rw [hb', Int.mul_zero]
  · rw [ha', Int.zero_mul]

/-- C5. THE COUNT OF ONE BUS'S STOPS AMONG THE FIRST PIECES, as a quotient with its remainder
carried: `p · #{cuts of b + 1 with p ∣ a} + (b mod p) = b`. -/
theorem bus_count (p : ℕ) (hp : 0 < p) : ∀ b : ℕ,
    (p : ℤ) * sum (fun c => dv p c.1) (cuts (b + 1)) + ((b % p : ℕ) : ℤ) = b
  | 0 => by
      show (p : ℤ) * 0 + ((0 % p : ℕ) : ℤ) = ((0 : ℕ) : ℤ)
      rw [Nat.zero_mod]; ring
  | b + 1 => by
      have ih := bus_count p hp b
      rw [sum_step_one]
      have hs : sum (fun c => dv p (c.1, c.2 + 1).1) (cuts (b + 1)) = sum (fun c => dv p c.1) (cuts (b + 1)) := rfl
      rw [hs]
      show (p : ℤ) * (sum (fun c => dv p c.1) (cuts (b + 1)) + dv p (b + 1)) + (((b + 1) % p : ℕ) : ℤ) = ((b + 1 : ℕ) : ℤ)
      have hr := Nat.mod_lt b hp
      have hdm := Nat.div_add_mod b p
      rcases Nat.lt_or_ge (b % p + 1) p with hlt | hge
      · have hm : (b + 1) % p = b % p + 1 := by
          have e1 : b + 1 = (b % p + 1) + p * (b / p) := by omega
          rw [e1, Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt hlt]
        have hd : dv p (b + 1) = 0 := by
          rcases dv_cases p (b + 1) with ⟨h0, _⟩ | ⟨_, h1⟩
          · omega
          · exact h1
        rw [hd, hm, Int.add_zero, Nat.cast_add (b % p) 1, Nat.cast_add b 1, ← ih]; ring
      · have hEq : b % p + 1 = p := by omega
        have hm : (b + 1) % p = 0 := by
          have e1 : b + 1 = p * (b / p + 1) := by rw [Nat.mul_add, Nat.mul_one]; omega
          rw [e1]; exact Nat.mul_mod_right _ _
        have hd : dv p (b + 1) = 1 := by
          rcases dv_cases p (b + 1) with ⟨_, h1⟩ | ⟨h0, _⟩
          · exact h1
          · exact absurd hm h0
        have hc : (((b % p + 1 : ℕ)) : ℤ) = (p : ℤ) := congrArg Nat.cast hEq
        rw [Nat.cast_add, Nat.cast_one] at hc
        rw [hd, hm, Nat.cast_zero, Nat.cast_add b 1, Nat.cast_one, ← ih, ← hc]; ring

/-- C5. The same count among the second pieces (the mirror). -/
theorem bus_count_mirror (p m : ℕ) :
    sum (fun c => dv p c.2) (cuts m) = sum (fun c => dv p c.1) (cuts m) :=
  sum_snd_eq_sum_fst (dv p) m

/-- C5. When the bus divides the length, the cuts where it stops at both pieces are the cuts where
it stops at the first. -/
theorem bus_both_of_dvd {p m : ℕ} (h : p ∣ m) :
    sum (fun c => dv p c.1 * dv p c.2) (cuts m) = sum (fun c => dv p c.1) (cuts m) := by
  apply sum_congr_mem
  intro c hc
  have hm := ((mem_cuts m c).mp hc).2.2
  rw [← dv_lines_up (hm ▸ h : p ∣ c.1 + c.2), dv_mul_self]

/-- C5. When the bus does not divide the length, it stops at both pieces of no cut. -/
theorem bus_both_of_not_dvd {p m : ℕ} (h : ¬ p ∣ m) :
    sum (fun c => dv p c.1 * dv p c.2) (cuts m) = 0 := by
  apply sum_zero_mem
  intro c hc
  have hm := ((mem_cuts m c).mp hc).2.2
  exact dv_never_both (hm ▸ h : ¬ p ∣ c.1 + c.2)

/-! ## C6. THE SYMMETRIC STEP -/

/-- the cuts of `n + 2` read from the far end: the two new offsets `n + 1` and `n`, then the cuts
of `n` with the shadow grown by two (here `n = b + 1`) -/
theorem cuts_step_centre (b : ℕ) :
    cuts (b + 3) = (1, b + 2) :: (2, b + 1) :: (cuts (b + 1)).map (fun c => (c.1 + 2, c.2)) := by
  show cutsFrom 1 (b + 2) = (1, b + 2) :: (2, b + 1) :: (cutsFrom 1 b).map (fun c => (c.1 + 2, c.2))
  rw [show cutsFrom 1 (b + 2) = (1, b + 2) :: (2, b + 1) :: cutsFrom (1 + 1 + 1) b from rfl,
    cutsFrom_succ_left b (1 + 1), cutsFrom_succ_left b 1, List.map_map]
  rfl

/-- C6. THE SYMMETRIC STEP. Moving the centre by two at a fixed offset grows shadow and station by
two: `h(n + 2) = h(n) + σ(n) + pr(2n + 2)`, with the carried term
`σ(n) = Σ_{(a,e) ∈ cuts n} (pr(a + 2)·pr(n + e + 2) − pr(a)·pr(n + e))`. Here `n = b + 1`. -/
theorem h_step_two (b : ℕ) :
    halfR (b + 3) = halfR (b + 1)
      + sum (fun c => pr (c.1 + 2) * pr (c.2 + (b + 1) + 2) - pr c.1 * pr (c.2 + (b + 1))) (cuts (b + 1))
      + pr (2 * b + 4) := by
  unfold halfR
  rw [cuts_step_centre]
  show pr 1 * pr (b + 2 + (b + 3)) + (pr 2 * pr (b + 1 + (b + 3))
      + sum (fun c => pr c.1 * pr (c.2 + (b + 3))) ((cuts (b + 1)).map (fun c => (c.1 + 2, c.2)))) = _
  rw [sum_map, sum_sub, pr_one, pr_two, show b + 1 + (b + 3) = 2 * b + 4 by omega]
  have hs : sum (fun y => pr (y.1 + 2) * pr (y.2 + (b + 3))) (cuts (b + 1))
      = sum (fun c => pr (c.1 + 2) * pr (c.2 + (b + 1) + 2)) (cuts (b + 1)) :=
    sum_congr_mem _ _ _ (fun c _ => by rw [show c.2 + (b + 3) = c.2 + (b + 1) + 2 by omega])
  rw [hs]; ring

/-- the even station `2n + 2` is never prime, so the step carries only `σ` -/
theorem pr_step_station (b : ℕ) : pr (2 * b + 4) = 0 := pr_even (by omega) (by omega)

/-- the carried term of one offset, split into the station's change and the shadow's change -/
theorem step_term_split (x y u v : ℤ) : x * u - y * v = x * (u - v) + (x - y) * v := by ring

/-! ## Part D -/

/-- D1. On one bus's line: a prime bus `p` stops at exactly one prime first piece, `p` itself,
among the cuts of `b + 1` once `p ≤ b`; the count is `1` when `p ≤ b` and `0` otherwise. -/
theorem bus_own_prime_count {p : ℕ} (hp : Nat.Prime p) : ∀ b : ℕ,
    sum (fun c => dv p c.1 * pr c.1) (cuts (b + 1)) = if p ≤ b then 1 else 0
  | 0 => by
      have : ¬ p ≤ 0 := by have := hp.two_le; omega
      rw [ite_no this]; rfl
  | b + 1 => by
      have ih := bus_own_prime_count hp b
      rw [sum_step_one]
      show sum (fun c => dv p c.1 * pr c.1) (cuts (b + 1)) + dv p (b + 1) * pr (b + 1) = _
      rw [ih]
      rcases Nat.lt_or_ge (b + 1) p with hlt | hge
      · have h1 : ¬ p ≤ b := by omega
        have h2 : ¬ p ≤ b + 1 := by omega
        rw [ite_no h1, ite_no h2]
        rcases dv_cases p (b + 1) with ⟨h0, _⟩ | ⟨_, h3⟩
        · exact absurd (Nat.le_of_dvd (by omega) (Nat.dvd_of_mod_eq_zero h0)) (by omega)
        · rw [h3]; ring
      · rw [ite_yes hge]
        rcases Nat.lt_or_ge p (b + 1) with hlt2 | hge2
        · have h1 : p ≤ b := by omega
          rw [ite_yes h1]
          rcases dv_cases p (b + 1) with ⟨h0, h3⟩ | ⟨_, h3⟩
          · rcases pr_cases (b + 1) with h4 | h4
            · rw [h4]; ring
            · have hq := (pr_eq_one_iff _).mp h4
              rcases hq.eq_one_or_self_of_dvd p (Nat.dvd_of_mod_eq_zero h0) with h5 | h5
              · exact absurd h5 (by have := hp.two_le; omega)
              · omega
          · rw [h3]; ring
        · have hpe : p = b + 1 := by omega
          have h1 : ¬ p ≤ b := by omega
          rw [ite_no h1]
          have hd : dv p (b + 1) = 1 := by
            rcases dv_cases p (b + 1) with ⟨_, h3⟩ | ⟨h0, _⟩
            · exact h3
            · exact absurd (by rw [← hpe]; exact Nat.mod_self p) h0
          rw [hd, ← hpe, (pr_eq_one_iff p).mpr hp]; ring

/-- D1. THE NEITHER-PRIME CUTS ON ONE BUS'S LINE, when the bus divides the length: the cuts
with `p ∣ a` (hence `p ∣ b`) where neither piece is prime are the bus's stops, less the two
cuts with a prime piece (each piece's prime is `p` itself), plus the cut `(p, p)` counted in both. -/
theorem bus_line_neither {p m : ℕ} (hpm : p ∣ m) :
    sum (fun c => dv p c.1 * d c) (cuts m)
      = sum (fun c => dv p c.1) (cuts m) - 2 * sum (fun c => dv p c.1 * pr c.1) (cuts m)
        + sum (fun c => dv p c.1 * (f c * g c)) (cuts m) := by
  have hmir : sum (fun c => dv p c.1 * pr c.2) (cuts m) = sum (fun c => dv p c.1 * pr c.1) (cuts m) := by
    have h1 : sum (fun c => dv p c.1 * pr c.2) (cuts m) = sum (fun c => dv p c.2 * pr c.2) (cuts m) := by
      apply sum_congr_mem
      intro c hc
      have hm := ((mem_cuts m c).mp hc).2.2
      rw [dv_lines_up (hm ▸ hpm : p ∣ c.1 + c.2)]
    rw [h1]; exact sum_snd_eq_sum_fst (fun k => dv p k * pr k) m
  have hexp : sum (fun c => dv p c.1 * d c) (cuts m)
      = sum (fun c => dv p c.1) (cuts m) - sum (fun c => dv p c.1 * pr c.1) (cuts m)
        - sum (fun c => dv p c.1 * pr c.2) (cuts m) + sum (fun c => dv p c.1 * (f c * g c)) (cuts m) := by
    rw [← sum_sub, ← sum_sub, ← sum_add]
    apply sum_congr_mem
    intro c _; unfold d f g; ring
  rw [hexp, hmir]; ring

/-- D1. THE 2-BUS LEVEL, exact: on the cuts of `2n` (`n = k + 3`) the neither-prime cuts with
both pieces even number `n − 3`. -/
theorem two_bus_neither (k : ℕ) : sum (fun c => dv 2 c.1 * d c) (cuts (2 * k + 6)) = k := by
  have hl := bus_line_neither (p := 2) (m := 2 * k + 6) ⟨k + 3, by ring⟩
  have hA := bus_count 2 (by decide) (2 * k + 5)
  have hP := bus_own_prime_count ((pr_eq_one_iff 2).mp rfl) (2 * k + 5)
  rw [show 2 * k + 5 + 1 = 2 * k + 6 from rfl] at hA hP
  rw [show (2 * k + 5) % 2 = 1 by omega, ite_yes (by omega)] at *
  have hG : sum (fun c => dv 2 c.1 * (f c * g c)) (cuts (2 * k + 6)) = 0 := by
    apply sum_zero_mem
    intro c hc
    obtain ⟨h1, h2, h3⟩ := (mem_cuts _ c).mp hc
    rcases dv_cases 2 c.1 with ⟨he, hd⟩ | ⟨_, hd⟩
    · rw [hd]; unfold f g
      rcases Nat.lt_or_ge c.1 3 with hlt | hge
      · rw [pr_even (k := c.2) (by omega) (by omega)]; ring
      · rw [pr_even (k := c.1) hge he]; ring
    · rw [hd]; ring
  rw [hl, hG, hP]
  push_cast at hA
  omega

/-- D2. THE STEP OF THE WHOLE ROTATION BY TWO CENTRES: `r(2n + 4) = r(2n) + (pr(n + 2)² − pr(n)²)
+ 2·σ(n)`, with `σ` the carried term of `h_step_two` (here `n = b + 1`). -/
theorem r_step_centre (b : ℕ) :
    r (2 * (b + 3)) = r (2 * (b + 1)) + (pr (b + 3) * pr (b + 3) - pr (b + 1) * pr (b + 1))
      + 2 * sum (fun c => pr (c.1 + 2) * pr (c.2 + (b + 1) + 2) - pr c.1 * pr (c.2 + (b + 1))) (cuts (b + 1)) := by
  rw [show 2 * (b + 3) = 2 * ((b + 2) + 1) from rfl, r_centre (b + 2), r_centre b,
    show b + 2 + 1 = b + 3 from rfl, h_step_two, pr_step_station]
  ring

/-- D3. The record lengths of the first pieces of the cuts of `b + 1` add to the record length of
`b!` (the row's product). -/
theorem rlen_row : ∀ b : ℕ, sum (fun c => (rlen c.1 : ℤ)) (cuts (b + 1)) = (rlen (Nat.factorial b) : ℤ)
  | 0 => by show (0 : ℤ) = (rlen 1 : ℤ); rw [rlen_one]; rfl
  | b + 1 => by
      rw [sum_step_one]
      show sum (fun c => (rlen c.1 : ℤ)) (cuts (b + 1)) + (rlen (b + 1) : ℤ) = _
      rw [rlen_row b, Nat.factorial_succ, rlen_mul (by omega) (Nat.factorial_pos b)]
      push_cast; ring

/-- D3. THE TOTAL OF THE PARTS WITHIN. Over the offsets of `2n` with the shadow below the centre,
the record lengths of the parts within `a · (n + e) = n² − e²`, plus the centre's `rlen n`, add to
the record length of `(2n − 1)!`. Here `n = k + 1`. -/
theorem within_record_total (k : ℕ) :
    sum (fun c => (rlen (c.1 * (c.2 + (k + 1))) : ℤ)) (cuts (k + 1)) + (rlen (k + 1) : ℤ)
      = (rlen (Nat.factorial (2 * k + 1)) : ℤ) := by
  have hrow := rlen_row (2 * k + 1)
  rw [show 2 * k + 1 + 1 = 2 * (k + 1) by omega, centre_split, sum_append] at hrow
  rw [← hrow]
  show _ = _ + ((rlen (k + 1) : ℤ) + _)
  rw [sum_reverse, sum_map]
  unfold half; rw [sum_map]
  have hsplit : sum (fun c => (rlen (c.1 * (c.2 + (k + 1))) : ℤ)) (cuts (k + 1))
      = sum (fun c => (rlen c.1 : ℤ)) (cuts (k + 1)) + sum (fun c => (rlen (c.2 + (k + 1)) : ℤ)) (cuts (k + 1)) := by
    rw [← sum_add]
    apply sum_congr_mem
    intro c hc
    have := (mem_cuts _ c).mp hc
    rw [rlen_mul (by omega) (by omega)]; push_cast; rfl
  rw [hsplit]
  show _ = sum (fun c => (rlen c.1 : ℤ)) (cuts (k + 1)) + ((rlen (k + 1) : ℤ)
    + sum (fun c => (rlen c.2 : ℤ)) ((cuts (k + 1)).map (fun c => (c.1, c.2 + (k + 1)))))
  rw [sum_map]; ring

end TicketMirror
end InformationTheory
