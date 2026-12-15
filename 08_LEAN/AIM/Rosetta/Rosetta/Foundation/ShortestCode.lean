import Rosetta.Foundation.RingNormal

/-!
# The shortest code

The addresses of depth `t` number `2^t`; the tapes shorter than `t`, and one more, are as many; so
no one-to-one coding of the `2^t` things into tapes shorter than `t` exists.
Declares: `Addr`, `allAddr`, `allAddr_length`, `mem_allAddr`, `allAddr_nodup`, `shorter`,
`mem_shorter`, `shorter_count`, `take_out`, `nodup_length_le`, `nodup_map_on`, `no_shorter_code`.
-/

namespace Rosetta.ShortestCode

/-- an address of depth `t`: `t` binary digits -/
abbrev Addr (t : ℕ) : Type := {l : List Bool // l.length = t}

/-- the addresses of depth `t`, listed: the budget `2^t` taken whole -/
def allAddr : ℕ → List (List Bool)
  | 0 => [[]]
  | t + 1 => (allAddr t).map (List.cons true) ++ (allAddr t).map (List.cons false)

/-- the listing of depth `t` holds `2^t` addresses -/
theorem allAddr_length : ∀ t : ℕ, (allAddr t).length = 2 ^ t
  | 0 => rfl
  | t + 1 => by
      rw [allAddr, List.length_append, List.length_map, List.length_map, allAddr_length t,
        Nat.pow_succ]; omega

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
      refine ⟨List.Pairwise.map _ (fun _ _ hne h => hne (List.cons.inj h).2) (allAddr_nodup L),
        List.Pairwise.map _ (fun _ _ hne h => hne (List.cons.inj h).2) (allAddr_nodup L), ?_⟩
      intro a ha b hb hab
      obtain ⟨x, _, rfl⟩ := List.mem_map.1 ha
      obtain ⟨y, _, rfl⟩ := List.mem_map.1 hb
      exact Bool.noConfusion (List.cons.inj hab).1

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

/-- **NOTHING SHORTER, THE COUNT.** The tapes shorter than `L`, and one more, are the budget's
`2^L` things: `|shorter L| + 1 = |allAddr L|`, nothing subtracted. -/
theorem shorter_count : ∀ L : ℕ, (shorter L).length + 1 = (allAddr L).length
  | 0 => rfl
  | L + 1 => by
      rw [shorter, allAddr, List.length_append, List.length_append, List.length_map,
        List.length_map]
      have := shorter_count L
      omega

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

/-- a map that sends no two things of a list to one thing keeps the list free of repeats -/
theorem nodup_map_on {α β : Type} {f : α → β} : ∀ {l : List α},
    (∀ x ∈ l, ∀ y ∈ l, f x = f y → x = y) → l.Nodup → (l.map f).Nodup
  | [], _, _ => List.Pairwise.nil
  | a :: l, H, d => by
    rw [List.map_cons, List.nodup_cons]
    rw [List.nodup_cons] at d
    refine ⟨?_, nodup_map_on
      (fun x hx y hy => H x (List.mem_cons_of_mem _ hx) y (List.mem_cons_of_mem _ hy)) d.2⟩
    intro hmem
    obtain ⟨b, hb, hfb⟩ := List.mem_map.1 hmem
    have hba : b = a := H b (List.mem_cons_of_mem _ hb) a (List.mem_cons_self ..) hfb
    exact d.1 (hba ▸ hb)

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
    refine nodup_map_on ?_ (allAddr_nodup L)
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

end Rosetta.ShortestCode
