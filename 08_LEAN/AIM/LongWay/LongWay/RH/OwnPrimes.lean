-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.EntropyNumber.LFTA

/-!
# A count gives its own primes

A level-0 number of the source is a count: a path of units (`EntropyNat`, a list of trues).
Its record is a multiset of atoms: any number of rides on each atom. The whole space of ride
assignments is listed first, from the count's own budget, and the record is the one
arrangement in it whose join is the count.

1. **The join** (`masses k b`, the source's own product `mul`): `toNat (masses k b) = toNat k * toNat b`.
2. **The labels** of a count `m` (`labels m`): the counts of `m` units down to two units.
3. **The space** (`space L n`): every assignment of rides `0..n` to the labels `L`; its `join`
   takes each label as many times as its rides and joins them by `masses`. No test is run.
4. **The arrangements** (`arrangements L m`): the assignments of the space whose join is `m`.
5. **The atom** (`Atom m`): at least two units, and one arrangement only over its labels.
   The tie: `Atom m ↔ Nat.Prime (toNat m)`.
6. **The step** (`arrangements_step_parts`, `arrangements_step_leaves`): for the first label `a`,
   an arrangement of `m` either leaves `a` (an arrangement of `m` over the rest) or rides `a` once
   more (`m` is `a` masses of `b`, and it is an arrangement of `b`): an identity on the listing's
   length, the shape of `Further/OneBudget.lean` `omega_cons` on the source.
7. **One arrangement** (`one_arrangement`): over its own atoms a positive count has exactly one
   arrangement, from the step alone; the one descent is `exists_atom_dvd`.
8. **The owner** (`EntropyNat.givesItsOwnPrimes : PosEntropyNat ≃ SourceRecord`).

No definition here uses fuel, a clock, a sieve, a search in turn, a remainder or a division.
No statement uses `Classical.choice`.
-/

@[expose] public section

set_option linter.unusedSimpArgs false
set_option linter.unnecessarySimpa false
set_option linter.unnecessarySeqFocus false
set_option linter.style.emptyLine false
set_option linter.style.header false
set_option linter.style.longLine false
set_option linter.style.longFile 0
set_option linter.style.show false
set_option linter.style.whitespace false
set_option linter.style.lambdaSyntax false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedVariables false
set_option linter.unusedFintypeInType false
set_option linter.unusedDecidableInType false

namespace InformationTheory

namespace EntropyNat

/-- two counts of the same length are one count (`entropyNatEquivNat` is injective) -/
theorem eq_of_toNat_eq {a b : EntropyNat} (h : toNat a = toNat b) : a = b :=
  entropyNatEquivNat.injective h

/-! ### (P1) The join -/

/-- **THE JOIN.** `k` equal masses of `b`: the path of `b` joined `k` times, the source's own
product (`mul b k`). -/
def masses (k b : EntropyNat) : EntropyNat := mul b k

theorem toNat_masses (k b : EntropyNat) : toNat (masses k b) = toNat k * toNat b := by
  rw [masses, toNat_mul, Nat.mul_comm]

/-- The join of a list of counts: each entry's masses of the join of the rest; one unit for
the empty list. -/
def joinRecord (L : List EntropyNat) : EntropyNat := L.foldr masses (ofNat 1)

theorem toNat_joinRecord : ∀ L : List EntropyNat, toNat (joinRecord L) = (L.map toNat).prod
  | [] => ofNat_toNat 1
  | a :: L => by
    show toNat (masses a (joinRecord L)) = _
    rw [toNat_masses, toNat_joinRecord L, List.map_cons, List.prod_cons]

/-! ### (R1) The labels, (R2) the space, (R3) the arrangements -/

/-- **THE LABELS** of a count `m`: the counts of `m` units down to two units. -/
def labels (m : EntropyNat) : List EntropyNat :=
  ((List.range' 2 (toNat m - 1)).map ofNat).reverse

/-- **THE SPACE**: every assignment of rides `0..n` to the labels `L` (the lifted cavity). -/
def space : List EntropyNat → ℕ → List (List ℕ)
  | [], _ => [[]]
  | _ :: L, n => (List.range (n + 1)).flatMap (fun r => (space L n).map (r :: ·))

/-- The labels of an assignment, each taken as many times as its rides. -/
def expand : List EntropyNat → List ℕ → List EntropyNat
  | a :: L, r :: rs => List.replicate r a ++ expand L rs
  | _, _ => []

/-- **THE JOIN OF AN ASSIGNMENT**: its labels, each taken as many times as its rides, joined by
`masses`. -/
def join (L : List EntropyNat) (rs : List ℕ) : EntropyNat := joinRecord (expand L rs)

/-- The assignments of `space L n` whose join is `m`. -/
def arrangementsIn (L : List EntropyNat) (n : ℕ) (m : EntropyNat) : List (List ℕ) :=
  (space L n).filter (fun rs => decide (join L rs = m))

/-- **THE ARRANGEMENTS OF THE COUNT** `m` over the labels `L`: the assignments of the space,
rides bounded by the units of `m`, whose join is `m`. -/
def arrangements (L : List EntropyNat) (m : EntropyNat) : List (List ℕ) :=
  arrangementsIn L (toNat m) m

/-! ### (R4) The atom, by the count -/

/-- **THE ATOM.** A count of at least two units with one arrangement only over its labels. -/
def Atom (m : EntropyNat) : Prop :=
  2 ≤ toNat m ∧ (arrangements (labels m) m).length = 1

instance (m : EntropyNat) : Decidable (Atom m) := inferInstanceAs (Decidable (_ ∧ _))

/-- **THE ATOMS OF A BUDGET**: the labels of `m` that are atoms. -/
def atoms (m : EntropyNat) : List EntropyNat := (labels m).filter (fun a => decide (Atom a))

/-! ### Reading the definitions -/

/-- the run `2, …, n` (choice-free form) -/
theorem mem_range'_two (i n : ℕ) : i ∈ List.range' 2 (n - 1) ↔ 2 ≤ i ∧ i ≤ n := by
  rw [List.mem_range'_1]
  cases n with
  | zero =>
    rw [Nat.zero_sub]
    constructor
    · intro h; exact absurd h.2 (Nat.not_lt.2 h.1)
    · intro h; exact absurd (Nat.le_trans h.1 h.2) (by decide)
  | succ k =>
    rw [Nat.add_sub_cancel]
    constructor
    · intro h; exact ⟨h.1, by omega⟩
    · intro h; exact ⟨h.1, by omega⟩

theorem mem_labels (m x : EntropyNat) : x ∈ labels m ↔ 2 ≤ toNat x ∧ toNat x ≤ toNat m := by
  unfold labels
  rw [List.mem_reverse, List.mem_map]
  constructor
  · rintro ⟨i, hi, rfl⟩
    rw [mem_range'_two] at hi
    rw [ofNat_toNat]
    exact hi
  · intro h
    exact ⟨toNat x, (mem_range'_two _ _).2 h, toNat_ofNat x⟩

/-- a filter that keeps nothing is empty (choice-free form) -/
theorem filter_eq_nil_of {α : Type} (p : α → Bool) :
    ∀ (l : List α), (∀ x ∈ l, ¬ p x = true) → l.filter p = []
  | [], _ => rfl
  | x :: l, h => by
    rw [List.filter_cons_of_neg (h x List.mem_cons_self),
      filter_eq_nil_of p l (fun y hy => h y (List.mem_cons_of_mem _ hy))]

/-- the run `s, s+1, …` is strictly increasing (choice-free form) -/
theorem pairwise_lt_range'_C : ∀ (s n : ℕ), List.Pairwise (· < ·) (List.range' s n)
  | _, 0 => List.Pairwise.nil
  | s, n + 1 => by
    rw [List.range'_succ, List.pairwise_cons]
    refine ⟨fun j hj => ?_, pairwise_lt_range'_C (s + 1) n⟩
    rw [List.mem_range'_1] at hj
    omega

theorem labels_desc (m : EntropyNat) :
    List.Pairwise (fun a b => toNat b < toNat a) (labels m) := by
  unfold labels
  rw [List.pairwise_reverse, List.pairwise_map]
  refine (pairwise_lt_range'_C 2 (toNat m - 1)).imp ?_
  intro i j h
  rw [ofNat_toNat, ofNat_toNat]
  exact h

/-- a count of at least two units heads its own labels -/
theorem labels_cons (m : EntropyNat) (hm : 2 ≤ toNat m) :
    ∃ L, labels m = m :: L ∧ ∀ x ∈ L, 2 ≤ toNat x ∧ toNat x < toNat m := by
  have hd := labels_desc m
  have hmem : m ∈ labels m := (mem_labels m m).2 ⟨hm, Nat.le_refl _⟩
  cases hL : labels m with
  | nil => rw [hL] at hmem; exact absurd hmem List.not_mem_nil
  | cons y L =>
    rw [hL] at hd hmem
    rw [List.pairwise_cons] at hd
    have hy : y ∈ labels m := by rw [hL]; exact List.mem_cons_self
    have hy2 := (mem_labels m y).1 hy
    have hym : y = m := by
      rcases List.mem_cons.1 hmem with h | h
      · exact h.symm
      · have := hd.1 m h
        omega
    subst hym
    refine ⟨L, rfl, fun x hx => ⟨?_, hd.1 x hx⟩⟩
    have : x ∈ labels y := by rw [hL]; exact List.mem_cons_of_mem _ hx
    exact ((mem_labels y x).1 this).1

theorem mem_space : ∀ (L : List EntropyNat) (n : ℕ) (rs : List ℕ),
    rs.length = L.length → (∀ r ∈ rs, r ≤ n) → rs ∈ space L n
  | [], n, [], _, _ => List.mem_singleton_self _
  | [], n, _ :: _, h, _ => absurd h (Nat.succ_ne_zero _)
  | _ :: L, n, [], h, _ => absurd h.symm (Nat.succ_ne_zero _)
  | a :: L, n, r :: rs, h, hr => by
    replace h : rs.length = L.length := Nat.succ.inj h
    show r :: rs ∈ (List.range (n + 1)).flatMap (fun r => (space L n).map (r :: ·))
    rw [List.mem_flatMap]
    refine ⟨r, List.mem_range.2 (Nat.lt_succ_of_le (hr r List.mem_cons_self)), ?_⟩
    exact List.mem_map.2 ⟨rs, mem_space L n rs h (fun x hx => hr x (List.mem_cons_of_mem _ hx)), rfl⟩

theorem mem_expand : ∀ (L : List EntropyNat) (rs : List ℕ), ∀ x ∈ expand L rs, x ∈ L
  | a :: L, r :: rs, x, hx => by
    rcases List.mem_append.1 hx with h | h
    · exact (List.eq_of_mem_replicate h) ▸ List.mem_cons_self
    · exact List.mem_cons_of_mem _ (mem_expand L rs x h)
  | [], _, x, hx => absurd hx List.not_mem_nil
  | _ :: _, [], x, hx => absurd hx List.not_mem_nil

theorem toNat_join_cons (a : EntropyNat) (L : List EntropyNat) (r : ℕ) (rs : List ℕ) :
    toNat (join (a :: L) (r :: rs)) = toNat a ^ r * toNat (join L rs) := by
  unfold join
  rw [toNat_joinRecord, toNat_joinRecord]
  show ((List.replicate r a ++ expand L rs).map toNat).prod = _
  rw [List.map_append, List.prod_append, List.map_replicate, List.prod_replicate]

theorem toNat_join_pos (L : List EntropyNat) (hL : ∀ x ∈ L, 1 ≤ toNat x) (rs : List ℕ) :
    1 ≤ toNat (join L rs) := by
  unfold join
  rw [toNat_joinRecord]
  show 0 < _
  apply List.prod_pos
  intro x hx
  obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
  exact hL y (mem_expand L rs y hy)

theorem join_eq_iff (L : List EntropyNat) (rs : List ℕ) (m : EntropyNat) :
    join L rs = m ↔ toNat (join L rs) = toNat m :=
  ⟨fun h => h ▸ rfl, eq_of_toNat_eq⟩

theorem mem_arrangementsIn (L : List EntropyNat) (n : ℕ) (m : EntropyNat) (rs : List ℕ) :
    rs ∈ arrangementsIn L n m ↔ rs ∈ space L n ∧ join L rs = m := by
  unfold arrangementsIn
  rw [List.mem_filter, decide_eq_true_iff]

/-! ### (R6) The step: leave the first label, or ride it once more -/

/-- the arrangements of `m` over `a :: L` with `r` rides on `a` -/
def ridesOn (a : EntropyNat) (L : List EntropyNat) (n r : ℕ) (m : EntropyNat) : ℕ :=
  ((space L n).filter (fun rs => decide (join (a :: L) (r :: rs) = m))).length

theorem length_arrangementsIn_cons (a : EntropyNat) (L : List EntropyNat) (n : ℕ)
    (m : EntropyNat) :
    (arrangementsIn (a :: L) n m).length =
      ((List.range (n + 1)).map (fun r => ridesOn a L n r m)).sum := by
  unfold arrangementsIn
  show (List.filter _ ((List.range (n + 1)).flatMap (fun r => (space L n).map (r :: ·)))).length = _
  rw [List.filter_flatMap, List.length_flatMap]
  congr 1
  apply List.map_congr_left
  intro r _
  rw [List.filter_map, List.length_map]
  rfl

theorem ridesOn_zero (a : EntropyNat) (L : List EntropyNat) (n : ℕ) (m : EntropyNat) :
    ridesOn a L n 0 m = (arrangementsIn L n m).length := rfl

theorem ridesOn_succ (a : EntropyNat) (L : List EntropyNat) (n r : ℕ) (b m : EntropyNat)
    (ha : 0 < toNat a) (hm : toNat m = toNat a * toNat b) :
    ridesOn a L n (r + 1) m = ridesOn a L n r b := by
  unfold ridesOn
  congr 1
  apply List.filter_congr
  intro rs _
  apply decide_eq_decide.2
  rw [join_eq_iff, join_eq_iff, toNat_join_cons, toNat_join_cons, hm, Nat.pow_succ,
    Nat.mul_comm (toNat a ^ r) (toNat a), Nat.mul_assoc]
  exact ⟨Nat.eq_of_mul_eq_mul_left ha, fun h => by rw [h]⟩

theorem ridesOn_succ_none (a : EntropyNat) (L : List EntropyNat) (n r : ℕ) (m : EntropyNat)
    (h : ¬ toNat a ∣ toNat m) : ridesOn a L n (r + 1) m = 0 := by
  unfold ridesOn
  rw [filter_eq_nil_of _ _ (fun rs _ hrs => ?_)]
  · rfl
  rw [decide_eq_true_iff, join_eq_iff, toNat_join_cons, Nat.pow_succ,
    Nat.mul_comm (toNat a ^ r) (toNat a), Nat.mul_assoc] at hrs
  exact h ⟨_, hrs.symm⟩

theorem ridesOn_top (a : EntropyNat) (L : List EntropyNat) (n : ℕ) (b : EntropyNat)
    (ha : 2 ≤ toNat a) (hL : ∀ x ∈ L, 1 ≤ toNat x) (hb : toNat b ≤ n) :
    ridesOn a L n n b = 0 := by
  unfold ridesOn
  rw [filter_eq_nil_of _ _ (fun rs _ hrs => ?_)]
  · rfl
  rw [decide_eq_true_iff, join_eq_iff, toNat_join_cons] at hrs
  have h1 := toNat_join_pos L hL rs
  have h2 : 2 ^ n ≤ toNat a ^ n := Nat.pow_le_pow_left ha n
  have h3 : n < 2 ^ n := Nat.lt_two_pow_self
  have h4 : toNat a ^ n ≤ toNat a ^ n * toNat (join L rs) := Nat.le_mul_of_pos_right _ h1
  omega

/-- **THE STEP, RIDING ONCE MORE.** When `m` is `a` masses of `b`, the arrangements of `m` over
`a :: L` are those that leave `a` (the arrangements of `m` over `L`) and those that ride `a`
once more (the arrangements of `b` over `a :: L`). -/
theorem arrangements_step_parts (a : EntropyNat) (L : List EntropyNat) (n : ℕ)
    (ha : 2 ≤ toNat a) (hL : ∀ x ∈ L, 1 ≤ toNat x) (m b : EntropyNat)
    (hm : toNat m = toNat a * toNat b) (hb : toNat b ≤ n) :
    (arrangementsIn (a :: L) n m).length =
      (arrangementsIn L n m).length + (arrangementsIn (a :: L) n b).length := by
  have e1 : ((List.range (n + 1)).map (fun r => ridesOn a L n r m)).sum =
      ridesOn a L n 0 m + ((List.range n).map (fun r => ridesOn a L n (r + 1) m)).sum := by
    rw [List.range_succ_eq_map, List.map_cons, List.sum_cons, List.map_map]
    rfl
  have e2 : ((List.range (n + 1)).map (fun r => ridesOn a L n r b)).sum =
      ((List.range n).map (fun r => ridesOn a L n r b)).sum + ridesOn a L n n b := by
    rw [List.range_succ, List.map_append, List.sum_append, List.map_singleton, List.sum_singleton]
  rw [length_arrangementsIn_cons, length_arrangementsIn_cons, e1, e2,
    ridesOn_top a L n b ha hL hb, Nat.add_zero, ridesOn_zero]
  congr 1
  apply congrArg List.sum
  apply List.map_congr_left
  intro r _
  exact ridesOn_succ a L n r b m (by omega) hm

/-- **THE STEP, LEAVING.** When `m` is not `a` masses of any count, the arrangements of `m` over
`a :: L` are the arrangements of `m` over `L`. -/
theorem arrangements_step_leaves (a : EntropyNat) (L : List EntropyNat) (n : ℕ)
    (m : EntropyNat) (h : ¬ toNat a ∣ toNat m) :
    (arrangementsIn (a :: L) n m).length = (arrangementsIn L n m).length := by
  rw [length_arrangementsIn_cons, List.range_succ_eq_map, List.map_cons, List.sum_cons,
    ridesOn_zero, List.map_map]
  have : ((List.range n).map ((fun r => ridesOn a L n r m) ∘ Nat.succ)).sum = 0 := by
    apply List.sum_eq_zero
    intro x hx
    obtain ⟨r, _, rfl⟩ := List.mem_map.1 hx
    exact ridesOn_succ_none a L n r m h
  rw [this, Nat.add_zero]

/-- leaving the first label never adds arrangements -/
theorem arrangements_step_le (a : EntropyNat) (L : List EntropyNat) (n : ℕ)
    (ha : 2 ≤ toNat a) (hL : ∀ x ∈ L, 1 ≤ toNat x) (m : EntropyNat) (hmn : toNat m ≤ n) :
    (arrangementsIn L n m).length ≤ (arrangementsIn (a :: L) n m).length := by
  by_cases h : toNat a ∣ toNat m
  · obtain ⟨c, hc⟩ := h
    have hcm : c ≤ toNat m := by
      rcases Nat.eq_zero_or_pos c with h0 | h0
      · omega
      · rw [hc]; exact Nat.le_mul_of_pos_left c (by omega)
    rw [arrangements_step_parts a L n ha hL m (ofNat c) (by rw [ofNat_toNat]; exact hc)
      (by rw [ofNat_toNat]; omega)]
    exact Nat.le_add_right _ _
  · rw [arrangements_step_leaves a L n m h]

/-! ### The one-unit count, and the empty label list -/

theorem arrangementsIn_nil_one (n : ℕ) (m : EntropyNat) (hm : toNat m = 1) :
    (arrangementsIn [] n m).length = 1 := by
  have h : join [] [] = m := eq_of_toNat_eq (by rw [hm]; rfl)
  show (List.filter (fun rs => decide (join [] rs = m)) [[]]).length = 1
  rw [List.filter_cons_of_pos (by rw [decide_eq_true_iff]; exact h)]
  rfl

theorem arrangementsIn_nil_ne (n : ℕ) (m : EntropyNat) (hm : toNat m ≠ 1) :
    (arrangementsIn [] n m).length = 0 := by
  show (List.filter (fun rs => decide (join [] rs = m)) [[]]).length = 0
  rw [List.filter_cons_of_neg (by rw [decide_eq_true_iff]; intro h; apply hm; rw [← h]; rfl)]
  rfl

/-- one unit has one arrangement over any labels of at least two units: none ridden -/
theorem arrangementsIn_unit : ∀ (L : List EntropyNat), (∀ x ∈ L, 2 ≤ toNat x) →
    ∀ (n : ℕ) (u : EntropyNat), toNat u = 1 → (arrangementsIn L n u).length = 1
  | [], _, n, u, hu => arrangementsIn_nil_one n u hu
  | a :: L, hL, n, u, hu => by
    have ha := hL a List.mem_cons_self
    rw [arrangements_step_leaves a L n u (by
      rw [hu]; intro h; have := Nat.le_of_dvd Nat.one_pos h; omega)]
    exact arrangementsIn_unit L (fun x hx => hL x (List.mem_cons_of_mem _ hx)) n u hu

/-! ### The tie, from the step -/

/-- a count of prime length has one arrangement over strictly decreasing labels that hold it,
none over labels that do not -/
theorem arrangementsIn_prime : ∀ (L : List EntropyNat), (∀ x ∈ L, 2 ≤ toNat x) →
    List.Pairwise (fun a b => toNat b < toNat a) L → ∀ (n : ℕ) (m : EntropyNat),
    Nat.Prime (toNat m) → toNat m ≤ n →
    (m ∈ L → (arrangementsIn L n m).length = 1) ∧ (m ∉ L → (arrangementsIn L n m).length = 0)
  | [], _, _, n, m, hp, _ =>
    ⟨fun h => absurd h List.not_mem_nil,
      fun _ => arrangementsIn_nil_ne n m (by have := hp.two_le; omega)⟩
  | a :: L, hL, hd, n, m, hp, hmn => by
    rw [List.pairwise_cons] at hd
    have hL' : ∀ x ∈ L, 2 ≤ toNat x := fun x hx => hL x (List.mem_cons_of_mem _ hx)
    have hL1 : ∀ x ∈ L, 1 ≤ toNat x := fun x hx => by have := hL' x hx; omega
    have ha := hL a List.mem_cons_self
    have ih := arrangementsIn_prime L hL' hd.2 n m hp hmn
    by_cases h : toNat a ∣ toNat m
    · have ham : toNat a = toNat m := by
        rcases hp.eq_one_or_self_of_dvd _ h with h1 | h1
        · omega
        · exact h1
      have hmL : m ∉ L := fun hm => by have := hd.1 m hm; omega
      rw [arrangements_step_parts a L n ha hL1 m (ofNat 1) (by rw [ofNat_toNat, Nat.mul_one, ham])
        (by rw [ofNat_toNat]; omega), ih.2 hmL, arrangementsIn_unit (a :: L) hL n (ofNat 1) (ofNat_toNat 1)]
      refine ⟨fun _ => rfl, fun hn => absurd (List.mem_cons.2 (Or.inl (eq_of_toNat_eq ham).symm)) hn⟩
    · rw [arrangements_step_leaves a L n m h]
      have hne : m ≠ a := fun e => h (e ▸ Nat.dvd_refl _)
      refine ⟨fun hm => ih.1 ((List.mem_cons.1 hm).resolve_left hne), fun hm => ih.2 (fun h' => hm (List.mem_cons_of_mem _ h'))⟩

/-- a count over labels that hold it has an arrangement -/
theorem arrangementsIn_pos_one : ∀ (L : List EntropyNat), (∀ x ∈ L, 2 ≤ toNat x) →
    ∀ (n : ℕ) (c : EntropyNat), c ∈ L → toNat c ≤ n → 1 ≤ (arrangementsIn L n c).length
  | [], _, _, _, h, _ => absurd h List.not_mem_nil
  | a :: L, hL, n, c, hc, hcn => by
    have hL1 : ∀ x ∈ L, 1 ≤ toNat x := fun x hx => by
      have := hL x (List.mem_cons_of_mem _ hx); omega
    have ha := hL a List.mem_cons_self
    by_cases hac : a = c
    · subst hac
      rw [arrangements_step_parts a L n ha hL1 a (ofNat 1) (by rw [ofNat_toNat, Nat.mul_one])
        (by rw [ofNat_toNat]; omega), arrangementsIn_unit (a :: L) hL n (ofNat 1) (ofNat_toNat 1)]
      omega
    · have hc' : c ∈ L := (List.mem_cons.1 hc).resolve_left (fun e => hac e.symm)
      exact Nat.le_trans
        (arrangementsIn_pos_one L (fun x hx => hL x (List.mem_cons_of_mem _ hx)) n c hc' hcn)
        (arrangements_step_le a L n ha hL1 c hcn)

/-- a count that is `e` masses of `c`, both labels, has an arrangement -/
theorem arrangementsIn_pos_two : ∀ (L : List EntropyNat), (∀ x ∈ L, 2 ≤ toNat x) →
    ∀ (n : ℕ) (m e c : EntropyNat), e ∈ L → c ∈ L → toNat m = toNat e * toNat c →
    toNat m ≤ n → 1 ≤ (arrangementsIn L n m).length
  | [], _, _, _, _, _, h, _, _, _ => absurd h List.not_mem_nil
  | a :: L, hL, n, m, e, c, he, hc, hm, hmn => by
    have hL' : ∀ x ∈ L, 2 ≤ toNat x := fun x hx => hL x (List.mem_cons_of_mem _ hx)
    have hL1 : ∀ x ∈ L, 1 ≤ toNat x := fun x hx => by have := hL' x hx; omega
    have ha := hL a List.mem_cons_self
    have he2 := hL e he
    have hc2 := hL c hc
    have hcm : toNat c ≤ toNat m := by rw [hm]; exact Nat.le_mul_of_pos_left _ (by omega)
    have hem : toNat e ≤ toNat m := by rw [hm]; exact Nat.le_mul_of_pos_right _ (by omega)
    by_cases hae : a = e
    · subst hae
      rw [arrangements_step_parts a L n ha hL1 m c hm (by omega)]
      have := arrangementsIn_pos_one (a :: L) hL n c hc (by omega)
      omega
    · by_cases hac : a = c
      · subst hac
        rw [arrangements_step_parts a L n ha hL1 m e (by rw [hm, Nat.mul_comm]) (by omega)]
        have := arrangementsIn_pos_one (a :: L) hL n e he (by omega)
        omega
      · have he' : e ∈ L := (List.mem_cons.1 he).resolve_left (fun x => hae x.symm)
        have hc' : c ∈ L := (List.mem_cons.1 hc).resolve_left (fun x => hac x.symm)
        exact Nat.le_trans (arrangementsIn_pos_two L hL' n m e c he' hc' hm hmn)
          (arrangements_step_le a L n ha hL1 m hmn)

/-- **THE TIE:** an atom of the source is a count whose length is prime. -/
theorem atom_iff_prime (m : EntropyNat) : Atom m ↔ Nat.Prime (toNat m) := by
  constructor
  · rintro ⟨h2, h1⟩
    obtain ⟨L, hL, hLm⟩ := labels_cons m h2
    have hL2 : ∀ x ∈ L, 2 ≤ toNat x := fun x hx => (hLm x hx).1
    have hL1 : ∀ x ∈ L, 1 ≤ toNat x := fun x hx => by have := (hLm x hx).1; omega
    have hall : ∀ x ∈ m :: L, 2 ≤ toNat x := by
      intro x hx
      rcases List.mem_cons.1 hx with rfl | hx
      · exact h2
      · exact hL2 x hx
    unfold arrangements at h1
    rw [hL, arrangements_step_parts m L (toNat m) h2 hL1 m (ofNat 1)
      (by rw [ofNat_toNat, Nat.mul_one]) (by rw [ofNat_toNat]; omega),
      arrangementsIn_unit (m :: L) hall _ (ofNat 1) (ofNat_toNat 1)] at h1
    have memL : ∀ x : ℕ, 2 ≤ x → x < toNat m → ofNat x ∈ L := by
      intro x hx1 hx2
      have hmem := (mem_labels m (ofNat x)).2
        ⟨by rw [ofNat_toNat]; exact hx1, by rw [ofNat_toNat]; omega⟩
      rw [hL] at hmem
      rcases List.mem_cons.1 hmem with h | h
      · exfalso
        have := congrArg toNat h
        rw [ofNat_toNat] at this
        omega
      · exact h
    rw [Nat.prime_def]
    refine ⟨h2, fun e he => ?_⟩
    obtain ⟨c, hc⟩ := he
    rcases Nat.lt_or_ge e 2 with he2 | he2
    · rcases Nat.eq_zero_or_pos e with h0 | h0
      · rw [h0, Nat.zero_mul] at hc; omega
      · left; omega
    · rcases Nat.lt_or_ge e (toNat m) with hem | hem
      · exfalso
        have hc2 : 2 ≤ c := by
          rcases Nat.lt_or_ge c 2 with hc2 | hc2
          · rcases Nat.lt_or_ge c 1 with h0 | h0
            · have : c = 0 := by omega
              rw [this, Nat.mul_zero] at hc; omega
            · have : c = 1 := by omega
              rw [this, Nat.mul_one] at hc; omega
          · exact hc2
        have hcm : c < toNat m := by
          have : 2 * c ≤ e * c := Nat.mul_le_mul_right c he2
          omega
        have := arrangementsIn_pos_two L hL2 (toNat m) m (ofNat e) (ofNat c) (memL e he2 hem)
          (memL c hc2 hcm) (by rw [ofNat_toNat, ofNat_toNat]; exact hc) (Nat.le_refl _)
        omega
      · right
        exact Nat.le_antisymm (Nat.le_of_dvd (by omega) ⟨c, hc⟩) hem
  · intro hp
    have h2 := hp.two_le
    refine ⟨h2, ?_⟩
    obtain ⟨L, hL, hLm⟩ := labels_cons m h2
    have hL2 : ∀ x ∈ L, 2 ≤ toNat x := fun x hx => (hLm x hx).1
    have hL1 : ∀ x ∈ L, 1 ≤ toNat x := fun x hx => by have := (hLm x hx).1; omega
    have hall : ∀ x ∈ m :: L, 2 ≤ toNat x := by
      intro x hx
      rcases List.mem_cons.1 hx with rfl | hx
      · exact h2
      · exact hL2 x hx
    have hdesc : List.Pairwise (fun a b => toNat b < toNat a) L := by
      have := labels_desc m
      rw [hL, List.pairwise_cons] at this
      exact this.2
    have hmL : m ∉ L := fun h => by have := (hLm m h).2; omega
    unfold arrangements
    rw [hL, arrangements_step_parts m L (toNat m) h2 hL1 m (ofNat 1)
      (by rw [ofNat_toNat, Nat.mul_one]) (by rw [ofNat_toNat]; omega),
      arrangementsIn_unit (m :: L) hall _ (ofNat 1) (ofNat_toNat 1),
      (arrangementsIn_prime L hL2 hdesc (toNat m) m hp (Nat.le_refl _)).2 hmL]

/-! ### The descent -/

/-- **THE DESCENT** (the one descent of this file, kept out of every definition): a count of at
least two units is parted by some atom. By well-founded descent on the budget: an atom parts
itself; a count that is not an atom is, by the tie, a product of two smaller counts, and an atom
of the smaller part parts it. -/
theorem exists_atom_dvd : ∀ (k : ℕ) (m : EntropyNat), toNat m = k → 2 ≤ k →
    ∃ p, Atom p ∧ toNat p ∣ k := by
  intro k
  induction k using Nat.strong_induction_on with
  | _ k ih =>
  intro m hm hk
  by_cases ha : Atom m
  · exact ⟨m, ha, hm ▸ Nat.dvd_refl _⟩
  · have hnp : ¬ Nat.Prime k := fun hp => ha ((atom_iff_prime m).2 (hm ▸ hp))
    have hld := ld_dvd k hk
    have hld2 := ld_two_le k hk
    have hldk : ld k hk < k := by
      rcases Nat.lt_or_ge (ld k hk) k with h | h
      · exact h
      · exfalso
        have : ld k hk = k := Nat.le_antisymm (Nat.le_of_dvd (by omega) hld) h
        exact hnp (this ▸ ld_prime k hk)
    obtain ⟨p, hp, hpd⟩ := ih (ld k hk) hldk (ofNat (ld k hk)) (ofNat_toNat _) hld2
    exact ⟨p, hp, Nat.dvd_trans hpd hld⟩

/-! ### (R5) The atoms of a budget, (R6) one arrangement -/

theorem mem_atoms (m p : EntropyNat) : p ∈ atoms m ↔ Atom p ∧ toNat p ≤ toNat m := by
  unfold atoms
  rw [List.mem_filter, decide_eq_true_iff, mem_labels]
  constructor
  · rintro ⟨⟨_, h⟩, ha⟩; exact ⟨ha, h⟩
  · rintro ⟨ha, h⟩; exact ⟨⟨ha.1, h⟩, ha⟩

theorem atoms_desc (m : EntropyNat) :
    List.Pairwise (fun a b => toNat b < toNat a) (atoms m) :=
  List.Pairwise.sublist List.filter_sublist (labels_desc m)

/-- **THE COUNT OF ARRANGEMENTS OVER ATOMS, BY THE STEP.** Over strictly decreasing atoms, a
positive count has one arrangement when every atom that parts it is among them, and none
otherwise. -/
theorem arrangementsIn_atoms : ∀ (L : List EntropyNat), (∀ a ∈ L, Atom a) →
    List.Pairwise (fun a b => toNat b < toNat a) L → ∀ (n k : ℕ) (m : EntropyNat),
    toNat m = k → 0 < k → k ≤ n →
    ((∀ p, Atom p → toNat p ∣ k → p ∈ L) → (arrangementsIn L n m).length = 1) ∧
    (¬ (∀ p, Atom p → toNat p ∣ k → p ∈ L) → (arrangementsIn L n m).length = 0)
  | [], _, _, n => by
    intro k m hm hk hkn
    constructor
    · intro hC
      apply arrangementsIn_nil_one
      rcases Nat.lt_or_ge k 2 with h | h
      · omega
      · obtain ⟨p, hp, hpd⟩ := exists_atom_dvd k m hm h
        exact absurd (hC p hp hpd) List.not_mem_nil
    · intro hC
      apply arrangementsIn_nil_ne
      intro h1
      apply hC
      intro p hp hpd
      rw [← hm, h1] at hpd
      have := Nat.le_of_dvd Nat.one_pos hpd
      have := hp.1
      omega
  | a :: L, hA, hd, n => by
    rw [List.pairwise_cons] at hd
    have hA' : ∀ x ∈ L, Atom x := fun x hx => hA x (List.mem_cons_of_mem _ hx)
    have haA := hA a List.mem_cons_self
    have ha := haA.1
    have hL1 : ∀ x ∈ L, 1 ≤ toNat x := fun x hx => by have := (hA' x hx).1; omega
    have haL : a ∉ L := fun h => by have := hd.1 a h; omega
    have ih := arrangementsIn_atoms L hA' hd.2 n
    intro k
    induction k using Nat.strong_induction_on with
    | _ k ihk =>
    intro m hm hk hkn
    by_cases hdv : toNat a ∣ k
    · obtain ⟨c, hc⟩ := hdv
      have hc0 : 0 < c := by
        rcases Nat.eq_zero_or_pos c with h | h
        · rw [h, Nat.mul_zero] at hc; omega
        · exact h
      have hck : c < k := by
        have : 2 * c ≤ toNat a * c := Nat.mul_le_mul_right c ha
        omega
      rw [arrangements_step_parts a L n ha hL1 m (ofNat c) (by rw [ofNat_toNat, hm, hc])
        (by rw [ofNat_toNat]; omega)]
      have hL0 : (arrangementsIn L n m).length = 0 :=
        (ih k m hm hk hkn).2 (fun hC => haL (hC a haA ⟨c, hc⟩))
      rw [hL0, Nat.zero_add]
      have hto : (∀ p, Atom p → toNat p ∣ k → p ∈ a :: L) →
          (∀ p, Atom p → toNat p ∣ c → p ∈ a :: L) := fun hC p hp hpd =>
        hC p hp (Nat.dvd_trans hpd ⟨toNat a, by rw [hc, Nat.mul_comm]⟩)
      have hfrom : (∀ p, Atom p → toNat p ∣ c → p ∈ a :: L) →
          (∀ p, Atom p → toNat p ∣ k → p ∈ a :: L) := by
        intro hC p hp hpd
        rw [hc] at hpd
        have hpp := (atom_iff_prime p).1 hp
        rcases prime_dvd_mul_C hpp hpd with h | h
        · have := (Nat.prime_dvd_prime_iff_eq hpp ((atom_iff_prime a).1 haA)).1 h
          rw [eq_of_toNat_eq this]
          exact List.mem_cons_self
        · exact hC p hp h
      obtain ⟨i1, i2⟩ := ihk c hck (ofNat c) (ofNat_toNat c) hc0 (by omega)
      exact ⟨fun hC => i1 (hto hC), fun hC => i2 (fun h => hC (hfrom h))⟩
    · rw [arrangements_step_leaves a L n m (by rw [hm]; exact hdv)]
      obtain ⟨i1, i2⟩ := ih k m hm hk hkn
      refine ⟨fun hC => i1 (fun p hp hpd => ?_),
        fun hC => i2 (fun h => hC (fun p hp hpd => List.mem_cons_of_mem _ (h p hp hpd)))⟩
      rcases List.mem_cons.1 (hC p hp hpd) with h | h
      · exact absurd (h ▸ hpd) hdv
      · exact h

/-- **ONE ARRANGEMENT: A COUNT GIVES ITS OWN PRIMES.** Every count of at least one unit has
exactly one arrangement over its own atoms. -/
theorem one_arrangement (m : EntropyNat) (hm : 0 < toNat m) :
    (arrangements (atoms m) m).length = 1 :=
  (arrangementsIn_atoms (atoms m) (fun a ha => ((mem_atoms m a).1 ha).1) (atoms_desc m)
    (toNat m) (toNat m) m rfl hm (Nat.le_refl _)).1
    (fun p hp hpd => (mem_atoms m p).2 ⟨hp, Nat.le_of_dvd hm hpd⟩)

/-! ### (R7) The record and the owner -/

/-- The count's one arrangement over its atoms (the head of a list of length one). -/
def ownArrangement (m : EntropyNat) : List ℕ := (arrangements (atoms m) m).headD []

/-- **THE COUNT'S OWN RECORD**: its one arrangement, read as the atoms each taken as many times
as its rides (non-increasing). -/
def ownRecord (m : EntropyNat) : List EntropyNat := expand (atoms m) (ownArrangement m)

theorem ownArrangement_mem (m : EntropyNat) (hm : 0 < toNat m) :
    ownArrangement m ∈ arrangements (atoms m) m := by
  obtain ⟨x, hx⟩ := List.length_eq_one_iff.1 (one_arrangement m hm)
  unfold ownArrangement
  rw [hx]
  exact List.mem_singleton_self x

theorem ownArrangement_unique (m : EntropyNat) (hm : 0 < toNat m) (rs : List ℕ)
    (h : rs ∈ arrangements (atoms m) m) : rs = ownArrangement m := by
  obtain ⟨x, hx⟩ := List.length_eq_one_iff.1 (one_arrangement m hm)
  unfold ownArrangement
  rw [hx] at h ⊢
  exact List.mem_singleton.1 h

theorem ownRecord_atoms (m : EntropyNat) : ∀ a ∈ ownRecord m, Atom a := fun a ha =>
  ((mem_atoms m a).1 (mem_expand _ _ a ha)).1

theorem expand_nonincr : ∀ (L : List EntropyNat) (rs : List ℕ),
    List.Pairwise (fun a b => toNat b < toNat a) L →
    List.Pairwise (fun a b => toNat b ≤ toNat a) (expand L rs)
  | a :: L, r :: rs, h => by
    rw [List.pairwise_cons] at h
    show List.Pairwise _ (List.replicate r a ++ expand L rs)
    rw [List.pairwise_append]
    refine ⟨by rw [List.pairwise_replicate]; exact Or.inr (Nat.le_refl _), expand_nonincr L rs h.2, ?_⟩
    intro x hx y hy
    rw [List.eq_of_mem_replicate hx]
    exact Nat.le_of_lt (h.1 y (mem_expand L rs y hy))
  | [], _, _ => List.Pairwise.nil
  | _ :: _, [], _ => List.Pairwise.nil

theorem ownRecord_sorted (m : EntropyNat) :
    List.Pairwise (fun a b => toNat b ≤ toNat a) (ownRecord m) :=
  expand_nonincr _ _ (atoms_desc m)

/-- **JOINING THE RECORD GIVES THE COUNT BACK.** -/
theorem joinRecord_ownRecord (m : EntropyNat) (hm : 0 < toNat m) :
    joinRecord (ownRecord m) = m :=
  ((mem_arrangementsIn _ _ _ _).1 (ownArrangement_mem m hm)).2

theorem split_replicate (a : EntropyNat) (Ls : List EntropyNat)
    (hLs : ∀ y ∈ Ls, toNat y < toNat a) : ∀ (L : List EntropyNat),
    List.Pairwise (fun x y => toNat y ≤ toNat x) L → (∀ x ∈ L, x ∈ a :: Ls) →
    ∃ r L', L = List.replicate r a ++ L' ∧ ∀ x ∈ L', x ∈ Ls
  | [], _, _ => ⟨0, [], rfl, fun x hx => absurd hx List.not_mem_nil⟩
  | x :: L, hs, hm => by
    rw [List.pairwise_cons] at hs
    obtain ⟨r, L', hL, hL'⟩ :=
      split_replicate a Ls hLs L hs.2 (fun y hy => hm y (List.mem_cons_of_mem _ hy))
    by_cases hx : x = a
    · subst hx
      exact ⟨r + 1, L', by rw [hL]; rfl, hL'⟩
    · have hxL : x ∈ Ls := (List.mem_cons.1 (hm x List.mem_cons_self)).resolve_left hx
      refine ⟨0, x :: L, rfl, ?_⟩
      intro y hy
      rcases List.mem_cons.1 hy with h | hy
      · exact h ▸ hxL
      · rcases List.mem_cons.1 (hm y (List.mem_cons_of_mem _ hy)) with h | h
        · exfalso
          have h1 := hs.1 y hy
          have h2 := hLs x hxL
          rw [h] at h1
          omega
        · exact h

theorem expand_onto : ∀ (Ls : List EntropyNat), List.Pairwise (fun a b => toNat b < toNat a) Ls →
    ∀ (L : List EntropyNat), List.Pairwise (fun x y => toNat y ≤ toNat x) L → (∀ x ∈ L, x ∈ Ls) →
    ∃ rs : List ℕ, rs.length = Ls.length ∧ expand Ls rs = L
  | [], _, L, _, hm => ⟨[], rfl, by
      cases L with
      | nil => rfl
      | cons x L => exact absurd (hm x List.mem_cons_self) List.not_mem_nil⟩
  | a :: Ls, hd, L, hs, hm => by
    rw [List.pairwise_cons] at hd
    obtain ⟨r, L', rfl, hL'⟩ := split_replicate a Ls hd.1 L hs hm
    obtain ⟨rs, hlen, hex⟩ := expand_onto Ls hd.2 L' (List.pairwise_append.1 hs).2.1 hL'
    refine ⟨r :: rs, by rw [List.length_cons, List.length_cons, hlen], ?_⟩
    show List.replicate r a ++ expand Ls rs = _
    rw [hex]

theorem rides_le_length : ∀ (Ls : List EntropyNat) (rs : List ℕ), rs.length = Ls.length →
    ∀ r ∈ rs, r ≤ (expand Ls rs).length
  | a :: Ls, r :: rs, h, x, hx => by
    show x ≤ (List.replicate r a ++ expand Ls rs).length
    rw [List.length_append, List.length_replicate]
    rcases List.mem_cons.1 hx with h' | hx
    · omega
    · have := rides_le_length Ls rs (Nat.succ.inj h) x hx
      omega
  | [], [], _, x, hx => absurd hx List.not_mem_nil
  | [], _ :: _, h, _, _ => absurd h (Nat.succ_ne_zero _)
  | _ :: _, [], h, _, _ => absurd h.symm (Nat.succ_ne_zero _)

theorem length_le_prod : ∀ (l : List ℕ), (∀ x ∈ l, 2 ≤ x) → l.length ≤ l.prod
  | [], _ => Nat.zero_le _
  | x :: l, h => by
    rw [List.length_cons, List.prod_cons]
    have ih := length_le_prod l (fun y hy => h y (List.mem_cons_of_mem _ hy))
    have hx := h x List.mem_cons_self
    have hp : 0 < l.prod := List.prod_pos (fun y hy => by have := h y (List.mem_cons_of_mem _ hy); omega)
    have : 2 * l.prod ≤ x * l.prod := Nat.mul_le_mul_right _ hx
    omega

theorem joinRecord_pos (L : List EntropyNat) (hA : ∀ a ∈ L, Atom a) : 0 < toNat (joinRecord L) := by
  rw [toNat_joinRecord]
  exact List.prod_pos (fun x hx => by
    obtain ⟨a, ha, rfl⟩ := List.mem_map.1 hx
    have := (hA a ha).1
    omega)

/-- **THE RECORD OF A JOIN OF ATOMS, NON-INCREASING, IS THAT RECORD.** -/
theorem ownRecord_joinRecord (L : List EntropyNat) (hA : ∀ a ∈ L, Atom a)
    (hs : List.Pairwise (fun a b => toNat b ≤ toNat a) L) :
    ownRecord (joinRecord L) = L := by
  have hpos := joinRecord_pos L hA
  have hsub : ∀ x ∈ L, x ∈ atoms (joinRecord L) := fun x hx =>
    (mem_atoms _ x).2 ⟨hA x hx, Nat.le_of_dvd hpos (by
      rw [toNat_joinRecord]; exact List.dvd_prod (List.mem_map_of_mem hx))⟩
  obtain ⟨rs, hlen, hex⟩ := expand_onto (atoms _) (atoms_desc _) L hs hsub
  have hmem : rs ∈ arrangements (atoms (joinRecord L)) (joinRecord L) := by
    unfold arrangements
    rw [mem_arrangementsIn]
    refine ⟨mem_space _ _ rs hlen (fun r hr => ?_), by
      show joinRecord (expand _ rs) = _
      rw [hex]⟩
    have h1 := rides_le_length _ rs hlen r hr
    rw [hex] at h1
    have h2 : L.length ≤ toNat (joinRecord L) := by
      rw [toNat_joinRecord]
      have := length_le_prod (L.map toNat) (fun y hy => by
        obtain ⟨a, ha, rfl⟩ := List.mem_map.1 hy
        exact (hA a ha).1)
      rw [List.length_map] at this
      exact this
    omega
  unfold ownRecord
  rw [← ownArrangement_unique _ hpos rs hmem, hex]

end EntropyNat

/-- The counts of at least one unit. -/
abbrev PosEntropyNat := { m : EntropyNat // 0 < EntropyNat.toNat m }

/-- The source's records, in arrangement form: the atoms each taken as many times as its rides,
listed non-increasing (one canonical list per multiset of atoms; decidable equality). -/
abbrev SourceRecord :=
  { L : List EntropyNat // (∀ a ∈ L, EntropyNat.Atom a) ∧
      List.Pairwise (fun a b => EntropyNat.toNat b ≤ EntropyNat.toNat a) L }

namespace EntropyNat

/-- **THE OWNER: A COUNT GIVES ITS OWN PRIMES.** Forward, the count's one arrangement over its
atoms; back, the join. -/
def givesItsOwnPrimes : PosEntropyNat ≃ SourceRecord where
  toFun m := ⟨ownRecord m.1, ownRecord_atoms m.1, ownRecord_sorted m.1⟩
  invFun L := ⟨joinRecord L.1, joinRecord_pos L.1 L.2.1⟩
  left_inv m := Subtype.ext (joinRecord_ownRecord m.1 m.2)
  right_inv L := Subtype.ext (ownRecord_joinRecord L.1 L.2.1 L.2.2)

theorem givesItsOwnPrimes_apply (m : PosEntropyNat) : (givesItsOwnPrimes m).1 = ownRecord m.1 :=
  rfl

theorem givesItsOwnPrimes_symm_apply (L : SourceRecord) :
    (givesItsOwnPrimes.symm L).1 = joinRecord L.1 :=
  rfl

/-- **THE OWNER IS A BIJECTION.** -/
theorem givesItsOwnPrimes_bijective : Function.Bijective givesItsOwnPrimes :=
  givesItsOwnPrimes.bijective

/-- **THE LOGARITHM OF A COUNT IS THE FOLD OVER ITS OWN RECORD** (`lfta_C`'s content, read on the
owner through `entropyNatEquivNat`). -/
theorem lfta_own (m : PosEntropyNat) :
    logEquivPNat.symm ⟨toNat m.1, m.2⟩ = log_add_list (primesToPNat ((ownRecord m.1).map toNat)) := by
  have hprod : (primesToPNat ((ownRecord m.1).map toNat)).prod = ⟨toNat m.1, m.2⟩ :=
    PNat.coe_inj.1 (by
      rw [primesToPNat_prod_coe _ (fun p hp => by
        obtain ⟨a, ha, rfl⟩ := List.mem_map.1 hp
        have := (ownRecord_atoms m.1 a ha).1
        omega), ← toNat_joinRecord, joinRecord_ownRecord m.1 m.2]
      rfl)
  rw [log_add_list_eq_prod, hprod]
  rfl

end EntropyNat

end InformationTheory
