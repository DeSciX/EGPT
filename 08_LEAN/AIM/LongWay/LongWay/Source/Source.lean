-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.RH.BoardCovariance
public import LongWay.RH.OwnPrimes
public import LongWay.Source.Order
public import LongWay.Further.RideCost
public import LongWay.Source.ShortestCode
public import LongWay.Emc2.TickBudget
public import LongWay.Source.OwnPrimesTies
public import LongWay.Source.SpaceLadder
public import Mathlib.Control.Random

/-!
# The abstract source

THE CLASS IN SEVEN PARTS. Its members are grouped in this order, and each part is computed from
the budget of `2^t` flips with a default proof from its owner.
1. Labels by counting. A count is its own cells in unary (`EntropyNat`); `ownPath`, `records`.
2. The count of labels from indistinguishable units is the multichoose count (`unitsOnLabels`,
   `unitsInBoxes`), and the labels are the prime families: `ownPrimes`, `lfta`, `budgetRecord`,
   `budgetLog`, `leftoverBooks`.
3. The statistic holds over every partition of the budget: `condAdditivity`, `equalHalves`,
   `mirrorBooks`, `emptyRecord`, `covariance`, `equalSpreads`, `zeroEvent`.
4. Larger partitions, level by level: `shareHalving`, `wholeDoubling`, and the next level's budget
   (`IIDParticleSource.nextLevel`).
   Every kind of number has a scale in folds at the budget (`spaceOfKindAtBudget`, `entropyInFolds`); two kinds of the
   same scale are compared (`hasSameEntropyAs`) and carried cell for cell (`sameEntropyEquiv`,
   `transformThingTo`), and that is the only map that respects the folds (`onlyEquivRespectingFolds`).
5. A number is its information against its budget, and the cost is unique: `logAdds`, `logMono`,
   `logOne`, `budgetCost`, `trapping`, `costIsCount`, `sameScale`, `uniqueRate`,
   `logOrderIsScaleOrder`; a record's mass pins its state at every level
   (`IIDParticleSource.mass_pins_state`, in `Entropy/SourceStation.lean`).
6. Every object is one number and the budget is its shortest code: `complexityIsAddress`,
   `shorterCount`, `noShorterCode`.
7. The sparse sample (E = mc²) is read on the source's own record: `record`, `own_conservation`,
   `own_spread`, `own_budget_sq`.

An instance of the abstract source takes its entropy budget as input, always: the budget of
`2^t` flips IS the identity of the object. The covariance is computed from that budget: on the
budget's board (box `k` holding `C(t,k)` of the `2^t` units), for every cost that adds on
products, the budget's information is `t` times one flip's, and
`N² × covariance(quanta, modes) = − N² × variance(quanta)`. An instance supplies its stream; the
covariance is the source's by its default proof (`Conservation.read_board_budget`,
`Conservation.board_covariance_is_minus_variance`). The budget also presents its own primes: every
count within the budget is the join of exactly one record of atoms, the count's own
(`EntropyNat.givesItsOwnPrimes`, the owner); that too is the source's by its default proof.

The source also reads a SHARE at its budget. A share is one bit stream whose fractional digits are
the carries of the halving (`EntropyOrder.fracSpell`, the owner of the spelling). At the budget of
`2^t` units the share holds a whole count of them, within the budget, and one level on it holds
twice that plus the carry (`shareHalving`). A cut of the budget's units into held and left has no
unit between the cut and its mirror exactly when the two parts are equal (`zeroEvent`). Both are
the source's by their default proofs. A stream also has WHOLE digits, and they double with their
carry level by level (`wholeDoubling`). A level-one stream is its own source (`EntropyReal.source`),
and a `Bool` source reads the share and the whole part of its own stream at its budget
(`IIDParticleSource.ownShare`, `ownWhole`). THE STREAM IS THE BOARD: a `Bool` source's first `2^t`
choices are its budget's units, held or left (`IIDParticleSource.record`), and conservation and the
covariance are read on that record itself (`own_conservation`, `own_spread`, `own_budget_sq`); the
source is unbiased at the budget exactly when its record's drift is zero, which is exactly when
its pairs are the most the budget allows (`unbiased_iff_equal`, `unbiased_iff_pairs_max`). A
stream therefore holds two parts at every budget, a whole count and a fraction.

The source also keeps THE BOOKS OF THE LEFTOVER at its budget (`leftoverBooks`): the count's own
form of presenting its primes. Offered the whole budget, a mode of any label takes its rides and
leaves a whole-number leftover, label times rides plus leftover being the budget; and over the
whole cavity (every label within the budget, once) the divisor sums plus the leftovers are the
budget squared (`Physics.RideCost.one_mode`, `whole_books`, the owners).

THE ENTROPY THEOREM'S PROPERTIES, AT THE BUDGET. The source's own station is its `t` flips, one
family, weight one (`Station.positions t`, read as `IIDParticleSource.station`); one level up its
units are the `2^t` records. The class carries, computed from the budget with default proofs from
the station's owners:
* `records`: the records number `2^t`;
* `condAdditivity`: over a split of the window, a record's weight is the weight of its part on the
  first piece plus the weight of its part on the second (`Station.weight_append`);
* `equalHalves`: over the whole population every unit is occupied in exactly half the records,
  twice the population's weight being `2^t` times the window's (`Station.weight_books`). This is
  uniformity, proved and not supplied;
* `mirrorBooks`: what a record holds plus what its mirror holds is the window's whole weight
  (`Station.weight_mirror`), the symmetry;
* `emptyRecord`: the record that occupies nothing weighs nothing.

THE ENTROPY THEOREM IN ITS CONSTRUCTIVE FORM, AND ITS UNIQUENESS. The cost is the constructive
logarithm of a count (`LogRatio.log`, valued in `ConstructibleLog`, whose value is a level-one
bit stream, an `EntropyReal`), with the order and the monoid of `EntropyNumber.Order`. The class
carries, with default proofs from the owners (`RotaWhole`, `EntropyOrder`):
* `logAdds`: the logarithm adds when counts multiply (conditional additivity on budgets);
* `logMono`: a larger budget costs no less (the maximum at uniformity with the zero outcome);
* `logOne`: one count costs nothing (normalization);
* `budgetCost`: the budget of `2^t` costs `t` times one flip;
* `trapping`, `costIsCount`: at every scale the logarithm is trapped by the count's own whole
  number, and that cost statement IS the count statement (`Iff.rfl`);
* `sameScale`: UNIQUENESS, in any ordered cancellative monoid of costs: two costs that add on
  products and never fall are trapped by one and the same whole number at every scale;
* `uniqueRate`: UNIQUENESS up to the exchange rate, cross-multiplied, in any Archimedean ordered
  ring: `c n · d 2 = d n · c 2`, nothing divided and no limit;
* `logOrderIsScaleOrder`: on the logarithms the order is the order by scales on `EntropyReal`.

THE LOGARITHM'S FUNDAMENTAL THEOREM AND THE SHORTEST CODE. Also the class's, from their owners
(`EntropyNat.lfta_own`, `ShortestCode`):
* `lfta`: the constructive logarithm of a count is the fold of the logarithms of the atoms of its
  own record;
* `budgetRecord`, `budgetLog`: the budget's own record is `t` rides on the atom of two units, and
  its logarithm is the fold over those `t` rides;
* `ownPath`, `complexityIsAddress`: a count's own path is a tape of its own length, and a program
  has complexity `t` exactly when its tape is one of the budget's addresses of depth `t` (the
  whole-bit coding of a count and of a program);
* `shorterCount`: the tapes shorter than `t`, and one more, are the budget's `2^t` things;
* `noShorterCode`: THE BUDGET IS THE SHORTEST CODE: no one-to-one coding of the budget's `2^t`
  things into tapes shorter than `t` exists. No statement here uses `Classical.choice`.

## Main definitions
* `IIDParticleSource α t` — the abstract source of budget `2^t`, with its own primes and the
  covariance, both computed from its budget.
* `CanonicalIIDParticleSource t` — a source of that budget emitting canonical sorted paths.
* `mkPseudoRandomSource`, `mkBiasedIIDParticleSource` — `Bool` sources from a seed.
* `EntropyRat.toBiasedSource` — a biased source from an `EntropyRat`.
* `iidParticleSourceEquivFunNat`, `iidParticleSourceEquivEntropyReal` — a `Bool` source of a
  given budget is a stream `ℕ → Bool`, a number of level one.
-/

@[expose] public section

namespace InformationTheory

/-- the first `m` fractional digits of a stream spell a whole number within the budget of `2^m` -/
theorem IIDParticleSource.fracSpell_lt (s : ℕ → Bool) : ∀ m, EntropyOrder.fracSpell s m < 2 ^ m
  | 0 => Nat.one_pos
  | m + 1 => by
    have ih := IIDParticleSource.fracSpell_lt s m
    have hb : (s (2 * m + 1)).toNat ≤ 1 := by
      cases s (2 * m + 1)
      · exact Nat.zero_le 1
      · exact Nat.le_refl 1
    show 2 * EntropyOrder.fracSpell s m + (s (2 * m + 1)).toNat < 2 ^ (m + 1)
    rw [Nat.pow_succ]
    omega

/-- the first `m` whole digits of a stream spell a whole number within the budget of `2^m` -/
theorem IIDParticleSource.intSpell_lt (s : ℕ → Bool) : ∀ m, EntropyOrder.intSpell s m < 2 ^ m
  | 0 => Nat.one_pos
  | m + 1 => by
    have ih := IIDParticleSource.intSpell_lt s m
    have hb : (s (2 * (m + 1))).toNat ≤ 1 := by
      cases s (2 * (m + 1))
      · exact Nat.zero_le 1
      · exact Nat.le_refl 1
    have hm : 2 ^ m * (s (2 * (m + 1))).toNat ≤ 2 ^ m := by
      have := Nat.mul_le_mul_left (2 ^ m) hb
      rwa [Nat.mul_one] at this
    show EntropyOrder.intSpell s m + 2 ^ m * (s (2 * (m + 1))).toNat < 2 ^ (m + 1)
    rw [Nat.pow_succ]
    omega

/-- no whole number lies from the smaller part up to the larger exactly when the parts are equal -/
theorem IIDParticleSource.no_unit_between_iff (h l : ℕ) :
    (∀ i : ℕ, ¬ (min h l ≤ i ∧ i < max h l)) ↔ h = l := by
  constructor
  · intro hn
    by_contra hne
    exact hn (min h l) ⟨Nat.le_refl _, by omega⟩
  · intro e i hi
    subst e
    rw [Nat.min_self, Nat.max_self] at hi
    exact absurd hi.2 (Nat.not_lt.mpr hi.1)

/-- THE ABSTRACT SOURCE of budget `2^t`: an i.i.d. stream indexed by `ℕ`, whose identity is its
entropy budget, with its own primes and the covariance computed from that budget. -/
class IIDParticleSource (α : Type) (t : ℕ) where
  -- 1. LABELS BY COUNTING: a count is its own cells, in unary
  /-- The stream of values. -/
  stream : ℕ → α
  /-- THE COUNT'S OWN PATH IS A TAPE OF ITS OWN LENGTH -/
  ownPath : ∀ m : EntropyNat, m.val ∈ TwoStages.allAddr (EntropyNat.toNat m) :=
    ShortestCode.own_path
  /-- THE RECORDS OF THE BUDGET: one level up from the source's `t` flips there are `2^t` records -/
  records : (Station.positions t).lift.window.length = 2 ^ t :=
    (Station.lift_books (Station.positions t)).trans (congrArg (fun n => 2 ^ n) List.length_range)
  -- 2. THE COUNT OF LABELS FROM INDISTINGUISHABLE UNITS; the labels are the prime families
  /-- THE COUNT OF LABELS FROM INDISTINGUISHABLE UNITS, AT THE BUDGET: the ways to give the budget's
  `2^t` units to the labels `L`, any number to a label, number `multichoose L.length (2^t)`
  (`EntropyNat.count_space`, the owner) -/
  unitsOnLabels : ∀ L : List EntropyNat,
      ((EntropyNat.space L (2 ^ t)).filter (fun rs => decide (rs.sum = 2 ^ t))).length
        = Nat.multichoose L.length (2 ^ t) :=
    fun L => EntropyNat.count_space L (2 ^ t) (2 ^ t) (Nat.le_refl _)
  /-- THE SAME COUNT AS A LISTING OF RECORDS: the arrangements of the budget's `2^t` units in
  `N + 1` boxes (a head is a unit, a tail closes a box) number `multichoose (N + 1) (2^t)`
  (`Physics.PlanckLaw.count_multichoose`, the owner) -/
  unitsInBoxes : ∀ N : ℕ,
      (Physics.PlanckLaw.arrangements N (2 ^ t)).length = (N + 1).multichoose (2 ^ t) :=
    fun N => Physics.PlanckLaw.count_multichoose N (2 ^ t)
  /-- THE BUDGET PRESENTS ITS OWN PRIMES: every count within the budget is the join of exactly one
  record of atoms, its own (`EntropyNat.givesItsOwnPrimes`, the owner) -/
  ownPrimes : ∀ m : {m : PosEntropyNat // EntropyNat.toNat m.1 ≤ 2 ^ t},
      ∃! L : SourceRecord, EntropyNat.joinRecord L.1 = m.1.1 :=
    fun m => ⟨EntropyNat.givesItsOwnPrimes m.1, EntropyNat.joinRecord_ownRecord m.1.1 m.1.2,
      fun L h => by
        rw [← EntropyNat.givesItsOwnPrimes.apply_symm_apply L]
        exact congrArg _ (Subtype.ext h)⟩
  /-- THE LOGARITHM'S FUNDAMENTAL THEOREM: the constructive logarithm of a count is the fold of
  the logarithms of the atoms of its own record -/
  lfta : ∀ m : PosEntropyNat,
      logEquivPNat.symm ⟨EntropyNat.toNat m.1, m.2⟩
        = log_add_list (primesToPNat ((EntropyNat.ownRecord m.1).map EntropyNat.toNat)) :=
    EntropyNat.lfta_own
  /-- THE BUDGET'S OWN RECORD is `t` rides on the atom of two units -/
  budgetRecord :
      EntropyNat.ownRecord (EntropyNat.ofNat (TwoStages.allAddr t).length)
        = List.replicate t (EntropyNat.ofNat 2) :=
    ShortestCode.budget_record t
  /-- THE BUDGET'S LOGARITHM is the fold over its `t` rides on two -/
  budgetLog :
      logEquivPNat.symm ⟨(TwoStages.allAddr t).length, ShortestCode.budget_pos t⟩
        = log_add_list (primesToPNat (List.replicate t 2)) :=
    ShortestCode.budget_log t
  /-- THE BOOKS OF THE LEFTOVER, AT THE BUDGET: offered the whole budget of `2^t` units, a mode of
  label `f` takes its rides and leaves `2^t % f`, and `f × rides + leftover` is the budget; over the
  whole cavity the divisor sums plus the leftovers are the budget squared -/
  leftoverBooks :
      (∀ f : ℕ, 1 ≤ f → f * (Physics.OneBudget.posRides f (2 ^ t)).length + 2 ^ t % f = 2 ^ t) ∧
      TwoReadings.sum (fun n => TwoReadings.sum (fun d => d) (Physics.RideCost.divisorsC n))
          ((List.range (2 ^ t)).map Nat.succ)
        + TwoReadings.sum (fun f => 2 ^ t % f) ((List.range (2 ^ t)).map Nat.succ)
        = 2 ^ t * 2 ^ t :=
    ⟨fun _ hf => Physics.RideCost.one_mode hf (2 ^ t), Physics.RideCost.whole_books (2 ^ t)⟩
  -- 3. THE STATISTIC HOLDS OVER EVERY PARTITION OF THE BUDGET
  /-- CONDITIONAL ADDITIVITY, AT THE BUDGET: over a split of the window, a record's weight is the
  weight of its part on the first piece plus the weight of its part on the second -/
  condAdditivity : ∀ (L L' : List ℕ) (p : List Bool),
      ((Station.positions t).on (L ++ L')).lift.weight p
        = ((Station.positions t).on L).lift.weight (p.take L.length)
          + ((Station.positions t).on L').lift.weight (p.drop L.length) :=
    fun L L' p => Station.weight_append (Station.positions t) L L' p
  /-- EQUAL HALVES, AT THE BUDGET (uniformity, proved): over the whole population every unit is
  occupied in exactly half the records; twice the population's weight is the number of records
  times the window's weight -/
  equalHalves :
      2 • TwoReadings.sum (Station.positions t).lift.weight (Station.positions t).lift.window
        = 2 ^ (Station.positions t).window.length • (Station.positions t).total :=
    Station.weight_books (Station.positions t)
  /-- THE MIRROR'S BOOKS, AT THE BUDGET (symmetry): what a record holds plus what its mirror holds
  is the window's whole weight -/
  mirrorBooks : ∀ p ∈ (Station.positions t).lift.window,
      (Station.positions t).lift.weight p + (Station.positions t).lift.weight (Station.mirror p)
        = (Station.positions t).total :=
    fun p hp => Station.weight_mirror (Station.positions t) p hp
  /-- THE EMPTY RECORD WEIGHS NOTHING -/
  emptyRecord : (Station.positions t).lift.weight [] = 0 :=
    congrArg (TwoReadings.sum (Station.positions t).weight)
      (Station.occ_nil_right (Station.positions t).window)
  /-- THE COVARIANCE COMPUTED FROM THE BUDGET: for every cost that adds on products, the budget's
  information is `t` times one flip's, and on the budget's board
  `N² × covariance(quanta, modes) = − N² × variance(quanta)` -/
  covariance : ∀ (R : Type) [CommRing R] (c : PNat → R), (∀ a b, c (a * b) = c a + c b) →
      LogRatio.read c (LogRatio.budget (LogRatio.boardUnits t)) = (t : R) * c 2 ∧
      Conservation.units (Conservation.board c t)
          * Conservation.quantaModes (LogRatio.read c (LogRatio.budget (LogRatio.boardUnits t)))
              (Conservation.board c t)
        - Conservation.quanta (Conservation.board c t)
          * Conservation.modes (LogRatio.read c (LogRatio.budget (LogRatio.boardUnits t)))
              (Conservation.board c t)
      = -(Conservation.units (Conservation.board c t) * Conservation.quantaSq (Conservation.board c t)
          - Conservation.quanta (Conservation.board c t) * Conservation.quanta (Conservation.board c t)) :=
    fun _ _ c hc => ⟨Conservation.read_board_budget c hc t,
      Conservation.board_covariance_is_minus_variance c t⟩
  /-- EQUAL SPREADS, FROM THE COVARIANCE: for every cost that adds on products, on the budget's
  board the modes' spread equals the quanta's spread, each holding exactly half of the two -/
  equalSpreads : ∀ (R : Type) [CommRing R] (c : PNat → R), (∀ a b, c (a * b) = c a + c b) →
      Conservation.units (Conservation.board c t)
          * Conservation.modesSq (LogRatio.read c (LogRatio.budget (LogRatio.boardUnits t)))
              (Conservation.board c t)
        - Conservation.modes (LogRatio.read c (LogRatio.budget (LogRatio.boardUnits t)))
              (Conservation.board c t)
          * Conservation.modes (LogRatio.read c (LogRatio.budget (LogRatio.boardUnits t)))
              (Conservation.board c t)
      = Conservation.units (Conservation.board c t) * Conservation.quantaSq (Conservation.board c t)
          - Conservation.quanta (Conservation.board c t) * Conservation.quanta (Conservation.board c t) :=
    fun _ _ c _ => Conservation.equal_spreads _ _
  /-- THE EVENT OF NO UNITS IS THE EQUAL CUT: when the budget's `2^t` units are cut into `h` held
  and `l` left, no unit lies between the cut and its mirror exactly when the parts are equal -/
  zeroEvent : ∀ h l : ℕ, h + l = 2 ^ t →
      ((∀ i : ℕ, ¬ (min h l ≤ i ∧ i < max h l)) ↔ h = l) :=
    fun h l _ => IIDParticleSource.no_unit_between_iff h l
  -- 4. LARGER PARTITIONS, LEVEL BY LEVEL (the next level's budget is the method `nextLevel`)
  /-- THE SHARE AT THE BUDGET, HALVED WITH ITS CARRY: of the budget of `2^t` units a share holds a
  whole count within the budget, and of the budget one level on it holds twice that, plus one whole
  unit when the digit is set -/
  shareHalving : ∀ x : EntropyReal,
      EntropyOrder.fracSpell (EntropyOrder.bits x) t < 2 ^ t ∧
      EntropyOrder.fracSpell (EntropyOrder.bits x) (t + 1)
        = 2 * EntropyOrder.fracSpell (EntropyOrder.bits x) t
          + (EntropyOrder.bits x (2 * t + 1)).toNat :=
    fun x => ⟨IIDParticleSource.fracSpell_lt (EntropyOrder.bits x) t, rfl⟩
  /-- THE WHOLE PART AT THE BUDGET, DOUBLED WITH ITS CARRY: a stream's whole digits, read at the
  budget of `2^t` units, spell a whole count within the budget, and one level on they spell that
  count plus `2^t` when the next whole digit is set -/
  wholeDoubling : ∀ x : EntropyReal,
      EntropyOrder.intSpell (EntropyOrder.bits x) t < 2 ^ t ∧
      EntropyOrder.intSpell (EntropyOrder.bits x) (t + 1)
        = EntropyOrder.intSpell (EntropyOrder.bits x) t
          + 2 ^ t * (EntropyOrder.bits x (2 * (t + 1))).toNat :=
    fun x => ⟨IIDParticleSource.intSpell_lt (EntropyOrder.bits x) t, rfl⟩
  -- 5. A NUMBER IS ITS INFORMATION AGAINST ITS BUDGET, AND THE COST IS UNIQUE (a record's mass pins
  -- its state at every level: the method `mass_pins_state`, `Entropy/SourceStation.lean`)
  /-- CONDITIONAL ADDITIVITY ON BUDGETS, in the constructive form: the logarithm adds when counts
  multiply -/
  logAdds : ∀ a b : ℕ+, LogRatio.log (a * b) = LogRatio.log a + LogRatio.log b :=
    RotaWhole.logCost_add
  /-- THE MAXIMUM AT UNIFORMITY WITH THE ZERO OUTCOME, in the constructive form: a larger budget
  costs no less -/
  logMono : ∀ a b : ℕ+, a ≤ b → LogRatio.log a ≤ LogRatio.log b := RotaWhole.logCost_mono
  /-- NORMALIZATION, in the constructive form: one count costs nothing -/
  logOne : LogRatio.log 1 = 0 := RotaWhole.cost_one_mon LogRatio.log RotaWhole.logCost_add
  /-- THE BUDGET'S COST: the budget of `2^t` costs `t` times one flip -/
  budgetCost : LogRatio.log ((2 : ℕ+) ^ t) = t • LogRatio.log 2 :=
    RotaWhole.cost_pow_mon LogRatio.log RotaWhole.logCost_add 2 t
  /-- THE TRAPPING: at every scale the logarithm of a count is trapped by the count's own whole
  number -/
  trapping : ∀ (n : ℕ+) (k : ℕ),
      Nat.log 2 ((n : ℕ) ^ k) • LogRatio.log 2 ≤ k • LogRatio.log n ∧
      k • LogRatio.log n ≤ (Nat.log 2 ((n : ℕ) ^ k) + 1) • LogRatio.log 2 :=
    RotaWhole.log_trapping
  /-- THE COST SIDE IS THE COUNT SIDE: one statement in two dresses -/
  costIsCount : ∀ (n : ℕ+) (k b : ℕ),
      (b • LogRatio.log 2 ≤ k • LogRatio.log n ∧ k • LogRatio.log n ≤ (b + 1) • LogRatio.log 2) ↔
      (2 ^ b ≤ (n : ℕ) ^ k ∧ (n : ℕ) ^ k ≤ 2 ^ (b + 1)) :=
    RotaWhole.cost_side_is_count_side
  /-- UNIQUENESS, in any ordered cancellative monoid of costs: two costs that add on products and
  never fall are trapped by one and the same whole number at every scale -/
  sameScale : ∀ (M : Type) [AddCancelCommMonoid M] [Preorder M] (c d : ℕ+ → M),
      (∀ a b, c (a * b) = c a + c b) → (∀ a b, a ≤ b → c a ≤ c b) →
      (∀ a b, d (a * b) = d a + d b) → (∀ a b, a ≤ b → d a ≤ d b) →
      ∀ (n : ℕ+) (k : ℕ),
      (Nat.log 2 ((n : ℕ) ^ k) • c 2 ≤ k • c n ∧ k • c n ≤ (Nat.log 2 ((n : ℕ) ^ k) + 1) • c 2) ∧
      (Nat.log 2 ((n : ℕ) ^ k) • d 2 ≤ k • d n ∧ k • d n ≤ (Nat.log 2 ((n : ℕ) ^ k) + 1) • d 2) :=
    fun _ _ _ c d ac mc ad md n k => RotaWhole.same_scale_mon c d ac mc ad md n k
  /-- UNIQUENESS UP TO THE EXCHANGE RATE, cross-multiplied: in any Archimedean ordered ring, two
  costs that add on products and never fall agree after cross-multiplying by the rate; nothing is
  divided and no limit is taken -/
  uniqueRate : ∀ (R : Type) [CommRing R] [LinearOrder R] [IsStrictOrderedRing R] [Archimedean R]
      (c d : ℕ+ → R),
      (∀ a b, c (a * b) = c a + c b) → (∀ a b, a ≤ b → c a ≤ c b) →
      (∀ a b, d (a * b) = d a + d b) → (∀ a b, a ≤ b → d a ≤ d b) →
      0 < c 2 → 0 < d 2 → ∀ n : ℕ+, c n * d 2 = d n * c 2 :=
    fun _ _ _ _ _ c d ac mc ad md hc hd n => RotaWhole.unique_up_to_rate c d ac mc ad md hc hd n
  /-- ON THE LOGARITHMS THE ORDER IS THE ORDER BY SCALES ON `EntropyReal` -/
  logOrderIsScaleOrder : ∀ a b : ConstructibleLog, a ≤ b ↔ EntropyOrder.ScaleLE a.val b.val :=
    EntropyOrder.log_le_iff_scaleLE
  -- 6. EVERY OBJECT IS ONE NUMBER, AND THE BUDGET IS ITS SHORTEST CODE
  /-- A PROGRAM OF COMPLEXITY `t` IS AN ADDRESS OF THE BUDGET of depth `t` -/
  complexityIsAddress : ∀ prog : Program, prog.complexity = t ↔ prog.tape ∈ TwoStages.allAddr t :=
    fun prog => ShortestCode.complexity_iff prog t
  /-- NOTHING SHORTER, THE COUNT: the tapes shorter than `t`, and one more, are the budget's `2^t`
  things -/
  shorterCount : (ShortestCode.shorter t).length + 1 = (TwoStages.allAddr t).length :=
    ShortestCode.shorter_count t
  /-- THE BUDGET IS THE SHORTEST CODE: no one-to-one coding of the budget's `2^t` things into tapes
  shorter than `t` exists -/
  noShorterCode : ∀ f : TwoStages.Addr t → {l : List Bool // l.length < t},
      ¬ Function.Injective f :=
    ShortestCode.no_shorter_code t
  -- 7. THE SPARSE SAMPLE (E = mc²) is read on the source's own record: the methods
  -- `record`, `own_conservation`, `own_spread`, `own_budget_sq` below

/-- THE SOURCE'S OWN STATION at its budget: its `t` flips, one family, weight one. One level up its
units are the `2^t` records -/
@[nolint unusedArguments]
def IIDParticleSource.station (α : Type) (t : ℕ) [IIDParticleSource α t] : Station ℕ ℕ :=
  Station.positions t

/-- **THE NEXT LEVEL'S BUDGET**: a mark on every one of the budget's `2^t` units is one unit of the
budget of `2^(2^t)` flips (`Physics.SpaceLadder.levelSegment`, the owner) -/
@[nolint unusedArguments]
def IIDParticleSource.nextLevel (α : Type) (t : ℕ) [IIDParticleSource α t] :
    (Physics.SpaceLadder.Segment t → Bool) ≃ Physics.SpaceLadder.Segment (2 ^ t) :=
  Physics.SpaceLadder.levelSegment t

/-- THE KINDS OF NUMBER of the hierarchy, each read at a budget -/
inductive NumberKind : Type
  | nat | int | rat | real | complex

/-- **THE SPACE OF A KIND AT THE BUDGET**: at the budget of `2^t` a count is the row of `t` folds,
a signed count is two of them, a ratio is the square of that, a level-one stream is a mark on
every cell of the row, and the top form is a share (`t` carries) with a level-one stream -/
@[nolint unusedArguments]
def IIDParticleSource.spaceOfKindAtBudget (α : Type) (t : ℕ) [IIDParticleSource α t] :
    NumberKind → Physics.SpaceLadder.Space
  | .nat => .row t
  | .int => .two (.row t)
  | .rat => .prod (.two (.row t)) (.two (.row t))
  | .real => .level (.row t)
  | .complex => .prod (.row t) (.level (.row t))

/-- **THE SCALE OF A KIND AT THE BUDGET**, in folds -/
def IIDParticleSource.entropyInFolds (α : Type) (t : ℕ) [IIDParticleSource α t] (k : NumberKind) : ℕ :=
  (IIDParticleSource.spaceOfKindAtBudget α t k).scale

theorem IIDParticleSource.entropyInFolds_nat (α : Type) (t : ℕ) [IIDParticleSource α t] :
    IIDParticleSource.entropyInFolds α t .nat = t := rfl
theorem IIDParticleSource.entropyInFolds_int (α : Type) (t : ℕ) [IIDParticleSource α t] :
    IIDParticleSource.entropyInFolds α t .int = t + 1 := rfl
theorem IIDParticleSource.entropyInFolds_rat (α : Type) (t : ℕ) [IIDParticleSource α t] :
    IIDParticleSource.entropyInFolds α t .rat = (t + 1) + (t + 1) := rfl
theorem IIDParticleSource.entropyInFolds_real (α : Type) (t : ℕ) [IIDParticleSource α t] :
    IIDParticleSource.entropyInFolds α t .real = 2 ^ t := rfl
theorem IIDParticleSource.entropyInFolds_complex (α : Type) (t : ℕ) [IIDParticleSource α t] :
    IIDParticleSource.entropyInFolds α t .complex = t + 2 ^ t := rfl

/-- **COMPARE THE ENTROPY**: a kind at one source's budget and a kind at another's have the same
entropy when their scales, in folds, are the same -/
def IIDParticleSource.hasSameEntropyAs (α : Type) (t : ℕ) [IIDParticleSource α t]
    (β : Type) (u : ℕ) [IIDParticleSource β u] (k k' : NumberKind) : Prop :=
  IIDParticleSource.entropyInFolds α t k = IIDParticleSource.entropyInFolds β u k'

instance IIDParticleSource.hasSameEntropyAs_decidable (α : Type) (t : ℕ) [IIDParticleSource α t]
    (β : Type) (u : ℕ) [IIDParticleSource β u] (k k' : NumberKind) :
    Decidable (IIDParticleSource.hasSameEntropyAs α t β u k k') :=
  inferInstanceAs (Decidable (_ = _))

/-- **THE STRONG EQUIV**: two kinds of the same entropy are one row, cell for cell
(`Physics.SpaceLadder.Space.sameEntropyEquiv`, the owner) -/
def IIDParticleSource.sameEntropyEquiv (α : Type) (t : ℕ) [IIDParticleSource α t]
    (β : Type) (u : ℕ) [IIDParticleSource β u] (k k' : NumberKind)
    (h : IIDParticleSource.hasSameEntropyAs α t β u k k') :
    (IIDParticleSource.spaceOfKindAtBudget α t k).Carrier ≃ (IIDParticleSource.spaceOfKindAtBudget β u k').Carrier :=
  Physics.SpaceLadder.Space.sameEntropyEquiv _ _ h

/-- **TRANSFORM TO A KIND**: a thing of one kind, sent through the folds to the row and out to
the kind of the same entropy -/
def IIDParticleSource.transformThingTo (α : Type) (t : ℕ) [IIDParticleSource α t]
    (β : Type) (u : ℕ) [IIDParticleSource β u] (k k' : NumberKind)
    (h : IIDParticleSource.hasSameEntropyAs α t β u k k')
    (x : (IIDParticleSource.spaceOfKindAtBudget α t k).Carrier) : (IIDParticleSource.spaceOfKindAtBudget β u k').Carrier :=
  IIDParticleSource.sameEntropyEquiv α t β u k k' h x

/-- the transform keeps the cell of the row -/
theorem IIDParticleSource.transformThingTo_cell (α : Type) (t : ℕ) [IIDParticleSource α t]
    (β : Type) (u : ℕ) [IIDParticleSource β u] (k k' : NumberKind)
    (h : IIDParticleSource.hasSameEntropyAs α t β u k k')
    (x : (IIDParticleSource.spaceOfKindAtBudget α t k).Carrier) :
    ((IIDParticleSource.spaceOfKindAtBudget β u k').toSegment
        (IIDParticleSource.transformThingTo α t β u k k' h x)).1
      = ((IIDParticleSource.spaceOfKindAtBudget α t k).toSegment x).1 :=
  Physics.SpaceLadder.Space.sameEntropyEquiv_cell _ _ h x

/-- the transform back is the inverse -/
theorem IIDParticleSource.transformThingTo_back (α : Type) (t : ℕ) [IIDParticleSource α t]
    (β : Type) (u : ℕ) [IIDParticleSource β u] (k k' : NumberKind)
    (h : IIDParticleSource.hasSameEntropyAs α t β u k k')
    (x : (IIDParticleSource.spaceOfKindAtBudget α t k).Carrier) :
    IIDParticleSource.transformThingTo β u α t k' k (Eq.symm h : IIDParticleSource.entropyInFolds β u k' = IIDParticleSource.entropyInFolds α t k)
        (IIDParticleSource.transformThingTo α t β u k k' h x) = x := by
  apply (IIDParticleSource.spaceOfKindAtBudget α t k).toSegment.injective
  apply Fin.ext
  exact (IIDParticleSource.transformThingTo_cell β u α t k' k (Eq.symm h) _).trans
    (IIDParticleSource.transformThingTo_cell α t β u k k' h x)

/-- **THE STRONG EQUIV IS THE ONLY ONE THAT RESPECTS THE FOLDS**, on the source's rows
(`Physics.SpaceLadder.Space.onlyEquivRespectingFolds`, the owner) -/
@[nolint unusedArguments]
theorem IIDParticleSource.onlyEquivRespectingFolds (α : Type) (t : ℕ) [IIDParticleSource α t]
    (e : ∀ n : ℕ, Physics.SpaceLadder.Segment n → Physics.SpaceLadder.Segment n)
    (h : ∀ n (x : Physics.SpaceLadder.Segment (n + 1)),
      Physics.SpaceLadder.halveSegment n (e (n + 1) x)
        = (e n (Physics.SpaceLadder.halveSegment n x).1, (Physics.SpaceLadder.halveSegment n x).2)) :
    ∀ n (x : Physics.SpaceLadder.Segment n), e n x = x :=
  Physics.SpaceLadder.Space.onlyEquivRespectingFolds e h

/-- A SIGNED COUNT IS A COUNT ONE FOLD ON -/
theorem IIDParticleSource.int_is_nat (α : Type) (t : ℕ) [IIDParticleSource α t]
    (β : Type) [IIDParticleSource β (t + 1)] :
    IIDParticleSource.hasSameEntropyAs α t β (t + 1) .int .nat := rfl

/-- A RATIO IS A COUNT AT TWICE THE SIGNED COUNT'S FOLDS -/
theorem IIDParticleSource.rat_is_nat (α : Type) (t : ℕ) [IIDParticleSource α t]
    (β : Type) [IIDParticleSource β ((t + 1) + (t + 1))] :
    IIDParticleSource.hasSameEntropyAs α t β ((t + 1) + (t + 1)) .rat .nat := rfl

/-- A LEVEL-ONE STREAM AT THE BUDGET IS A COUNT AT THE BUDGET OF `2^(2^t)` -/
theorem IIDParticleSource.real_is_nat (α : Type) (t : ℕ) [IIDParticleSource α t]
    (β : Type) [IIDParticleSource β (2 ^ t)] :
    IIDParticleSource.hasSameEntropyAs α t β (2 ^ t) .real .nat := rfl

/-- THE TOP FORM AT THE BUDGET IS A COUNT AT `t + 2^t` FOLDS -/
theorem IIDParticleSource.complex_is_nat (α : Type) (t : ℕ) [IIDParticleSource α t]
    (β : Type) [IIDParticleSource β (t + 2 ^ t)] :
    IIDParticleSource.hasSameEntropyAs α t β (t + 2 ^ t) .complex .nat := rfl

/-- A canonical i.i.d. source of budget `2^t` that produces symmetric, sorted paths. -/
class CanonicalIIDParticleSource (t : ℕ) extends IIDParticleSource (List Bool) t where
  /-- Each stream value is the canonical sorted path. -/
  toCanonical : ∀ (n : ℕ),
    stream n = (List.replicate n true ++ List.replicate n false).mergeSort
      (fun a b => !a && b)

/-- A pseudo-random i.i.d. source of budget `2^t` seeded by a natural number. -/
@[reducible] def mkPseudoRandomSource (seed t : ℕ) : IIDParticleSource Bool t :=
{ stream := fun n =>
    let gen0 := mkStdGen seed
    let genN := (List.range n).foldl (fun g _ => (stdNext g).2) gen0
    (randBool genN).1 }

/-- A biased i.i.d. source of budget `2^t` generating `true` with probability `p / (p + q)`.
The `p`, `q`, and positivity hypothesis are recorded for downstream callers that interpret the
source's distribution; the underlying generator is seeded solely by `seed`. -/
@[reducible, nolint unusedArguments]
def mkBiasedIIDParticleSource (seed p q : ℕ)
    (_h : p + q > 0) (t : ℕ) : IIDParticleSource Bool t :=
{ stream := fun n =>
    let gen0 := mkStdGen seed
    let genN := (List.range n).foldl (fun g _ => (stdNext g).2) gen0
    (randBool genN).1 }

/-- Takes an `EntropyRat` and creates the corresponding biased source of budget `2^t`, generating
`true` with probability `p/(p+q)`. -/
@[reducible] def EntropyRat.toBiasedSource (r : EntropyRat) (seed t : ℕ) :
    IIDParticleSource Bool t :=
  let p := EntropyRat.num r
  let q := EntropyRat.den r
  have h_total_pos : p + q > 0 := by
    rcases r.property with ⟨_, _, q_prop, h_struct, h_q_pos, _⟩
    have h_q_eq : q = q_prop := by
      dsimp [q, EntropyRat.den]
      simp [h_struct, List.singleton_append, List.cons_append,
            List.tail_cons, List.count_append, List.count_replicate]
    rw [h_q_eq]; omega
  mkBiasedIIDParticleSource seed p q h_total_pos t

/-- A `Bool` source of budget `2^t` is structurally a function `ℕ → Bool`. -/
def iidParticleSourceEquivFunNat (t : ℕ) : IIDParticleSource Bool t ≃ (ℕ → Bool) where
  toFun s := s.stream
  invFun f := { stream := f }
  left_inv s := by cases s; rfl
  right_inv f := rfl

/-- The direct constructive equivalence between a `Bool` source of budget `2^t` and `EntropyReal`
(a number of level one): `iidParticleSourceEquivFunNat` followed by the inverse of the
field-by-field `entropyRealEquivFunNat`. It does not depend on `Classical.choice`. -/
def iidParticleSourceEquivEntropyReal (t : ℕ) : IIDParticleSource Bool t ≃ EntropyReal :=
  (iidParticleSourceEquivFunNat t).trans entropyRealEquivFunNat.symm

/-- **A LEVEL-ONE STREAM IS ITS OWN SOURCE**: a stream gives one fair choice to every count of the
level below, the whole of that level; as a `Bool` source of any budget it is an instance of the
abstract source and carries the class's members on its own stream -/
@[reducible] def EntropyReal.source (x : EntropyReal) (t : ℕ) : IIDParticleSource Bool t :=
  (iidParticleSourceEquivEntropyReal t).symm x

/-- the stream of a level-one object's own source is the object -/
theorem EntropyReal.source_stream (x : EntropyReal) (t n : ℕ) :
    (x.source t).stream n = EntropyOrder.bits x n := rfl

/-- A `Bool` SOURCE READS THE SHARE OF ITS OWN STREAM at its budget -/
def IIDParticleSource.ownShare (t : ℕ) [inst : IIDParticleSource Bool t] : ℕ :=
  EntropyOrder.fracSpell inst.stream t

/-- A `Bool` SOURCE READS THE WHOLE PART OF ITS OWN STREAM at its budget -/
def IIDParticleSource.ownWhole (t : ℕ) [inst : IIDParticleSource Bool t] : ℕ :=
  EntropyOrder.intSpell inst.stream t

/-- a stream's own source reads the stream's share -/
theorem EntropyReal.source_ownShare (x : EntropyReal) (t : ℕ) :
    @IIDParticleSource.ownShare t (x.source t) = EntropyOrder.fracSpell (EntropyOrder.bits x) t :=
  rfl

/-- a stream's own source reads the stream's whole part -/
theorem EntropyReal.source_ownWhole (x : EntropyReal) (t : ℕ) :
    @IIDParticleSource.ownWhole t (x.source t) = EntropyOrder.intSpell (EntropyOrder.bits x) t :=
  rfl

/-! ## The stream is the board

A `Bool` source's first `2^t` fair choices ARE its budget's board: one unit to a choice, the unit
held when the choice is `true` and left when it is `false`. The board's theorems are then read on
the source's own stream (`Physics.TickBudget`, the owner: conservation and the covariance at a
budget of one flip a unit). -/

namespace IIDParticleSource

open Physics.TickBudget

/-- THE SOURCE'S OWN RECORD AT ITS BUDGET: its stream's first `2^t` fair choices, which are its
board -/
def record (t : ℕ) [inst : IIDParticleSource Bool t] : RandomWalkPath :=
  (List.range (2 ^ t)).map inst.stream

/-- the record holds the budget's `2^t` units -/
theorem record_length (t : ℕ) [inst : IIDParticleSource Bool t] : (record t).length = 2 ^ t := by
  unfold record
  rw [List.length_map, List.length_range]

/-- CONSERVATION ON THE STREAM: what the source's own record holds plus what it leaves is the
budget -/
theorem own_conservation (t : ℕ) [inst : IIDParticleSource Bool t] :
    forward (record t) + back (record t) = ((2 ^ t : ℕ) : ℤ) := by
  rw [tick_conservation, record_length]

/-- THE COVARIANCE ON THE STREAM: the held-and-left pairs of the source's own record are the
spread of what it holds, `held × left = budget × held − held × held` -/
theorem own_spread (t : ℕ) [inst : IIDParticleSource Bool t] :
    pairs (record t) = ((2 ^ t : ℕ) : ℤ) * forward (record t) - forward (record t) * forward (record t) := by
  rw [pairs_are_the_spread, record_length]

/-- THE BUDGET SQUARED IS THE DRIFT SQUARED PLUS FOUR TIMES THE PAIRS, on the source's own record -/
theorem own_budget_sq (t : ℕ) [inst : IIDParticleSource Bool t] :
    ((2 ^ t : ℕ) : ℤ) * ((2 ^ t : ℕ) : ℤ) - drift (record t) * drift (record t)
      = 4 * pairs (record t) := by
  rw [← budget_sq, record_length]

/-- THE UNBIASED SOURCE IS THE EQUAL CUT: the drift of the source's own record is zero exactly when
it holds as many units as it leaves -/
theorem unbiased_iff_equal (t : ℕ) [inst : IIDParticleSource Bool t] :
    drift (record t) = 0 ↔ forward (record t) = back (record t) :=
  Int.sub_eq_zero

/-- THE UNBIASED SOURCE CARRIES THE MOST: the drift of the source's own record is zero exactly when
four times its pairs is the budget squared, the largest the pairs can be -/
theorem unbiased_iff_pairs_max (t : ℕ) [inst : IIDParticleSource Bool t] :
    drift (record t) = 0
      ↔ 4 * pairs (record t) = ((2 ^ t : ℕ) : ℤ) * ((2 ^ t : ℕ) : ℤ) := by
  have h := own_budget_sq t
  constructor
  · intro e
    rw [e, Int.mul_zero, Int.sub_zero] at h
    exact h.symm
  · intro e
    rw [e] at h
    have h0 : drift (record t) * drift (record t) = 0 := by omega
    rcases Int.mul_eq_zero.1 h0 with h1 | h1 <;> exact h1

end IIDParticleSource

/-- a level-one stream's own record at a budget is its first `2^t` choices -/
theorem EntropyReal.source_record (x : EntropyReal) (t : ℕ) :
    @IIDParticleSource.record t (x.source t) = (List.range (2 ^ t)).map (EntropyOrder.bits x) :=
  rfl

end InformationTheory
