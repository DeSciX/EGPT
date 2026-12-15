-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.RH.OwnPrimes
public import LongWay.Source.Source
public import LongWay.Source.Order
public import InformationTheory.EntropyNumber.ContinuumHypothesis

/-!
# The price of a count

The price of a count is its logarithm, and the logarithm of a level-0 number is a level-1 object
(`EntropyReal`, which is `Nat_L 1`): the crossing from one level of the hierarchy to the next,
stated on the count. The structure `ConstructibleLog` and `LogRatio` are not changed; the
count's statements are carried across the bijections on the books.

1. **The price** (`EntropyNat.price : PosEntropyNat → ConstructibleLog`) and **the crossing**
   (`EntropyNat.priceEquiv : PosEntropyNat ≃ ConstructibleLog`): one price, one count. The
   price's level-1 value is `logb_C` at the count's length (`price_val`).
2. **The price adds over masses** (`price_masses`): `k` equal masses of `b` are priced at
   `log_add (price k) (price b)`; one unit is priced at the zero of `log_add` (`price_unit`).
3. **The price over the count's own record** (`price_ownRecord`): the `log_add` fold of the
   prices of the atoms of `ownRecord m`, from `lfta_own`.
4. **One price, one count, at every rate** (`count_unique_up_to_rate`): two costs on counts that
   add on masses and never fall agree cross-multiplied, `c m * d two = d m * c two`, from
   `RotaWhole.unique_up_to_rate` carried across the crossing.
5. **The type test** (`posEntropyNat_constructible`, `constructibleLog_constructible`,
   `entropyReal_constructible`): through the count's own extra unit and the crossing.

No definition here uses fuel, a clock, a sieve, a search, a remainder or a division.
-/

@[expose] public section

set_option linter.style.longLine false
set_option linter.style.header false
set_option linter.unusedVariables false

namespace InformationTheory

namespace EntropyNat

open EntropyOrder

/-! ### (B1) The price of a count, and the crossing -/

/-- **THE PRICE OF A COUNT**: the logarithm read at the count's own length. -/
def price (m : PosEntropyNat) : ConstructibleLog := logEquivPNat.symm ⟨toNat m.1, m.2⟩

/-- the price's level-1 value is the logarithm of the count's length, an `EntropyReal` -/
theorem price_val (m : PosEntropyNat) : (price m).val = logb_C (toNat m.1) := rfl

/-- **THE CROSSING: ONE PRICE, ONE COUNT.** Forward, the price; back, the count of the price's
source units. -/
def priceEquiv : PosEntropyNat ≃ ConstructibleLog where
  toFun := price
  invFun a := ⟨ofNat a.src.val, by rw [ofNat_toNat]; exact a.src.pos⟩
  left_inv m := Subtype.ext (toNat_ofNat m.1)
  right_inv a := log_ext (PNat.eq (ofNat_toNat a.src.val))

theorem priceEquiv_apply (m : PosEntropyNat) : priceEquiv m = price m := rfl

/-! ### (B2) The price adds over masses -/

/-- `k` equal masses of `b`, for positive counts `k` and `b`. -/
def posMasses (k b : PosEntropyNat) : PosEntropyNat :=
  ⟨masses k.1 b.1, by rw [toNat_masses]; exact Nat.mul_pos k.2 b.2⟩

/-- one unit, a positive count -/
def oneUnit : PosEntropyNat := ⟨ofNat 1, by rw [ofNat_toNat]; exact Nat.one_pos⟩

/-- two units, a positive count -/
def twoUnits : PosEntropyNat := ⟨ofNat 2, by rw [ofNat_toNat]; exact Nat.two_pos⟩

/-- **THE PRICE ADDS OVER MASSES.** -/
theorem price_masses (k b : PosEntropyNat) :
    price (posMasses k b) = log_add (price k) (price b) :=
  log_ext (PNat.eq ((toNat_masses k.1 b.1).trans (PNat.mul_coe (price k).src (price b).src).symm))

/-- **ONE UNIT IS PRICED AT THE ZERO OF `log_add`.** -/
theorem price_unit : price oneUnit = logOne :=
  log_ext (PNat.eq (ofNat_toNat 1))

/-! ### (B3) The price over the count's own record -/

/-- an atom of the source has at least one unit -/
theorem atom_pos {a : EntropyNat} (h : Atom a) : 0 < toNat a := Nat.lt_of_lt_of_le Nat.two_pos h.1

/-- the `log_add` fold of `primesToPNat` over the lengths of positive counts is the fold of
their prices -/
theorem log_add_list_lengths : ∀ (L : List EntropyNat) (h : ∀ a ∈ L, 0 < toNat a),
    log_add_list (primesToPNat (L.map toNat)) =
      (L.pmap (fun a ha => price ⟨a, ha⟩) h).foldr log_add logOne
  | [], _ => rfl
  | a :: L, h => by
    have ha : 0 < toNat a := h a List.mem_cons_self
    have hstep : primesToPNat (toNat a :: L.map toNat) = Nat.toPNat (toNat a) ha ::
        primesToPNat (L.map toNat) :=
      List.filterMap_cons_some (dite_eq_left ha)
    rw [List.map_cons, hstep, List.pmap_cons, List.foldr_cons]
    show log_add (logEquivPNat.invFun (Nat.toPNat (toNat a) ha)) _ = _
    rw [log_add_list_lengths L (fun x hx => h x (List.mem_cons_of_mem _ hx))]
    rfl

/-- **THE PRICE OF A COUNT IS THE FOLD OF THE PRICES OVER ITS OWN RECORD** (from `lfta_own`). -/
theorem price_ownRecord (m : PosEntropyNat) :
    price m = ((ownRecord m.1).pmap (fun a ha => price ⟨a, ha⟩)
      (fun a ha => atom_pos (ownRecord_atoms m.1 a ha))).foldr log_add logOne := by
  rw [← log_add_list_lengths]
  exact lfta_own m

/-! ### (B4) One price, one count, at every rate -/

/-- **ONE PRICE, ONE COUNT, AT EVERY RATE.** Two costs on counts that add on masses and never
fall agree cross-multiplied at the rate of two units: nothing divided, no limit. Carried from
`RotaWhole.unique_up_to_rate` across the crossing. -/
theorem count_unique_up_to_rate {R : Type} [CommRing R] [LinearOrder R] [IsStrictOrderedRing R]
    [Archimedean R] (c d : PosEntropyNat → R)
    (addc : ∀ k b, c (posMasses k b) = c k + c b)
    (monoc : ∀ a b : PosEntropyNat, toNat a.1 ≤ toNat b.1 → c a ≤ c b)
    (addd : ∀ k b, d (posMasses k b) = d k + d b)
    (mono_d : ∀ a b : PosEntropyNat, toNat a.1 ≤ toNat b.1 → d a ≤ d b)
    (hc2 : 0 < c twoUnits) (hd2 : 0 < d twoUnits) (m : PosEntropyNat) :
    c m * d twoUnits = d m * c twoUnits := by
  let e := priceEquiv.trans logEquivPNat
  have he : ∀ x y : PosEntropyNat, e (posMasses x y) = e x * e y := fun x y =>
    congrArg ConstructibleLog.src (price_masses x y)
  have hsymm : ∀ a b : ℕ+, e.symm (a * b) = posMasses (e.symm a) (e.symm b) := fun a b => by
    apply e.injective
    rw [Equiv.apply_symm_apply, he, Equiv.apply_symm_apply, Equiv.apply_symm_apply]
  have hle : ∀ a b : ℕ+, a ≤ b → toNat (e.symm a).1 ≤ toNat (e.symm b).1 := fun a b h => by
    show toNat (ofNat (a : ℕ)) ≤ toNat (ofNat (b : ℕ))
    rw [ofNat_toNat, ofNat_toNat]
    exact (PNat.coe_le_coe a b).2 h
  have h2 : e.symm 2 = twoUnits := rfl
  have key := RotaWhole.unique_up_to_rate (fun p => c (e.symm p)) (fun p => d (e.symm p))
    (fun a b => by rw [hsymm, addc]) (fun a b h => monoc _ _ (hle a b h))
    (fun a b => by rw [hsymm, addd]) (fun a b h => mono_d _ _ (hle a b h))
    (by rw [h2]; exact hc2) (by rw [h2]; exact hd2) (e m)
  simp only [Equiv.symm_apply_apply, h2] at key
  exact key

/-! ### (B5) The type test -/

/-- **ONE MORE UNIT**: every count, with one unit more, is a positive count; back, the unit is
taken off. -/
def oneMoreUnit : EntropyNat ≃ PosEntropyNat where
  toFun n := ⟨⟨true :: n.1, fun x hx => by
      rcases List.mem_cons.1 hx with h | h
      · exact h
      · exact n.2 x h⟩, Nat.succ_pos _⟩
  invFun m := ⟨m.1.1.tail, fun x hx => m.1.2 x (List.mem_of_mem_tail hx)⟩
  left_inv n := rfl
  right_inv m := by
    obtain ⟨⟨L, hL⟩, hm⟩ := m
    cases L with
    | nil => exact absurd hm (Nat.lt_irrefl 0)
    | cons x L =>
      have hx : x = true := hL x List.mem_cons_self
      subst hx
      rfl

/-- **THE SOURCE OF THE COUNTS** of budget `2^t`: at place `n` it gives the count of `n` units with
one unit more, every positive count once. As an instance of `IIDParticleSource` it carries the
covariance computed from its budget (`IIDParticleSource.covariance`); each of its counts presents
its own primes (`givesItsOwnPrimes`). -/
instance countSource (t : ℕ) : IIDParticleSource PosEntropyNat t where
  stream n := oneMoreUnit (entropyNatEquivNat.symm n)

/-- **THE POSITIVE COUNTS ARE CONSTRUCTIBLE**: the base, one unit more. -/
theorem posEntropyNat_constructible : TypeTheoryConstructible PosEntropyNat :=
  TypeTheoryConstructible.equiv TypeTheoryConstructible.base oneMoreUnit

/-- **THE PRICES ARE CONSTRUCTIBLE**: the positive counts, across the crossing. -/
theorem constructibleLog_constructible : TypeTheoryConstructible ConstructibleLog :=
  TypeTheoryConstructible.equiv posEntropyNat_constructible priceEquiv

/-- **THE PRICE'S VALUE LIVES ONE LEVEL UP**: `EntropyReal` is one `powerset` above the base. -/
theorem entropyReal_constructible : TypeTheoryConstructible EntropyReal :=
  TypeTheoryConstructible.powerset TypeTheoryConstructible.base

end EntropyNat

end InformationTheory
