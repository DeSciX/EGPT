-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Common.TwoStages
public import InformationTheory.Entropy.Program
public import LongWay.RH.OwnPrimes

/-!
# The budget is the shortest code

THE RULE OF THIS FILE. The only datum is the budget: the count `L` of flips and its tapes. A tape
of `L` instructions (a `ComputerProgram` of length `L`, the tape of a `Program` of complexity `L`)
IS an address of the budget of depth `L` (`TwoStages.Addr L`, listed whole by
`TwoStages.allAddr L`), and the budget tells `2^L` things apart (`TwoStages.allAddr_length`).

(D2) THE CODE OF A COUNT. The listing of depth `L` holds exactly the tapes of length `L`
(`mem_allAddr`), each once (`allAddr_nodup`); a program has complexity `L` exactly when its tape is
in that listing (`complexity_iff`); a count's own path (`EntropyNat`, a path of trues) is a tape of
its own length (`own_path`).
(D3) NOTHING SHORTER, AS A COUNT. The tapes shorter than `L` (`shorter L`, listed by depth) are
exactly the tapes of length below `L` (`mem_shorter`), each once (`shorter_nodup`), and they number
one less than the budget's things, with nothing subtracted: `|shorter L| + 1 = |allAddr L|`
(`shorter_count`), that is `Σ_{j<L} 2^j + 1 = 2^L` (`geometric`). So no injection of the budget's
`2^L` things into shorter tapes exists (`no_shorter_code`); the last step of that pigeonhole is the
one inequality of this file (`nodup_length_le`, a choice-free copy of
`List.Nodup.length_le_of_subset`, whose proof opens `classical`, through `take_out`).
(D5) THE PRICE AND THE RECORD OF THE BUDGET. Every cost that adds on products prices the budget's
count at `L` times the price of two: that is `TwoStages.cost_depth` (`RotaWhole.cost_pow` at two),
read at `allAddr_length`, and it is not restated here; the budget's own record is `L` rides on the atom of two units
(`budget_record`, from the owner `EntropyNat.givesItsOwnPrimes`' inverse `ownRecord_joinRecord`),
and its constructive logarithm is the fold over those `L` rides (`budget_log`, from
`EntropyNat.lfta_own`).

No real number, no limit, no division, no remainder. No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace ShortestCode

open TwoStages

/-! ## (D2) The code of a count -/

/-- **THE LISTING IS THE TAPES OF LENGTH `L`.** A tape is in the listing of depth `L` exactly when
it has `L` instructions. -/
theorem mem_allAddr : ∀ (L : ℕ) (l : List Bool), l ∈ allAddr L ↔ l.length = L
  | 0, l => by
      cases l with
      | nil => exact ⟨fun _ => rfl, fun _ => List.mem_singleton_self _⟩
      | cons b l =>
        exact ⟨fun h => absurd (List.mem_singleton.1 h) (List.cons_ne_nil b l),
          fun h => absurd h (Nat.succ_ne_zero _)⟩
  | L + 1, l => by
      cases l with
      | nil =>
        constructor
        · intro h
          rw [allAddr, List.mem_append, List.mem_map, List.mem_map] at h
          rcases h with ⟨a, _, ha⟩ | ⟨a, _, ha⟩
          · exact absurd ha (List.cons_ne_nil _ _)
          · exact absurd ha (List.cons_ne_nil _ _)
        · intro h
          exact absurd h.symm (Nat.succ_ne_zero _)
      | cons b l =>
        rw [allAddr, List.mem_append, List.mem_map, List.mem_map, List.length_cons]
        constructor
        · rintro (⟨a, ha, he⟩ | ⟨a, ha, he⟩)
          · rw [← (List.cons.inj he).2, (mem_allAddr L a).1 ha]
          · rw [← (List.cons.inj he).2, (mem_allAddr L a).1 ha]
        · intro h
          have hl : l ∈ allAddr L := (mem_allAddr L l).2 (Nat.succ.inj h)
          cases b
          · exact Or.inr ⟨l, hl, rfl⟩
          · exact Or.inl ⟨l, hl, rfl⟩

/-- **EACH TAPE ONCE.** The listing of depth `L` has no repeat. -/
theorem allAddr_nodup : ∀ L : ℕ, (allAddr L).Nodup
  | 0 => List.Pairwise.cons (fun _ h => absurd h List.not_mem_nil) List.Pairwise.nil
  | L + 1 => by
      rw [allAddr, List.nodup_append]
      refine ⟨(allAddr_nodup L).map (fun _ _ h => (List.cons.inj h).2),
        (allAddr_nodup L).map (fun _ _ h => (List.cons.inj h).2), ?_⟩
      intro a ha b hb hab
      obtain ⟨x, _, rfl⟩ := List.mem_map.1 ha
      obtain ⟨y, _, rfl⟩ := List.mem_map.1 hb
      exact Bool.noConfusion (List.cons.inj hab).1

/-- **A PROGRAM OF COMPLEXITY `L` IS AN ADDRESS OF THE BUDGET OF DEPTH `L`.** -/
theorem complexity_iff (prog : Program) (L : ℕ) :
    prog.complexity = L ↔ prog.tape ∈ allAddr L :=
  (mem_allAddr L prog.tape).symm

/-- **THE COUNT'S OWN PATH IS A TAPE OF ITS OWN LENGTH.** -/
theorem own_path (m : EntropyNat) : m.val ∈ allAddr (EntropyNat.toNat m) :=
  (mem_allAddr _ _).2 rfl

/-! ## (D3) Nothing shorter, as a count -/

/-- the tapes shorter than `L`, listed by depth: every address of depth `0`, then `1`, …, `L - 1` -/
def shorter : ℕ → List (List Bool)
  | 0 => []
  | L + 1 => shorter L ++ allAddr L

/-- the shorter listing holds exactly the tapes of length below `L` -/
theorem mem_shorter : ∀ (L : ℕ) (l : List Bool), l ∈ shorter L ↔ l.length < L
  | 0, l => ⟨fun h => absurd h List.not_mem_nil, fun h => absurd h (Nat.not_lt_zero _)⟩
  | L + 1, l => by
      rw [shorter, List.mem_append, mem_shorter L l, mem_allAddr]
      constructor
      · intro h; omega
      · intro h; omega

/-- the shorter listing has no repeat -/
theorem shorter_nodup : ∀ L : ℕ, (shorter L).Nodup
  | 0 => List.Pairwise.nil
  | L + 1 => by
      rw [shorter, List.nodup_append]
      refine ⟨shorter_nodup L, allAddr_nodup L, ?_⟩
      intro a ha b hb hab
      rw [mem_shorter] at ha
      rw [mem_allAddr] at hb
      rw [hab] at ha
      omega

/-- **NOTHING SHORTER, THE COUNT.** The tapes shorter than `L`, and one more, are the budget's
`2^L` things: `|shorter L| + 1 = |allAddr L|`, nothing subtracted. -/
theorem shorter_count : ∀ L : ℕ, (shorter L).length + 1 = (allAddr L).length
  | 0 => rfl
  | L + 1 => by
      rw [shorter, allAddr, List.length_append, List.length_append, List.length_map,
        List.length_map]
      have := shorter_count L
      omega

/-- the shorter listing's length is the sum of the depths' listings -/
theorem shorter_length : ∀ L : ℕ,
    (shorter L).length = ((List.range L).map (fun j => (allAddr j).length)).sum
  | 0 => rfl
  | L + 1 => by
      rw [shorter, List.length_append, shorter_length L, List.range_succ, List.map_append,
        List.sum_append, List.map_singleton, List.sum_singleton]

/-- **THE GEOMETRIC IDENTITY** read off the listings: `Σ_{j<L} 2^j + 1 = 2^L`. -/
theorem geometric (L : ℕ) : ((List.range L).map (fun j => 2 ^ j)).sum + 1 = 2 ^ L := by
  have h := shorter_count L
  rw [shorter_length, allAddr_length] at h
  rw [← h]
  congr 2
  exact List.map_congr_left (fun j _ => (allAddr_length j).symm)

/-- a member taken out: every other entry of `l` sits in a list one shorter than `l`
(choice-free; the core `List.erase` lemmas print `Classical.choice`) -/
theorem take_out {α : Type} [DecidableEq α] (a : α) : ∀ (l : List α), a ∈ l →
    ∃ l' : List α, (∀ x ∈ l, x ≠ a → x ∈ l') ∧ l'.length + 1 = l.length
  | [], h => absurd h List.not_mem_nil
  | b :: r, h => by
      by_cases hb : b = a
      · refine ⟨r, fun x hx hxa => ?_, by rw [List.length_cons]⟩
        rcases List.mem_cons.1 hx with e | e
        · exact absurd (e.trans hb) hxa
        · exact e
      · have har : a ∈ r := (List.mem_cons.1 h).resolve_left (fun e => hb e.symm)
        obtain ⟨r', hr', hlen⟩ := take_out a r har
        refine ⟨b :: r', fun x hx hxa => ?_, by rw [List.length_cons, List.length_cons, ← hlen]⟩
        rcases List.mem_cons.1 hx with e | e
        · rw [e]; exact List.mem_cons_self
        · exact List.mem_cons_of_mem _ (hr' x e hxa)

/-- a list with no repeat inside another is no longer than it (choice-free; the core
`List.Nodup.length_le_of_subset` opens `classical`) -/
theorem nodup_length_le {α : Type} [DecidableEq α] : ∀ (l₁ l₂ : List α), l₁.Nodup →
    (∀ x ∈ l₁, x ∈ l₂) → l₁.length ≤ l₂.length
  | [], _, _, _ => Nat.zero_le _
  | a :: t, l₂, h, hs => by
      rw [List.nodup_cons] at h
      obtain ⟨l', hl', hlen⟩ := take_out a l₂ (hs a List.mem_cons_self)
      have ih := nodup_length_le t l' h.2 (fun x hx =>
        hl' x (hs x (List.mem_cons_of_mem _ hx)) (fun e => h.1 (by rw [← e]; exact hx)))
      rw [List.length_cons]
      omega

/-- **NO SHORTER CODE.** No injection of the budget's `2^L` things (the addresses of depth `L`)
into the tapes shorter than `L` exists. -/
theorem no_shorter_code (L : ℕ) (f : Addr L → {l : List Bool // l.length < L}) :
    ¬ Function.Injective f := by
  intro hf
  let g : List Bool → List Bool := fun l => if h : l.length = L then (f ⟨l, h⟩).1 else l
  have hg : ∀ l (h : l.length = L), g l = (f ⟨l, h⟩).1 := by
    intro l h
    show (if h' : l.length = L then (f ⟨l, h'⟩).1 else l) = _
    split
    · rfl
    · contradiction
  have hnd : ((allAddr L).map g).Nodup := by
    refine List.Nodup.map_on ?_ (allAddr_nodup L)
    intro x hx y hy hxy
    have hx' := (mem_allAddr L x).1 hx
    have hy' := (mem_allAddr L y).1 hy
    rw [hg x hx', hg y hy'] at hxy
    exact congrArg Subtype.val (hf (Subtype.ext hxy))
  have hsub : ∀ x ∈ (allAddr L).map g, x ∈ shorter L := by
    intro x hx
    obtain ⟨a, ha, rfl⟩ := List.mem_map.1 hx
    rw [hg a ((mem_allAddr L a).1 ha)]
    exact (mem_shorter L _).2 (f _).2
  have hle := nodup_length_le _ _ hnd hsub
  rw [List.length_map] at hle
  have := shorter_count L
  omega

/-! ## (D5) The price and the record of the budget -/

/-- the budget's count is positive -/
theorem budget_pos (L : ℕ) : 0 < (allAddr L).length := by
  rw [allAddr_length]; exact Nat.two_pow_pos L

/-- **THE BUDGET'S OWN RECORD** is `L` rides on the atom of two units. -/
theorem budget_record (L : ℕ) :
    EntropyNat.ownRecord (EntropyNat.ofNat (allAddr L).length) =
      List.replicate L (EntropyNat.ofNat 2) := by
  have h2 : EntropyNat.Atom (EntropyNat.ofNat 2) :=
    (EntropyNat.atom_iff_prime _).2 (by rw [EntropyNat.ofNat_toNat]; exact prime_two_C)
  have hj : EntropyNat.joinRecord (List.replicate L (EntropyNat.ofNat 2)) =
      EntropyNat.ofNat (allAddr L).length :=
    EntropyNat.eq_of_toNat_eq (by
      rw [EntropyNat.toNat_joinRecord, List.map_replicate, List.prod_replicate,
        EntropyNat.ofNat_toNat, EntropyNat.ofNat_toNat, allAddr_length])
  rw [← hj]
  exact EntropyNat.ownRecord_joinRecord _
    (fun a ha => (List.eq_of_mem_replicate ha) ▸ h2)
    (by rw [List.pairwise_replicate]; exact Or.inr (Nat.le_refl _))

/-- **THE LOGARITHM OF THE BUDGET IS THE FOLD OVER ITS OWN RECORD** (`EntropyNat.lfta_own` at
the budget): `L` rides on two. -/
theorem budget_log (L : ℕ) :
    logEquivPNat.symm ⟨(allAddr L).length, budget_pos L⟩ =
      log_add_list (primesToPNat (List.replicate L 2)) := by
  have hpos : 0 < EntropyNat.toNat (EntropyNat.ofNat (allAddr L).length) := by
    rw [EntropyNat.ofNat_toNat]; exact budget_pos L
  calc logEquivPNat.symm ⟨(allAddr L).length, budget_pos L⟩
      = logEquivPNat.symm ⟨EntropyNat.toNat (EntropyNat.ofNat (allAddr L).length), hpos⟩ :=
        congrArg _ (Subtype.ext (EntropyNat.ofNat_toNat _).symm)
    _ = log_add_list (primesToPNat
          ((EntropyNat.ownRecord (EntropyNat.ofNat (allAddr L).length)).map EntropyNat.toNat)) :=
        EntropyNat.lfta_own ⟨EntropyNat.ofNat (allAddr L).length, hpos⟩
    _ = log_add_list (primesToPNat (List.replicate L 2)) := by
        rw [budget_record, List.map_replicate, EntropyNat.ofNat_toNat]

end ShortestCode
end InformationTheory
