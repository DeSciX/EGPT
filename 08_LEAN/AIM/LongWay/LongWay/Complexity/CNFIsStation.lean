-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.FromTheTop.StationPlanck
public import InformationTheory.Complexity.PPNP
public import InformationTheory.Isomorphisms.CNF.CNFAsEntropyNat

/-!
# A CNF formula is a count and its clauses are a station

A CNF formula over `k` variables is a list of clauses. Read as a station, it is a window whose
units are its clauses, one family, each clause weighing `k` (`clauseStation`). Across the Equiv on
the books (`cnfEquivEntropyNat`) it is a count of the source, and as a count it gives its own prime
record. The data are the formula and, for (K4), one budget `E` taken one level up; every weight and
every count below is computed from them.

(K1) THE CLAUSES' STATION. Its total is the formula's information content (`total_eq`, agreement
with `cnfInformationContent`, the owner); the full record (every clause occupied) is a lifted unit
(`full_mem`) and weighs the total (`full_weight`).

(K2) A SELECTION OF CLAUSES IS A SUB-FORMULA. A record over the clauses occupies a sub-list of them
(`subFormula`, `subFormula_sublist`), and its lifted weight is that sub-formula's information
content (`weight_subFormula`; for the record of a level-one object, `weight_select`).

(K3) CLAUSE BY CLAUSE IS CONDITIONAL ADDITIVITY. Over a cut of the window the information content
adds (`info_append`, from `TwoReadings.sum_append` at the station), record by record
(`weight_append_clauses`, `Station.weight_append` at this station; `info_subFormula_append`), at
every cut of the formula (`info_cut`) and over any number of parts (`info_flatten`). THE READING
COST: the tape `cnfAsProgram cnf` is `k + 2` cells of header plus the total of the TAPE STATION,
the same window of clauses, each weighing its encoded literals and its two separators
(`tapeStation`, `tape_length`); the tape adds over a cut with the header counted once
(`tape_append`); its time complexity is that length (`time_tape`, in
`Transport/Complexity/CNFIsStation.lean`: `timeComplexity_eq_length`, the owner, uses
`Classical.choice`). The tape's length is not `|cnf| × k`; no
equality between them is stated.

(K4) WHAT A BUDGET PINS AT A CLAUSE. For the budget "`E + k`" one level up, the selections holding
clause `i` are as many as the selections of weight `E` of the formula with clause `i` left out
(`held_clause`, `Station.held_finest` at this station); the two stages (`two_stages_clauses`) and
the books (`books`: the selections of weight `E`, times `E`, are the held numbers times `k`, added
over the clauses); at the whole budget each clause is held by half of all the selections
(`held_whole_clause`).

(K5) THE FORMULA AS A COUNT. `cnfToNat` is never zero (`cnfToNat_pos`), so every formula is a
positive count (`formulaCount`); the round trip read on the count (`count_roundTrip`, from
`cnfEquivEntropyNat_roundTrip`); its own prime record (`formulaRecord`, `EntropyNat.givesItsOwnPrimes`)
gives the formula back (`formula_from_record`); its price is the fold of its atoms' prices
(`formula_price`, from `EntropyNat.price_ownRecord`).

(K6) THE INSTANCE (`complexity_instance`): the conjunction of the above with the statement on the
books that P = NP (`P_eq_NP_info`, cited).

Lists, whole numbers and the source's counts; identities only; nothing divided.
-/

@[expose] public section

namespace InformationTheory
namespace CNFIsStation

open TwoReadings (sum sum_append sum_const_nsmul sum_congr_mem)
open Station (occ)
open EntropyOrder (logOne)

variable {k : ℕ}

/-! ## (K1) The clauses' station -/

/-- (K1) THE CLAUSES' STATION: the window is the formula's clauses, one family (`[0]`, the shape of
`Station.oneFamily`), each clause weighing `k`, what one clause costs to read. Defined directly:
`Station.oneFamily` weighs each unit one. -/
def clauseStation (cnf : SyntacticCNF k) : Station (Clause k) ℕ := ⟨cnf, fun _ => [0], fun _ => k⟩

/-- the clauses of a list, each weighing `k`, added: the list's information content -/
theorem sum_clauses (L : SyntacticCNF k) :
    sum (fun _ : Clause k => k) L = cnfInformationContent L := by
  rw [sum_const_nsmul, smul_eq_mul]; rfl

/-- (K1) AGREEMENT: the station's total is the formula's information content
(`cnfInformationContent`, the owner) -/
theorem total_eq (cnf : SyntacticCNF k) :
    (clauseStation cnf).total = cnfInformationContent cnf :=
  sum_clauses cnf

/-- the clauses' station read on another list of clauses is that list's station -/
theorem on_eq (cnf L : SyntacticCNF k) : (clauseStation cnf).on L = clauseStation L := rfl

/-- (K1) the full record, every clause occupied, is a lifted unit -/
theorem full_mem (cnf : SyntacticCNF k) :
    (clauseStation cnf).restrict (fun _ => true) ∈ (clauseStation cnf).lift.window :=
  Station.restrict_mem _ _

/-- (K1) the full record weighs the total: the formula's information content -/
theorem full_weight (cnf : SyntacticCNF k) :
    (clauseStation cnf).lift.weight ((clauseStation cnf).restrict fun _ => true)
      = cnfInformationContent cnf := by
  rw [Station.weight_restrict, List.filter_true]
  exact sum_clauses cnf

/-! ## (K2) A selection of clauses is a sub-formula -/

/-- (K2) the sub-formula a record selects: the clauses it occupies, in the formula's order -/
def subFormula (cnf : SyntacticCNF k) (p : List Bool) : SyntacticCNF k := occ cnf p

/-- (K2) the selected clauses are a sub-list of the formula -/
theorem subFormula_sublist (cnf : SyntacticCNF k) (p : List Bool) :
    (subFormula cnf p).Sublist cnf :=
  Station.occ_sublist cnf p

/-- (K2) a record's lifted weight is the information content of the sub-formula it selects -/
theorem weight_subFormula (cnf : SyntacticCNF k) (p : List Bool) :
    (clauseStation cnf).lift.weight p = cnfInformationContent (subFormula cnf p) := by
  show sum (fun _ : Clause k => k) (occ cnf p) = _
  exact sum_clauses _

/-- (K2) for a level-one object `φ` (a flip on every clause), the record's lifted weight is the
information content of the clauses `φ` keeps -/
theorem weight_select (cnf : SyntacticCNF k) (φ : Clause k → Bool) :
    (clauseStation cnf).lift.weight ((clauseStation cnf).restrict φ)
      = cnfInformationContent (cnf.filter φ) := by
  rw [Station.weight_restrict]
  exact sum_clauses _

/-! ## (K3) Clause by clause is conditional additivity -/

/-- (K3) over a cut of the window, the information content adds -/
theorem info_append (a b : SyntacticCNF k) :
    cnfInformationContent (a ++ b) = cnfInformationContent a + cnfInformationContent b := by
  rw [← sum_clauses, ← sum_clauses, ← sum_clauses]
  exact sum_append _ a b

/-- (K3) record by record: `Station.weight_append` at the clauses' station -/
theorem weight_append_clauses (a b : SyntacticCNF k) (p : List Bool) :
    (clauseStation (a ++ b)).lift.weight p
      = (clauseStation a).lift.weight (p.take a.length)
        + (clauseStation b).lift.weight (p.drop a.length) :=
  Station.weight_append (clauseStation (a ++ b)) a b p

/-- (K3) the sub-formula a record selects over a cut: the parts' information contents add -/
theorem info_subFormula_append (a b : SyntacticCNF k) (p : List Bool) :
    cnfInformationContent (subFormula (a ++ b) p)
      = cnfInformationContent (subFormula a (p.take a.length))
        + cnfInformationContent (subFormula b (p.drop a.length)) := by
  rw [← weight_subFormula, ← weight_subFormula, ← weight_subFormula]
  exact weight_append_clauses a b p

/-- (K3) at every cut of the formula -/
theorem info_cut (cnf : SyntacticCNF k) (n : ℕ) :
    cnfInformationContent cnf
      = cnfInformationContent (cnf.take n) + cnfInformationContent (cnf.drop n) := by
  rw [← info_append, List.take_append_drop]

/-- (K3) over any number of parts: the information content of the joined parts is the parts'
information contents added -/
theorem info_flatten : ∀ parts : List (SyntacticCNF k),
    cnfInformationContent parts.flatten = sum cnfInformationContent parts
  | [] => by
      show 0 * k = 0
      exact Nat.zero_mul k
  | a :: parts => by
      rw [List.flatten_cons, info_append, info_flatten parts]
      rfl

/-- (K3) THE TAPE STATION: the same window of clauses, one family, each clause weighing its tape:
its encoded literals and its two separators -/
def tapeStation (cnf : SyntacticCNF k) : Station (Clause k) ℕ :=
  ⟨cnf, fun _ => [0], fun c => (encodeClause c).length + 2⟩

/-- (K3) THE READING COST: the formula's tape is `k + 2` cells of header plus the tape station's
total -/
theorem tape_length : ∀ cnf : SyntacticCNF k,
    (cnfAsProgram cnf).length = (k + 2) + (tapeStation cnf).total
  | [] => by
      show (List.append (List.replicate k true) [false, false]).length = k + 2 + 0
      rw [List.append_eq, List.length_append, List.length_replicate]
      rfl
  | c :: cnf => by
      have ih : (encodeCNF cnf).length = (k + 2) + (tapeStation cnf).total := tape_length cnf
      show (encodeCNF (c :: cnf)).length
        = (k + 2) + (((encodeClause c).length + 2) + (tapeStation cnf).total)
      rw [encodeCNF_cons_length_identity, ih, List.append_eq, List.length_append]
      show (k + 2) + (tapeStation cnf).total + ((encodeClause c).length + 2)
        = (k + 2) + (((encodeClause c).length + 2) + (tapeStation cnf).total)
      rw [Nat.add_assoc, Nat.add_comm (tapeStation cnf).total]

/-- (K3) the tape adds over a cut, the header counted once -/
theorem tape_append (a b : SyntacticCNF k) :
    (cnfAsProgram (a ++ b)).length + (k + 2)
      = (cnfAsProgram a).length + (cnfAsProgram b).length := by
  rw [tape_length, tape_length, tape_length]
  show (k + 2) + sum (fun c : Clause k => (encodeClause c).length + 2) (a ++ b) + (k + 2)
    = ((k + 2) + sum (fun c : Clause k => (encodeClause c).length + 2) a)
      + ((k + 2) + sum (fun c : Clause k => (encodeClause c).length + 2) b)
  rw [sum_append]
  generalize k + 2 = H
  generalize sum (fun c : Clause k => (encodeClause c).length + 2) a = A
  generalize sum (fun c : Clause k => (encodeClause c).length + 2) b = B
  rw [← Nat.add_assoc H A B, Nat.add_assoc (H + A) B H, Nat.add_comm B H]

/-! ## (K4) What a budget pins at a clause -/

/-- (K4) WHAT THE BUDGET PINS AT A CLAUSE: for the budget "`E + k`" one level up, the selections
holding clause `i` are as many as the selections of weight `E` of the formula with clause `i` left
out (`Station.held_finest` at the clauses' station) -/
theorem held_clause (cnf : SyntacticCNF k) (E i : ℕ) (hi : i < cnf.length) :
    (clauseStation cnf).held ((clauseStation cnf).budget (E + k)) i
      = ((clauseStation (cnf.eraseIdx i)).lift.window.filter
          ((clauseStation (cnf.eraseIdx i)).budget E)).length :=
  Station.held_finest (clauseStation cnf) E i cnf[i] (List.getElem?_eq_getElem hi)

/-- (K4) THE TWO STAGES at the clauses' station, for the budget "`E`" -/
theorem two_stages_clauses (cnf : SyntacticCNF k) (E : ℕ) :
    (clauseStation cnf).lift.lift.weight
        ((clauseStation cnf).lift.restrict ((clauseStation cnf).budget E))
      = sum (fun x => (clauseStation cnf).held ((clauseStation cnf).budget E) x.1 • k)
          ((List.range cnf.length).zip cnf) :=
  Station.two_stages (clauseStation cnf) ((clauseStation cnf).budget E)

/-- (K4) THE BOOKS: the selections of weight `E`, times `E`, are the held numbers times `k`, added
over the clauses -/
theorem books (cnf : SyntacticCNF k) (E : ℕ) :
    ((clauseStation cnf).lift.window.filter ((clauseStation cnf).budget E)).length • E
      = sum (fun x => (clauseStation cnf).held ((clauseStation cnf).budget E) x.1 • k)
          ((List.range cnf.length).zip cnf) := by
  have h := two_stages_clauses cnf E
  rw [Station.weight_restrict] at h
  have hl : sum (clauseStation cnf).lift.weight
      ((clauseStation cnf).lift.window.filter ((clauseStation cnf).budget E))
      = ((clauseStation cnf).lift.window.filter ((clauseStation cnf).budget E)).length • E := by
    rw [← sum_const_nsmul]
    exact sum_congr_mem _ _ _ (fun p hp => of_decide_eq_true (List.mem_filter.mp hp).2)
  rw [hl] at h
  exact h

/-- (K4) THE WHOLE BUDGET: each clause is held by half of all the selections -/
theorem held_whole_clause (cnf : SyntacticCNF k) (i : ℕ) (hi : i < cnf.length) :
    2 * (clauseStation cnf).held (fun _ => true) i = 2 ^ cnf.length :=
  Station.held_whole (clauseStation cnf) i hi

/-! ## (K5) The formula as a count -/

/-- (K5) the formula's count is never zero: its list encoding is never empty -/
theorem cnfToNat_pos (cnf : SyntacticCNF k) : 0 < cnfToNat cnf := by
  show 0 < listBoolToNat (polynomialListToList (cnfToPolySystem cnf))
  cases cnfToPolySystem cnf with
  | nil => exact Nat.succ_pos _
  | cons p ps => exact Nat.succ_pos _

/-- (K5) THE FORMULA AS A POSITIVE COUNT, across `cnfEquivEntropyNat` -/
def formulaCount (cnf : SyntacticCNF k) : PosEntropyNat :=
  ⟨(cnfEquivEntropyNat k cnf).val, by
    show 0 < EntropyNat.toNat (EntropyNat.ofNat (cnfToNat cnf))
    rw [EntropyNat.ofNat_toNat]
    exact cnfToNat_pos cnf⟩

/-- (K5) the round trip read on the count (`cnfEquivEntropyNat_roundTrip`, the owner) -/
theorem count_roundTrip (cnf : SyntacticCNF k) :
    cnfFromNat k (EntropyNat.toNat (formulaCount cnf).1) = cnf :=
  cnfEquivEntropyNat_roundTrip cnf

/-- (K5) the formula's own prime record (`EntropyNat.givesItsOwnPrimes`, the owner) -/
def formulaRecord (cnf : SyntacticCNF k) : SourceRecord :=
  EntropyNat.givesItsOwnPrimes (formulaCount cnf)

/-- (K5) THE FORMULA FROM ITS OWN PRIME RECORD: join the record, read the count, decode -/
theorem formula_from_record (cnf : SyntacticCNF k) :
    cnfFromNat k (EntropyNat.toNat (EntropyNat.joinRecord (formulaRecord cnf).1)) = cnf := by
  have h : EntropyNat.joinRecord (formulaRecord cnf).1 = (formulaCount cnf).1 :=
    congrArg Subtype.val (EntropyNat.givesItsOwnPrimes.symm_apply_apply (formulaCount cnf))
  rw [h]
  exact count_roundTrip cnf

/-- (K5) THE FORMULA'S PRICE is the fold of its atoms' prices (`EntropyNat.price_ownRecord`) -/
theorem formula_price (cnf : SyntacticCNF k) :
    EntropyNat.price (formulaCount cnf)
      = ((EntropyNat.ownRecord (formulaCount cnf).1).pmap
          (fun a ha => EntropyNat.price ⟨a, ha⟩)
          (fun a ha => EntropyNat.atom_pos (EntropyNat.ownRecord_atoms _ a ha))).foldr
          log_add logOne :=
  EntropyNat.price_ownRecord (formulaCount cnf)

/-! ## (K6) The instance, bundled -/

/-- (K6) THE COMPLEXITY INSTANCE. The class's books at the clauses' station: the total is the
information content; it adds at every cut and record by record; the tape is the header plus the
tape station's total; what the budget "`E + k`" pins at a clause, the books at the budget "`E`",
and the whole budget; the formula as a positive count, given back by its own prime record, priced
by the fold over its atoms. The last conjunct is the statement on the books that P = NP
(`P_eq_NP_info`, cited). -/
theorem complexity_instance (cnf : SyntacticCNF k) (E : ℕ) :
    (clauseStation cnf).total = cnfInformationContent cnf
    ∧ (∀ p : List Bool,
        (clauseStation cnf).lift.weight p = cnfInformationContent (subFormula cnf p))
    ∧ (∀ n : ℕ, cnfInformationContent cnf
        = cnfInformationContent (cnf.take n) + cnfInformationContent (cnf.drop n))
    ∧ (cnfAsProgram cnf).length = (k + 2) + (tapeStation cnf).total
    ∧ (∀ i, i < cnf.length →
        (clauseStation cnf).held ((clauseStation cnf).budget (E + k)) i
          = ((clauseStation (cnf.eraseIdx i)).lift.window.filter
              ((clauseStation (cnf.eraseIdx i)).budget E)).length)
    ∧ ((clauseStation cnf).lift.window.filter ((clauseStation cnf).budget E)).length • E
        = sum (fun x => (clauseStation cnf).held ((clauseStation cnf).budget E) x.1 • k)
            ((List.range cnf.length).zip cnf)
    ∧ (∀ i, i < cnf.length → 2 * (clauseStation cnf).held (fun _ => true) i = 2 ^ cnf.length)
    ∧ cnfFromNat k (EntropyNat.toNat (EntropyNat.joinRecord (formulaRecord cnf).1)) = cnf
    ∧ EntropyNat.price (formulaCount cnf)
        = ((EntropyNat.ownRecord (formulaCount cnf).1).pmap
            (fun a ha => EntropyNat.price ⟨a, ha⟩)
            (fun a ha => EntropyNat.atom_pos (EntropyNat.ownRecord_atoms _ a ha))).foldr
            log_add logOne
    ∧ P = NP :=
  ⟨total_eq cnf, weight_subFormula cnf, info_cut cnf, tape_length cnf,
    fun i hi => held_clause cnf E i hi, books cnf E, fun i hi => held_whole_clause cnf i hi,
    formula_from_record cnf, formula_price cnf, P_eq_NP_info⟩

end CNFIsStation
end InformationTheory
