-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.FromTheTop.StationHalf
public import LongWay.FromTheTop.HalfInstances
public import LongWay.FromTheTop.InverseSquareFromTop
public import LongWay.FromTheTop.FluidIsStation
public import LongWay.FromTheTop.FieldFromTop
public import LongWay.FromTheTop.ShellFromTop
public import LongWay.Complexity.CNFIsStation

/-!
# Entropy conservation: one class's law at every station

The statement `EntropyConservation` and its proof. Nothing is proved here: every conjunct is an
owner's statement copied with its quantifiers and hypotheses, and the proof is a tuple of the
owners. No statement here uses `Classical.choice`.

1. **The law of the class, for every station** (any units, any additive commutative currency, with
   cancellation and decidable equality where the owner asks for them): the two stages, the mirror
   and its covariance, one unit set aside, the levels read from above at the finest reading, the
   self-mirrored family at half.
2. **The instances**, each with the tie to the law's own form: Planck (the cavity), E = mc² (the
   tick), the inverse square (the cells), the fluid (the channels), the mass shell across all
   partitions in its defect form (the four-vector currency), the primes (the count's own record,
   with `RiemannHypothesisWN`), complexity (the clauses).
3. **The level-one form**: the same law with the weights taken as prices of counts, objects of
   `Nat_L 1`.

The zeta function's finite windows are an instance too; that statement is outside the core and
outside this Prop (`Traditional/RiemannZeta/EntropyConservationZeta.lean`).

## Main statements
* `EntropyConservation` — the statement.
* `entropyConservation_proved` — its proof, one anonymous constructor of citations.
-/

@[expose] public section

namespace InformationTheory

/-- **Entropy conservation.**

PART 1, THE LAW OF THE CLASS, for every station `S : Station α M`:
(1a) the two stages (`Station.two_stages`): a budget `Ψ` one level up weighs, two levels up, what
the positions of the window weigh, each counted as many times as `Ψ` holds it;
(1b) the mirror (`Station.weight_mirror`): a record and its mirror add to the window's whole
weight; and for ring weights the covariance of the weight held and the weight left is minus the
variance of the weight held (`Station.mirror_covariance`);
(1c) one unit set aside (`Station.held_finest`);
(1d) the levels read from above at the finest reading (`Station.finest_tower_family_pinned`,
`Station.finest_tower_pinned_iff_family`);
(1e) the self-mirrored family is at half (`Station.finest_tower_fam_half`).

PART 2, THE INSTANCES, each with the tie to the law's own form:
(2a) PLANCK, the cavity: its rides are the cavity's rides (`CavityIsStation.rides_eq`), its slots
the cavity's slots (`heldFam_eq`), setting slots aside leaves the cavity's count of arrangements
(`drop_count`), its books (`cavity_books`), and its self-mirrored family at half
(`Station.cavity_fam_half`);
(2b) E = mc², the tick: the mirror is the tick's conservation (`TickIsStation.mirror_iff_conservation`),
over all ticks the covariance of forward and back is minus the variance of forward (`cov_ticks`),
and a tick in the family of its mirror is at rest (`HalfInstances.tick_half`);
(2c) THE INVERSE SQUARE, the cells: coincidences counted cell by cell
(`InverseSquareFromTop.coincidences_by_cell`) and the law read from the top (`law_from_top`);
(2d) THE FLUID, the channels: the books at every weight (`FluidIsStation.books`), zero total
momentum at the whole budget (`momentum_whole`), and the closed window kept in its budget by its
step (`FieldFromTop.closed_budget_kept`);
(2e) THE MASS SHELL ACROSS ALL PARTITIONS, THE DEFECT FORM, at the four-vector currency: every
unit is null (`ShellFromTop.inv_fourOf`), a tick's invariant is twice the pair terms of its hops
(`within_units`), the defect of any cut is twice the pair terms of its parts (`defect_eq`). At rest
the pair term is the product of the masses (`within_join_rest`), which is the inverse-square
count's (`law_from_top_shell`); in motion it carries the drifts. The author reads the defect form,
across all partitions and at every level, as the algebraic form of general relativity; the
statement contains no metric field, curvature or geodesic;
(2f) THE PRIMES, the count's own record: the count gives its own primes by a bijection
(`EntropyNat.givesItsOwnPrimes_bijective`), the logarithm of a count is the weight of its whole
record (`Station.number_lfta`), a self-mirrored record of a number is its square root
(`HalfInstances.number_half`), and `RiemannHypothesisWN` (proved by `riemannHypothesisWN_proved`);
(2g) COMPLEXITY, the clauses: the class's books at the clauses' station together with the
statement on the books that `P = NP` (`CNFIsStation.complexity_instance`, whose last conjunct is
`P_eq_NP_info`, cited). It does not say the books prove `P = NP`.

PART 3, THE LEVEL-ONE FORM, the weights the prices of counts (objects of `Nat_L 1`):
`Station.price_books`, `price_heldFam_slot`, `price_fam_half`, `levelOne_price`.

WHAT IT DOES NOT SAY. It is not Mathlib's `RiemannHypothesis`. It is not the single temperature
or the spectrum of Planck's law. It makes no continuum statement and does not say the fluid's
stress law is Newtonian. It does not state Einstein's equations. The ties are to each law's
whole-number form in this library. -/
def EntropyConservation : Prop :=
  -- PART 1: the law of the class
  ((∀ (α M : Type) [AddCommMonoid M] (S : Station α M) (Ψ : List Bool → Bool),
      S.lift.lift.weight (S.lift.restrict Ψ)
        = TwoReadings.sum (fun x => S.held Ψ x.1 • S.weight x.2)
            ((List.range S.window.length).zip S.window))
    ∧ (∀ (α M : Type) [AddCommMonoid M] (S : Station α M) (p : List Bool)
        (_ : p ∈ S.lift.window),
        S.lift.weight p + S.lift.weight (Station.mirror p) = S.total)
    ∧ (∀ (α R : Type) [CommRing R] (S : Station α R),
        TwoReadings.cov S.lift.weight (fun p => S.lift.weight (Station.mirror p)) S.lift.window
          = -TwoReadings.var S.lift.weight S.lift.window)
    ∧ (∀ (α M : Type) [AddCancelCommMonoid M] [DecidableEq M] (S : Station α M) (E : M) (i : ℕ)
        (a : α) (_ : S.window[i]? = some a),
        S.held (S.budget (E + S.weight a)) i
          = ((S.on (S.window.eraseIdx i)).lift.window.filter
              ((S.on (S.window.eraseIdx i)).budget E)).length)
    ∧ (∀ (α M : Type) [AddCancelCommMonoid M] [DecidableEq M] (S : Station α M) (n : ℕ)
        (Φ : List ℕ) (_ : Φ ∈ (S.finest.tower (n + 1)).fams),
        Φ ∈ (S.finest.tower n).pinned ((S.finest.tower (n + 1)).famWeight Φ))
    ∧ (∀ (α M : Type) [AddCancelCommMonoid M] [DecidableEq M] (S : Station α M) (n : ℕ) (e : M)
        (Φ : List ℕ),
        Φ ∈ (S.finest.tower n).pinned e
          ↔ Φ ∈ (S.finest.tower (n + 1)).fams.filter
              (fun Ψ => decide ((S.finest.tower (n + 1)).famWeight Ψ = e)))
    ∧ (∀ (α M : Type) [AddCancelCommMonoid M] (S : Station α M) (n : ℕ) (Φ : List ℕ)
        (_ : Φ ∈ (S.finest.tower n).lift.fams) (_ : (S.finest.tower n).mirrorFam Φ = Φ),
        2 • (S.finest.tower n).lift.famWeight Φ = (S.finest.tower n).total))
  -- PART 2: the instances
  ∧ (-- (2a) PLANCK, the cavity
    ((∀ (C : List ℕ) (_ : ∀ f ∈ C, 1 ≤ f) (E i : ℕ),
        (Station.cavity C (E + 1)).rides E [i] = Physics.OneBudget.ridesOn i C E)
      ∧ (∀ (C : List ℕ) (E i j : ℕ),
        (Station.cavity C (E + 1)).heldFam E [i] j = Physics.CavityFromTop.heldFam C E i j)
      ∧ (∀ (C : List ℕ) (_ : ∀ f ∈ C, 1 ≤ f) (i : ℕ) (_ : i < C.length) (E j : ℕ),
        (((Station.cavity C (E + (j + 1) * C.getD i 0 + 1)).drop [i] (j + 1)).pinned E).length
          = Physics.OneBudget.Omega C E)
      ∧ (∀ (C : List ℕ) (n E : ℕ),
        ((Station.cavity C n).pinned E).length • E
          = TwoReadings.sum (fun F => (Station.cavity C n).rides E F • (Station.cavity C n).famWeight F)
              (Station.cavity C n).fams)
      ∧ (∀ (C : List ℕ) (n : ℕ) (Φ : List ℕ) (_ : Φ ∈ (Station.cavity C n).lift.fams)
        (_ : (Station.cavity C n).mirrorFam Φ = Φ),
        2 • (Station.cavity C n).lift.famWeight Φ = (Station.cavity C n).total))
    -- (2b) E = mc², the tick
    ∧ ((∀ p : List Bool,
        ((Physics.TickIsStation.hopStation p.length).lift.weight p
            + (Physics.TickIsStation.hopStation p.length).lift.weight (Station.mirror p)
            = (Physics.TickIsStation.hopStation p.length).total)
          ↔ Physics.TickBudget.forward p + Physics.TickBudget.back p = (p.length : ℤ))
      ∧ (∀ n : ℕ,
        TwoReadings.cov Physics.TickBudget.forward Physics.TickBudget.back (TwoStages.allAddr n)
          = -TwoReadings.var Physics.TickBudget.forward (TwoStages.allAddr n))
      ∧ (∀ (n : ℕ) (p : List Bool) (_ : p ∈ (Physics.TickIsStation.hopStation n).lift.window)
        (_ : (Physics.TickIsStation.hopStation n).lift.box (Station.mirror p)
          = (Physics.TickIsStation.hopStation n).lift.box p),
        2 * Physics.TickBudget.forward p = (n : ℤ) ∧ Physics.TickBudget.drift p = 0))
    -- (2c) THE INVERSE SQUARE, the cells
    ∧ ((∀ (α M : Type) (S : Station α M) (Ψ₁ Ψ₂ : List Bool → Bool),
        Physics.InverseSquareFromTop.coincidences S Ψ₁ Ψ₂
          = TwoReadings.sum (fun i => S.held Ψ₁ i * S.held Ψ₂ i) (List.range S.window.length))
      ∧ (∀ n f₁ f₂ : ℕ,
        ((n + 1 : ℕ) : ℤ) * Physics.InverseSquare.total (n + 1) (f₁ + 1) (f₂ + 1)
          = ((f₁ + 1 : ℕ) : ℤ) * ((f₂ + 1 : ℕ) : ℤ) * ((n + 1).choose (f₁ + 1) : ℤ)
              * ((n + 1).choose (f₂ + 1) : ℤ)))
    -- (2d) THE FLUID, the channels
    ∧ ((∀ (R : Type) [AddCommMonoid R] (w : List (Fin 3 → ℤ)) (wt : Physics.Stress.Placed → R)
        (Ψ : List Bool → Bool),
        TwoReadings.sum (Physics.FluidIsStation.fluidStation w wt).lift.weight
            ((Physics.FluidIsStation.fluidStation w wt).lift.window.filter Ψ)
          = TwoReadings.sum (fun x => (Physics.FluidIsStation.fluidStation w wt).held Ψ x.1 • wt x.2)
              ((List.range (Station.field w).window.length).zip (Station.field w).window))
      ∧ (∀ (b : Fin 3) (w : List (Fin 3 → ℤ)),
        TwoReadings.sum
            (Physics.FluidIsStation.fluidStation w (Physics.FluidIsStation.unitMomentum b)).lift.weight
            (Physics.FluidIsStation.fluidStation w (Physics.FluidIsStation.unitMomentum b)).lift.window
          = 0)
      ∧ (∀ (n : ℕ) (fw bk : List Bool) (_ : fw.length = n) (_ : bk.length = n) (E : ℕ),
        (Station.positions (n + n)).budget E
            (Physics.ClosedWindow.ring (Physics.ClosedWindow.closedStep fw bk).1
              (Physics.ClosedWindow.closedStep fw bk).2)
          = (Station.positions (n + n)).budget E (Physics.ClosedWindow.ring fw bk)))
    -- (2e) THE MASS SHELL ACROSS ALL PARTITIONS, the defect form (the four-vector currency)
    ∧ ((∀ h : Physics.MassShell.Hop,
        Physics.ShellFromTop.inv (Physics.ShellFromTop.fourOf h) = 0)
      ∧ (∀ t : List Physics.MassShell.Hop,
        Physics.MassShell.within t
          = 2 * Physics.ShellFromTop.pairsBy
              (fun h h' => Physics.ShellFromTop.shell (Physics.ShellFromTop.fourOf h)
                (Physics.ShellFromTop.fourOf h')) t)
      ∧ (∀ parts : List (List Physics.MassShell.Hop),
        Physics.ShellFromTop.defect parts
          = 2 * Physics.ShellFromTop.pairsBy
              (fun t u => Physics.ShellFromTop.shell (Physics.ShellFromTop.four t)
                (Physics.ShellFromTop.four u)) parts)
      ∧ (∀ (t u : List Physics.MassShell.Hop) (_ : ∀ a, Physics.MassShell.drift a t = 0)
        (_ : ∀ a, Physics.MassShell.drift a u = 0),
        Physics.MassShell.within (t ++ u)
          = Physics.MassShell.within t + Physics.MassShell.within u
              + 2 * ((t.length : ℤ) * u.length))
      ∧ (∀ n f₁ f₂ : ℕ,
        ((n + 1 : ℕ) : ℤ) * Physics.InverseSquare.total (n + 1) (f₁ + 1) (f₂ + 1)
          = Physics.ShellFromTop.shell (Physics.ShellFromTop.atRest (f₁ + 1))
                (Physics.ShellFromTop.atRest (f₂ + 1)) * ((n + 1).choose (f₁ + 1) : ℤ)
              * ((n + 1).choose (f₂ + 1) : ℤ)))
    -- (2f) THE PRIMES, the count's own record
    ∧ (Function.Bijective EntropyNat.givesItsOwnPrimes
      ∧ (∀ n : ℕ+,
        (Station.number n fun q => LogRatio.log q.toPNat').lift.weight
            ((Station.number n fun q => LogRatio.log q.toPNat').restrict fun _ => true)
          = logEquivPNat.symm n)
      ∧ (∀ (M : Type) [AddCancelCommMonoid M] (n : ℕ+) (c : ℕ → M)
        (_ : ∀ a b, 0 < a → 0 < b → c (a * b) = c a + c b) (p : List Bool)
        (_ : p ∈ (Station.number n c).lift.window)
        (_ : (Station.number n c).lift.box (Station.mirror p) = (Station.number n c).lift.box p),
        2 • c (Station.occ (Station.number n c).window p).prod = c n
          ∧ (Station.occ (Station.number n c).window p).prod
              * (Station.occ (Station.number n c).window p).prod = n)
      ∧ RiemannHypothesisWN)
    -- (2g) COMPLEXITY, the clauses
    ∧ (∀ (k : ℕ) (cnf : SyntacticCNF k) (E : ℕ),
        (CNFIsStation.clauseStation cnf).total = cnfInformationContent cnf
        ∧ (∀ p : List Bool,
            (CNFIsStation.clauseStation cnf).lift.weight p
              = cnfInformationContent (CNFIsStation.subFormula cnf p))
        ∧ (∀ n : ℕ, cnfInformationContent cnf
            = cnfInformationContent (cnf.take n) + cnfInformationContent (cnf.drop n))
        ∧ (cnfAsProgram cnf).length = (k + 2) + (CNFIsStation.tapeStation cnf).total
        ∧ (∀ i, i < cnf.length →
            (CNFIsStation.clauseStation cnf).held ((CNFIsStation.clauseStation cnf).budget (E + k)) i
              = ((CNFIsStation.clauseStation (cnf.eraseIdx i)).lift.window.filter
                  ((CNFIsStation.clauseStation (cnf.eraseIdx i)).budget E)).length)
        ∧ ((CNFIsStation.clauseStation cnf).lift.window.filter
              ((CNFIsStation.clauseStation cnf).budget E)).length • E
            = TwoReadings.sum
                (fun x => (CNFIsStation.clauseStation cnf).held
                  ((CNFIsStation.clauseStation cnf).budget E) x.1 • k)
                ((List.range cnf.length).zip cnf)
        ∧ (∀ i, i < cnf.length →
            2 * (CNFIsStation.clauseStation cnf).held (fun _ => true) i = 2 ^ cnf.length)
        ∧ cnfFromNat k (EntropyNat.toNat
            (EntropyNat.joinRecord (CNFIsStation.formulaRecord cnf).1)) = cnf
        ∧ EntropyNat.price (CNFIsStation.formulaCount cnf)
            = ((EntropyNat.ownRecord (CNFIsStation.formulaCount cnf).1).pmap
                (fun a ha => EntropyNat.price ⟨a, ha⟩)
                (fun a ha => EntropyNat.atom_pos (EntropyNat.ownRecord_atoms _ a ha))).foldr
                log_add EntropyOrder.logOne
        ∧ P = NP))
  -- PART 3: the level-one form, the weights the prices of counts
  ∧ ((∀ (α : Type) (S : Station α ConstructibleLog) (E : ConstructibleLog),
      (S.finest.pinned E).length • E
        = TwoReadings.sum (fun F => S.finest.rides E F • S.finest.famWeight F) S.finest.fams)
    ∧ (∀ (α : Type) (S : Station α ConstructibleLog) (F : List ℕ) (j : ℕ)
        (_ : j < S.finest.size F) (E : ConstructibleLog),
        S.finest.heldFam (E + (j + 1) • S.finest.famWeight F) F j
          = ((S.finest.drop F (j + 1)).pinned E).length)
    ∧ (∀ (α : Type) (S : Station α ConstructibleLog) (Φ : List ℕ)
        (_ : Φ ∈ S.finest.lift.fams) (_ : S.finest.mirrorFam Φ = Φ),
        log_add (S.finest.lift.famWeight Φ) (S.finest.lift.famWeight Φ) = S.finest.total)
    ∧ (∀ m : PosEntropyNat,
        Station.levelOne (EntropyNat.price m) = logb_C (EntropyNat.toNat m.1)))

/-- **Entropy conservation is proved**: the owners, in order. -/
theorem entropyConservation_proved : EntropyConservation :=
  ⟨⟨fun _ _ _ => Station.two_stages, fun _ _ _ => Station.weight_mirror,
    fun _ _ _ => Station.mirror_covariance, fun _ _ _ _ => Station.held_finest,
    fun _ _ _ _ => Station.finest_tower_family_pinned,
    fun _ _ _ _ => Station.finest_tower_pinned_iff_family,
    fun _ _ _ => Station.finest_tower_fam_half⟩,
  ⟨⟨Physics.CavityIsStation.rides_eq, Physics.CavityIsStation.heldFam_eq,
      Physics.CavityIsStation.drop_count, Physics.CavityIsStation.cavity_books,
      Station.cavity_fam_half⟩,
    ⟨Physics.TickIsStation.mirror_iff_conservation, Physics.TickIsStation.cov_ticks,
      Physics.HalfInstances.tick_half⟩,
    ⟨fun _ _ => Physics.InverseSquareFromTop.coincidences_by_cell,
      Physics.InverseSquareFromTop.law_from_top⟩,
    ⟨fun _ _ => Physics.FluidIsStation.books, Physics.FluidIsStation.momentum_whole,
      Physics.FieldFromTop.closed_budget_kept⟩,
    ⟨Physics.ShellFromTop.inv_fourOf, Physics.ShellFromTop.within_units,
      Physics.ShellFromTop.defect_eq, Physics.ShellFromTop.within_join_rest,
      Physics.ShellFromTop.law_from_top_shell⟩,
    ⟨EntropyNat.givesItsOwnPrimes_bijective, Station.number_lfta,
      fun _ _ => Physics.HalfInstances.number_half, riemannHypothesisWN_proved⟩,
    fun _ => CNFIsStation.complexity_instance⟩,
  ⟨fun _ => Station.price_books, fun _ => Station.price_heldFam_slot,
    fun _ => Station.price_fam_half, Station.levelOne_price⟩⟩

end InformationTheory
