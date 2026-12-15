-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import InformationTheory.Basic
public import LongWay.Common.TwoReadings
public import LongWay.Common.TwoStages
public import LongWay.Common.Records
public import LongWay.RH.BoardCovariance

/-!
# The station at every level

A STATION is a sample window of units (a finite listing), the family (box) each unit is an
instance of, and the weight of each unit (what one instance costs). A family label is a list of
whole numbers, so that one type serves at every level; at the base a label is `[k]`. The weight is
valued in the population's own additive currency, any additive commutative monoid `M`: counts of
flips are `M = ℕ`; a number's prime atoms weigh their constructive logarithms.

THE LIFT is one construction with nothing supplied. One level up, the units are ALL the records
over the window (`TwoStages.allAddr` of the window's length: the whole population, each record
once); the family of a record is its PROFILE, for each family present below (in order of first
appearance, `fams`) how many units of that family it occupies; the weight of a record is the sum of
the weights of the units it occupies. An object one level up is a flip on every unit
(`Nat_L (n + 1) = Nat_L n → Bool`); on the window it reads as the record `restrict φ`.

(S3) THE LAWS OF THE LIFT. `restrict φ` is a lifted unit (`restrict_mem`); its profile, family by
family, is the count of the units of that family that `φ` occupies, and its weight the sum of their
weights (`box_restrict`, `box_restrict_filter`, `weight_restrict`); the books, `2^m` records over a
window of `m` units (`lift_books`); the profile's entries add to the record's ones
(`profile_sum`), and over the whole population `2 • Σ weight = 2^m • the window's weight`
(`weight_books`: each unit is occupied in exactly half the records); conditional additivity over a
split window (`weight_append`, `profile_append`, and `profile_append_same` when the two parts have
the same families in the same order); the one-family, weight-one station is the board
(`oneFamily_box`, `oneFamily_weight`, `oneFamily_size`).

(S4) THE TOWER (`tower`): lift, then lift again. At every level the books, the weight law, the
profile law and the ones-count binomials hold (`tower_books`, `tower_length`, `tower_weight`,
`tower_profile`, `tower_ones`), and the covariance theorem holds on the board of every level
(`tower_covariance`, the library's `Conservation.board_covariance_is_minus_variance` at the window
length of the level below).

Whole numbers, lists and an additive commutative monoid of weights; identities only. No statement
here uses `Classical.choice`.

## Main statements
* `Station.restrict_mem`, `box_restrict`, `weight_restrict`, `lift_books`, `profile_sum`,
  `weight_books`, `weight_append`, `profile_append`, `profile_append_same`, `lift_ones`.
* `Station.oneFamily_box`, `oneFamily_weight`, `oneFamily_size`, `positions_window`,
  `positions_box` — the board.
* `Station.tower_books`, `tower_length`, `tower_weight`, `tower_profile`, `tower_ones`,
  `tower_covariance`.
-/

@[expose] public section

namespace InformationTheory

/-- A STATION on units of type `α` with weights in `M`: a sample window (a finite listing of its
units), the family (box) each unit is an instance of, labelled by a list of whole numbers, and the
weight of a unit (what one instance costs, in the population's own additive currency `M`; counts of
flips are the case `M = ℕ`). -/
structure Station (α : Type) (M : Type) where
  window : List α
  box : α → List ℕ
  weight : α → M

namespace Station

open TwoReadings (sum sum_append sum_map sum_comm sum_congr_mem sum_zero_mem sum_add sum_const cnt
  cnt_eq_length sum_const_nsmul)
open TwoStages (allAddr allAddr_length)
open Records (countWith records_choose records_complete_of_length mem_records numOnes_true
  numOnes_false)

variable {α : Type} {M : Type}

/-! ## The readings of a station, all computed -/

/-- the labels of a list in order of first appearance, without repeats -/
def firsts : List (List ℕ) → List (List ℕ)
  | [] => []
  | F :: L => F :: (firsts L).filter (fun G => !(G == F))

/-- the units of a window that a record occupies, in window order -/
def occ : List α → List Bool → List α
  | [], _ => []
  | _ :: _, [] => []
  | a :: L, b :: p => cond b (a :: occ L p) (occ L p)

/-- the families present in the window, in order of first appearance, without repeats -/
def fams (S : Station α M) : List (List ℕ) := firsts (S.window.map S.box)

/-- the units of a list that are instances of the family `F`, counted -/
def count (S : Station α M) (F : List ℕ) (L : List α) : ℕ := sum (fun a => cond (S.box a == F) 1 0) L

/-- the number of units of the window in the family `F` -/
def size (S : Station α M) (F : List ℕ) : ℕ := S.count F S.window

/-- the same station read on another window -/
def on (S : Station α M) (L : List α) : Station α M := ⟨L, S.box, S.weight⟩

/-- an object one level up is a flip on every unit; on the window it is a record -/
def restrict (S : Station α M) (φ : α → Bool) : List Bool := S.window.map φ

section Weight
variable [AddCommMonoid M]

/-- the total weight of the window -/
def total (S : Station α M) : M := sum S.weight S.window

/-- THE LIFT. The next level's units are all the records over this level's window; the family of a
record is its profile across this level's families; its weight is the sum of the weights of the
units it occupies. -/
def lift (S : Station α M) : Station (List Bool) M where
  window := allAddr S.window.length
  box p := S.fams.map fun F => S.count F (occ S.window p)
  weight p := sum S.weight (occ S.window p)

/-- the level tower over a base station: level 0 is the base's lift, each next level the lift
again -/
def tower (S : Station α M) : ℕ → Station (List Bool) M
  | 0 => S.lift
  | n + 1 => (tower S n).lift

end Weight

/-- the station of one family (`[0]`) and weight one on a window -/
def oneFamily (W : List α) : Station α ℕ := ⟨W, fun _ => [0], fun _ => 1⟩

/-- the `t` positions of a budget's address: one family, weight one -/
def positions (t : ℕ) : Station ℕ ℕ := oneFamily (List.range t)

/-! ## The occupied units -/

theorem occ_nil_right : ∀ L : List α, occ L [] = []
  | [] => rfl
  | _ :: _ => rfl

theorem occ_map (φ : α → Bool) : ∀ L : List α, occ L (L.map φ) = L.filter φ
  | [] => rfl
  | a :: L => by
      cases h : φ a
      · rw [List.map_cons, h,
          List.filter_cons_of_neg (show ¬ (φ a = true) by rw [h]; exact Bool.false_ne_true)]
        exact occ_map φ L
      · rw [List.map_cons, h, List.filter_cons_of_pos h]
        exact congrArg (a :: ·) (occ_map φ L)

theorem mem_occ : ∀ (L : List α) (p : List Bool) (a : α), a ∈ occ L p → a ∈ L
  | [], _, _, h => absurd h List.not_mem_nil
  | _ :: _, [], _, h => absurd h List.not_mem_nil
  | x :: L, true :: p, a, h => by
      change a ∈ x :: occ L p at h
      rcases List.mem_cons.mp h with e | h'
      · rw [e]; exact List.mem_cons_self ..
      · exact List.mem_cons_of_mem x (mem_occ L p a h')
  | x :: L, false :: p, a, h => List.mem_cons_of_mem x (mem_occ L p a h)

/-- the occupied units are a sublist of the window -/
theorem occ_sublist : ∀ (L : List α) (p : List Bool), (occ L p).Sublist L
  | [], _ => List.Sublist.slnil
  | _ :: _, [] => List.nil_sublist _
  | x :: L, true :: p => List.Sublist.cons_cons x (occ_sublist L p)
  | x :: L, false :: p => List.Sublist.cons x (occ_sublist L p)

theorem occ_length : ∀ (L : List α) (p : List Bool), p.length = L.length →
    (occ L p).length = numOnes p
  | [], [], _ => rfl
  | [], _ :: _, h => absurd h (Nat.succ_ne_zero _)
  | _ :: _, [], h => absurd h.symm (Nat.succ_ne_zero _)
  | _ :: L, true :: p, h => by
      rw [numOnes_true]; exact congrArg (· + 1) (occ_length L p (Nat.succ.inj h))
  | _ :: L, false :: p, h => by
      rw [numOnes_false]; exact occ_length L p (Nat.succ.inj h)

theorem occ_append : ∀ (L L' : List α) (p : List Bool),
    occ (L ++ L') p = occ L (p.take L.length) ++ occ L' (p.drop L.length)
  | [], _, _ => rfl
  | x :: L, L', [] => by
      simp only [List.take_nil, List.drop_nil, occ_nil_right, List.append_nil]
  | x :: L, L', true :: p => by
      show x :: occ (L ++ L') p = (x :: occ L (p.take L.length)) ++ occ L' (p.drop L.length)
      rw [occ_append L L' p]; rfl
  | _ :: L, L', false :: p => occ_append L L' p

/-! ## The families present -/

theorem mem_firsts : ∀ {L : List (List ℕ)} {F : List ℕ}, F ∈ firsts L → F ∈ L
  | [], _, h => absurd h List.not_mem_nil
  | G :: L, F, h => by
      rcases List.mem_cons.mp h with e | h'
      · rw [e]; exact List.mem_cons_self ..
      · exact List.mem_cons_of_mem G (mem_firsts (List.mem_filter.mp h').1)

theorem firsts_mem : ∀ {L : List (List ℕ)} {F : List ℕ}, F ∈ L → F ∈ firsts L
  | [], _, h => absurd h List.not_mem_nil
  | G :: L, F, h => by
      cases e : (F == G)
      · have hne : F ≠ G := beq_eq_false_iff_ne.mp e
        rcases List.mem_cons.mp h with e' | h'
        · exact absurd e' hne
        · refine List.mem_cons_of_mem G (List.mem_filter.mpr ⟨firsts_mem h', ?_⟩)
          show (!(F == G)) = true
          rw [e]; rfl
      · rw [beq_iff_eq.mp e]; exact List.mem_cons_self ..

/-- removing the label `y` does not change the count of the label `x ≠ y` -/
theorem sum_ind_filter {x y : List ℕ} (hxy : x ≠ y) : ∀ l : List (List ℕ),
    sum (fun F => cond (x == F) (1 : ℕ) 0) (l.filter (fun G => !(G == y)))
      = sum (fun F => cond (x == F) (1 : ℕ) 0) l
  | [] => rfl
  | G :: l => by
      cases e : (G == y)
      · rw [List.filter_cons_of_pos (p := fun G => !(G == y)) (a := G) (l := l)
          (show (!(G == y)) = true by rw [e]; rfl)]
        show cond (x == G) 1 0 + _ = cond (x == G) 1 0 + _
        rw [sum_ind_filter hxy l]
      · rw [List.filter_cons_of_neg (p := fun G => !(G == y)) (a := G) (l := l)
          (show ¬ ((!(G == y)) = true) by rw [e]; exact Bool.false_ne_true)]
        have hG : G = y := beq_iff_eq.mp e
        have hx : (x == G) = false := by rw [hG]; exact beq_eq_false_iff_ne.mpr hxy
        show _ = cond (x == G) 1 0 + _
        rw [hx, sum_ind_filter hxy l]; exact (Nat.zero_add _).symm

/-- a label present in a list is counted exactly once among its first appearances -/
theorem sum_ind_firsts : ∀ (L : List (List ℕ)) (x : List ℕ), x ∈ L →
    sum (fun F => cond (x == F) (1 : ℕ) 0) (firsts L) = 1
  | [], _, h => absurd h List.not_mem_nil
  | y :: L, x, h => by
      show cond (x == y) 1 0
          + sum (fun F => cond (x == F) (1 : ℕ) 0) ((firsts L).filter (fun G => !(G == y))) = 1
      cases e : (x == y)
      · have hxy : x ≠ y := beq_eq_false_iff_ne.mp e
        have hx : x ∈ L := by
          rcases List.mem_cons.mp h with e' | h'
          · exact absurd e' hxy
          · exact h'
        rw [sum_ind_filter hxy, sum_ind_firsts L x hx]; rfl
      · have hxy : x = y := beq_iff_eq.mp e
        have hz : sum (fun F => cond (x == F) (1 : ℕ) 0) ((firsts L).filter (fun G => !(G == y)))
            = 0 := by
          refine sum_zero_mem _ _ (fun F hF => ?_)
          have hF' : (F == y) = false := by
            have h2 := (List.mem_filter.mp hF).2
            cases e2 : (F == y)
            · rfl
            · rw [e2] at h2; exact absurd h2 Bool.false_ne_true
          have hxF : (x == F) = false :=
            beq_eq_false_iff_ne.mpr (fun h' => (beq_eq_false_iff_ne.mp hF') (h'.symm.trans hxy))
          show cond (x == F) 1 0 = 0
          rw [hxF]; rfl
        rw [hz]; rfl

/-- the first appearances of a joined list: those of the first part, then those of the second
part not in the first -/
theorem firsts_append : ∀ (A B : List (List ℕ)),
    firsts (A ++ B) = firsts A ++ (firsts B).filter (fun G => !(A.contains G))
  | [], B => by
      show firsts B = [] ++ _
      rw [List.nil_append]
      exact (List.filter_eq_self.mpr (fun G _ => rfl)).symm
  | y :: A, B => by
      show y :: (firsts (A ++ B)).filter (fun G => !(G == y))
        = (y :: (firsts A).filter (fun G => !(G == y)))
          ++ (firsts B).filter (fun G => !((y :: A).contains G))
      rw [firsts_append A B, List.filter_append, List.filter_filter, List.cons_append]
      congr 2
      refine congrArg (fun q => List.filter q (firsts B)) (funext fun G => ?_)
      rw [List.contains_cons, Bool.not_or]

/-- a filter that keeps no member of a list is empty -/
theorem filter_nil_of_all {β : Type} (q : β → Bool) : ∀ l : List β, (∀ x ∈ l, q x = false) →
    l.filter q = []
  | [], _ => rfl
  | x :: l, h => by
      rw [List.filter_cons_of_neg (p := q) (a := x) (l := l)
        (show ¬ (q x = true) by rw [h x (List.mem_cons_self ..)]; exact Bool.false_ne_true),
        filter_nil_of_all q l (fun y hy => h y (List.mem_cons_of_mem x hy))]

/-- when every label of the second part is in the first, the first appearances are the first
part's -/
theorem firsts_append_sub (A B : List (List ℕ)) (h : ∀ x ∈ B, x ∈ A) :
    firsts (A ++ B) = firsts A := by
  rw [firsts_append, filter_nil_of_all _ _ (fun G hG => ?_), List.append_nil]
  rw [List.contains_iff_mem.mpr (h G (mem_firsts hG))]
  rfl

/-! ## (S3) The laws of the lift -/

/-- the count of a family is the length of its filter -/
theorem count_eq_length (S : Station α M) (F : List ℕ) : ∀ L : List α,
    S.count F L = (L.filter fun a => S.box a == F).length
  | [] => rfl
  | a :: L => by
      show cond (S.box a == F) 1 0 + S.count F L = _
      cases e : (S.box a == F)
      · rw [List.filter_cons_of_neg (p := fun a => S.box a == F) (a := a) (l := L)
          (show ¬ ((S.box a == F) = true) by rw [e]; exact Bool.false_ne_true),
          count_eq_length S F L]
        exact Nat.zero_add _
      · rw [List.filter_cons_of_pos (p := fun a => S.box a == F) (a := a) (l := L)
          (show (S.box a == F) = true from e), List.length_cons,
          count_eq_length S F L]
        exact Nat.add_comm _ _

theorem count_append (S : Station α M) (F : List ℕ) (A B : List α) :
    S.count F (A ++ B) = S.count F A + S.count F B :=
  sum_append _ _ _

/-- over a list of the window's units, the profile's entries add to the list's length -/
theorem sum_profile (S : Station α M) (l : List α) (hl : ∀ a ∈ l, a ∈ S.window) :
    sum (fun k => k) (S.fams.map fun F => S.count F l) = l.length := by
  have h1 : sum (fun k => k) (S.fams.map fun F => S.count F l)
      = sum (fun F => sum (fun a => cond (S.box a == F) (1 : ℕ) 0) l) S.fams := sum_map _ _ _
  refine h1.trans ((sum_comm (fun F a => cond (S.box a == F) (1 : ℕ) 0) l S.fams).trans ?_)
  refine (sum_congr_mem _ (fun _ => (1 : ℕ)) l (fun a ha => ?_)).trans ?_
  · show sum (fun F => cond (S.box a == F) (1 : ℕ) 0) (firsts (S.window.map S.box)) = 1
    exact sum_ind_firsts _ _ (List.mem_map_of_mem (hl a ha))
  · exact (sum_const (1 : ℕ) l).trans ((Nat.one_mul _).trans (cnt_eq_length l))

variable [AddCommMonoid M]

/-- (a) an object one level up restricts to a lifted unit -/
theorem restrict_mem (S : Station α M) (φ : α → Bool) : S.restrict φ ∈ S.lift.window :=
  records_complete_of_length _ _ (List.length_map _)

/-- (b) the profile of a restriction: for each family, the count of the units of that family that
`φ` occupies -/
theorem box_restrict (S : Station α M) (φ : α → Bool) :
    S.lift.box (S.restrict φ) = S.fams.map fun F => S.count F (S.window.filter φ) := by
  show S.fams.map (fun F => S.count F (occ S.window (S.window.map φ))) = _
  rw [occ_map]

theorem box_restrict_filter (S : Station α M) (φ : α → Bool) :
    S.lift.box (S.restrict φ)
      = S.fams.map fun F => ((S.window.filter φ).filter fun a => S.box a == F).length := by
  rw [box_restrict]
  exact congrArg (fun g => List.map g S.fams) (funext fun F => count_eq_length S F _)

/-- (b) the weight of a restriction: the sum of the weights of the occupied units -/
theorem weight_restrict (S : Station α M) (φ : α → Bool) :
    S.lift.weight (S.restrict φ) = sum S.weight (S.window.filter φ) := by
  show sum S.weight (occ S.window (S.window.map φ)) = _
  rw [occ_map]

/-- (c) the books of the lift: the whole population above a window of `m` units is `2^m` -/
theorem lift_books (S : Station α M) : S.lift.window.length = 2 ^ S.window.length :=
  allAddr_length _

/-- (d) THE PROFILE'S BOOKS: the entries of a lifted unit's profile add to its count of ones -/
theorem profile_sum (S : Station α M) :
    ∀ p ∈ S.lift.window, sum (fun k => k) (S.lift.box p) = numOnes p := by
  intro p hp
  have hlen : p.length = S.window.length := mem_records _ p hp
  show sum (fun k => k) (S.fams.map fun F => S.count F (occ S.window p)) = numOnes p
  rw [sum_profile S _ (fun a ha => mem_occ _ _ a ha), occ_length _ _ hlen]

theorem weight_books_aux (w : α → M) : ∀ L : List α,
    2 • sum (fun p => sum w (occ L p)) (allAddr L.length) = 2 ^ L.length • sum w L
  | [] => by
      show (2 : ℕ) • ((0 : M) + 0) = 2 ^ 0 • (0 : M)
      rw [add_zero, nsmul_zero, nsmul_zero]
  | a :: L => by
      have ih := weight_books_aux w L
      have e1 : sum (fun p => sum w (occ (a :: L) p)) ((allAddr L.length).map (List.cons true))
          = sum (fun q => w a + sum w (occ L q)) (allAddr L.length) := sum_map _ _ _
      have e2 : sum (fun p => sum w (occ (a :: L) p)) ((allAddr L.length).map (List.cons false))
          = sum (fun q => sum w (occ L q)) (allAddr L.length) := sum_map _ _ _
      have e3 : sum (fun q => w a + sum w (occ L q)) (allAddr L.length)
          = 2 ^ L.length • w a + sum (fun q => sum w (occ L q)) (allAddr L.length) := by
        rw [sum_add, sum_const_nsmul, allAddr_length]
      show 2 • sum (fun p => sum w (occ (a :: L) p))
          ((allAddr L.length).map (List.cons true) ++ (allAddr L.length).map (List.cons false))
        = 2 ^ (L.length + 1) • (w a + sum w L)
      rw [sum_append, e1, e2, e3, Nat.pow_succ]
      generalize sum (fun q => sum w (occ L q)) (allAddr L.length) = X at ih ⊢
      generalize 2 ^ L.length = P at ih ⊢
      calc 2 • (P • w a + X + X) = 2 • (P • w a) + 2 • (2 • X) := by
            rw [add_assoc, ← two_nsmul X, nsmul_add]
        _ = 2 • (P • w a) + 2 • (P • sum w L) := by rw [ih]
        _ = (P * 2) • (w a + sum w L) := by rw [mul_nsmul, nsmul_add, nsmul_add]

/-- (d) THE WEIGHT'S BOOKS: over the whole population, every unit is occupied in exactly half the
records: `2 • Σ_records weight = 2^m • the window's weight` (whole-number multiples, nothing
divided) -/
theorem weight_books (S : Station α M) :
    2 • sum S.lift.weight S.lift.window = 2 ^ S.window.length • S.total :=
  weight_books_aux S.weight S.window

/-- (e) CONDITIONAL ADDITIVITY of the weight over a split window -/
theorem weight_append (S : Station α M) (L L' : List α) (p : List Bool) :
    (S.on (L ++ L')).lift.weight p
      = (S.on L).lift.weight (p.take L.length) + (S.on L').lift.weight (p.drop L.length) := by
  show sum S.weight (occ (L ++ L') p)
    = sum S.weight (occ L (p.take L.length)) + sum S.weight (occ L' (p.drop L.length))
  rw [occ_append, sum_append]

/-- (e) the profile over a split window: family by family, the counts of the two parts add -/
theorem profile_append (S : Station α M) (L L' : List α) (p : List Bool) :
    (S.on (L ++ L')).lift.box p
      = (S.on (L ++ L')).fams.map fun F =>
          S.count F (occ L (p.take L.length)) + S.count F (occ L' (p.drop L.length)) := by
  show (S.on (L ++ L')).fams.map (fun F => S.count F (occ (L ++ L') p)) = _
  rw [occ_append]
  exact congrArg (fun g => List.map g _) (funext fun F => count_append S F _ _)

theorem zipWith_add_map (f g : List ℕ → ℕ) : ∀ G : List (List ℕ),
    List.zipWith (· + ·) (G.map f) (G.map g) = G.map fun F => f F + g F
  | [] => rfl
  | F :: G => by
      show (f F + g F) :: List.zipWith (· + ·) (G.map f) (G.map g) = (f F + g F) :: _
      rw [zipWith_add_map f g G]

/-- (e) when the two parts have the same families in the same order, the profile is the entrywise
sum of the parts' profiles -/
theorem profile_append_same (S : Station α M) (L L' : List α) (p : List Bool)
    (h : (S.on L).fams = (S.on L').fams) :
    (S.on (L ++ L')).lift.box p
      = List.zipWith (· + ·) ((S.on L).lift.box (p.take L.length))
          ((S.on L').lift.box (p.drop L.length)) := by
  have hf : (S.on (L ++ L')).fams = (S.on L).fams := by
    show firsts ((L ++ L').map S.box) = firsts (L.map S.box)
    rw [List.map_append]
    refine firsts_append_sub _ _ (fun x hx => ?_)
    have hx' : x ∈ (S.on L').fams := firsts_mem hx
    rw [← h] at hx'
    exact mem_firsts hx'
  rw [profile_append, hf]
  show _ = List.zipWith (· + ·)
    ((S.on L).fams.map fun F => S.count F (occ L (p.take L.length)))
    ((S.on L').fams.map fun F => S.count F (occ L' (p.drop L.length)))
  rw [← h, zipWith_add_map]

/-- the lift's ones-count families have the binomial sizes, for every station -/
theorem lift_ones (S : Station α M) (k : ℕ) : countWith k S.lift.window = S.window.length.choose k :=
  records_choose _ _

/-! ## (S3 f) The one-family, weight-one station is the board -/

theorem oneFamily_fams (a : α) (W : List α) : (oneFamily (a :: W)).fams = [[0]] := by
  show [0] :: (firsts (W.map fun _ => [0])).filter (fun G => !(G == [0])) = [[0]]
  rw [filter_nil_of_all _ _ (fun G hG => ?_)]
  obtain ⟨b, _, e⟩ := List.mem_map.mp (mem_firsts hG)
  rw [← e]
  rfl

theorem oneFamily_count (W : List α) (l : List α) : (oneFamily W).count [0] l = l.length :=
  (sum_const (1 : ℕ) l).trans ((Nat.one_mul _).trans (cnt_eq_length l))

/-- the one-family station's lift: the profile of a record is its count of ones -/
theorem oneFamily_box (a : α) (W : List α) :
    ∀ p ∈ (oneFamily (a :: W)).lift.window, (oneFamily (a :: W)).lift.box p = [numOnes p] := by
  intro p hp
  show (oneFamily (a :: W)).fams.map (fun F => (oneFamily (a :: W)).count F (occ (a :: W) p))
    = [numOnes p]
  rw [oneFamily_fams]
  show [(oneFamily (a :: W)).count [0] (occ (a :: W) p)] = [numOnes p]
  rw [oneFamily_count, occ_length (a :: W) p (mem_records _ p hp)]

/-- the one-family station's lift: the weight of a record is its count of ones -/
theorem oneFamily_weight (W : List α) :
    ∀ p ∈ (oneFamily W).lift.window, (oneFamily W).lift.weight p = numOnes p := by
  intro p hp
  show sum (fun _ => (1 : ℕ)) (occ W p) = numOnes p
  rw [sum_const, Nat.one_mul, cnt_eq_length, Nat.cast_id, occ_length W p (mem_records _ p hp)]

theorem single_beq (n f : ℕ) : ([n] == [f]) = Nat.beq n f := by
  cases h : Nat.beq n f
  · exact beq_eq_false_iff_ne.mpr (fun e => Nat.ne_of_beq_eq_false h (List.head_eq_of_cons_eq e))
  · rw [Nat.eq_of_beq_eq_true h]; exact beq_self_eq_true _

theorem countWith_eq_sum (k : ℕ) : ∀ L : List (List Bool),
    countWith k L = sum (fun p => cond (Nat.beq (numOnes p) k) (1 : ℕ) 0) L
  | [] => rfl
  | p :: L => by
      show cond (Nat.beq (numOnes p) k) 1 0 + countWith k L = _
      rw [countWith_eq_sum k L]; rfl

/-- the one-family station's lift: the family `[k]` has `C(m, k)` records: the board -/
theorem oneFamily_size (a : α) (W : List α) (k : ℕ) :
    (oneFamily (a :: W)).lift.size [k] = (W.length + 1).choose k := by
  have h : (oneFamily (a :: W)).lift.size [k]
      = countWith k (oneFamily (a :: W)).lift.window := by
    rw [countWith_eq_sum]
    refine sum_congr_mem _ _ _ (fun p hp => ?_)
    show cond ((oneFamily (a :: W)).lift.box p == [k]) 1 0 = _
    rw [oneFamily_box a W p hp, single_beq]
  rw [h, lift_ones]; rfl

/-- the board's positions: the lift's window is the listing of addresses -/
theorem positions_window (t : ℕ) : (positions t).lift.window = allAddr t := by
  show allAddr (List.range t).length = allAddr t
  rw [List.length_range]

/-- the board's positions: the lift's family of an address is its count of ones -/
theorem positions_box (t : ℕ) :
    ∀ p ∈ (positions (t + 1)).lift.window, (positions (t + 1)).lift.box p = [numOnes p] := by
  show ∀ p ∈ (oneFamily (List.range (t + 1))).lift.window,
    (oneFamily (List.range (t + 1))).lift.box p = [numOnes p]
  rw [List.range_succ_eq_map]
  exact oneFamily_box _ _

/-- the board's positions: the family `[k]` has `C(t + 1, k)` addresses -/
theorem positions_size (t k : ℕ) : (positions (t + 1)).lift.size [k] = (t + 1).choose k := by
  show (oneFamily (List.range (t + 1))).lift.size [k] = (t + 1).choose k
  rw [List.range_succ_eq_map, oneFamily_size, List.length_map, List.length_range]

/-! ## (S4) The tower: the laws at every level -/

/-- the books at every level: the window is the whole population over the level below -/
theorem tower_books (S : Station α M) (n : ℕ) :
    (S.tower (n + 1)).window.length = 2 ^ (S.tower n).window.length :=
  allAddr_length _

/-- the size of every level, by one induction on the level -/
theorem tower_length (S : Station α M) : ∀ n,
    (S.tower n).window.length = (fun k => 2 ^ k)^[n + 1] S.window.length
  | 0 => allAddr_length _
  | n + 1 => by
      rw [Function.iterate_succ_apply', ← tower_length S n]
      exact allAddr_length _

/-- the weight's books at every level -/
theorem tower_weight (S : Station α M) (n : ℕ) :
    2 • sum (S.tower (n + 1)).weight (S.tower (n + 1)).window
      = 2 ^ (S.tower n).window.length • (S.tower n).total :=
  weight_books _

/-- the profile's books at every level -/
theorem tower_profile (S : Station α M) (n : ℕ) :
    ∀ p ∈ (S.tower (n + 1)).window, sum (fun k => k) ((S.tower (n + 1)).box p) = numOnes p :=
  profile_sum _

/-- the ones-count families at every level have the binomial sizes of the level below -/
theorem tower_ones (S : Station α M) (n k : ℕ) :
    countWith k (S.tower (n + 1)).window = (S.tower n).window.length.choose k :=
  records_choose _ _

/-- THE COVARIANCE AT EVERY LEVEL: the library's theorem on the board at the window length of the
level below, for every cost; nothing re-proved -/
theorem tower_covariance (S : Station α M) {R : Type} [CommRing R] (c : PNat → R) (n : ℕ) :
    Conservation.units (Conservation.board c (S.tower n).window.length)
        * Conservation.quantaModes
            (LogRatio.read c (LogRatio.budget (LogRatio.boardUnits (S.tower n).window.length)))
            (Conservation.board c (S.tower n).window.length)
      - Conservation.quanta (Conservation.board c (S.tower n).window.length)
        * Conservation.modes
            (LogRatio.read c (LogRatio.budget (LogRatio.boardUnits (S.tower n).window.length)))
            (Conservation.board c (S.tower n).window.length)
      = -(Conservation.units (Conservation.board c (S.tower n).window.length)
            * Conservation.quantaSq (Conservation.board c (S.tower n).window.length)
          - Conservation.quanta (Conservation.board c (S.tower n).window.length)
            * Conservation.quanta (Conservation.board c (S.tower n).window.length)) :=
  Conservation.board_covariance_is_minus_variance c _

end Station
end InformationTheory
