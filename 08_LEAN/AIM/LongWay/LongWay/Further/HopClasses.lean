-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.Further.OneArrangement
public import LongWay.Further.FullTurn

/-!
# Hop classes and the split of the window, as corollaries of what is on the books

A swarm is parted into hop classes, in any number and any way. A class is a pair (map, records):
the records of the units of that class, and the map of the cells that carries each record to its
targets (a turn of the ring for a class that hops one way; `unshiftN k` for a walled window). The
targets of a list of classes are the classes' records each carried by its map, joined (`targets`).
The population is two lists of classes, read on the `A` cells; no pair of units is followed.

* (K2) THE SPLIT of the window is a fact about the listing: `Records.split_mem`,
  `split_exists`, `split_swarm`.
* (K1a) `classes_law`: `OneArrangement.sub_population` on the joined targets.
* (K1b) `coin_targets` (the same-target count of the joined targets is the sum over pairs of
  classes), `occupation_targets`, `cov_targets`, `cov_classes` (the carried term adds over the
  classes), `mass_targets` (maps that keep the mass keep the swarm's mass);
  `classes_law_split`: the law in the swarm's own masses, for any number of classes.
* (K1c) `classes_uniform_left`, `classes_uniform_right`: a uniform target occupation carries no
  covariance; `turned_uniform`, `turned_law`: classes that are whole swarms turned by any `kᵢ`
  have a uniform target occupation, so `A × total = (Σ mᵢ C(A, mᵢ)) × (Σ nⱼ C(A, nⱼ))` exactly,
  for any number of classes; `four_classes`: the instance with four classes on each side;
  `pair_turned`: each pair of such classes totals `total A mᵢ nⱼ` (`shifted_total`).
* (K1d) `walled_classes_law`: K1a–K1b for classes whose maps are `unshiftN k` on rings;
  `walled_window_class`: the ring of a walled window after `k` walled steps is the target of the
  class `(unshiftN k, [its ring])` (`WalledWindow.wallStepN_ring`), so blocked moves at the walls
  are inside the same statement.

No statement here uses `Classical.choice`.
-/

@[expose] public section

namespace InformationTheory
namespace Physics
namespace HopClasses

open Records ThermalTick TwoReadings InverseSquare OneArrangement
open TwoStages (allAddr)

/-! ## (K2) The split of the window -/

/-! ## (K1a) The targets of a list of hop classes -/

/-- the targets of a list of hop classes: each class's records carried by its own map, joined -/
def targets : List ((List Bool → List Bool) × List (List Bool)) → List (List Bool)
  | [] => []
  | c :: cs => c.2.map c.1 ++ targets cs

theorem targets_length (A : ℕ) : ∀ cs : List ((List Bool → List Bool) × List (List Bool)),
    (∀ c ∈ cs, ∀ p ∈ c.2, (c.1 p).length = A) → ∀ q ∈ targets cs, q.length = A
  | [], _, _, hq => absurd hq List.not_mem_nil
  | c :: cs, h, q, hq => by
      have hq' : q ∈ c.2.map c.1 ++ targets cs := hq
      rcases List.mem_append.mp hq' with h₁ | h₂
      · obtain ⟨p, hp, e⟩ := List.mem_map.mp h₁
        rw [← e]
        exact h c (List.mem_cons_self ..) p hp
      · exact targets_length A cs (fun c' hc' => h c' (List.mem_cons_of_mem c hc')) q h₂

/-- (K1a) THE LAW OF THE HOP CLASSES. Two swarms parted into hop classes, in any number, each
class's targets its records carried by its own map; if every map keeps the length `A` on its
class: `A × (same-target count over the joined targets) = (mass of the targets) × (mass of the
targets) + cov (occupation) (occupation)` over the cells, carried exactly. -/
theorem classes_law (A : ℕ) (cs ds : List ((List Bool → List Bool) × List (List Bool)))
    (hc : ∀ c ∈ cs, ∀ p ∈ c.2, (c.1 p).length = A)
    (hd : ∀ d ∈ ds, ∀ q ∈ d.2, (d.1 q).length = A) :
    (A : ℤ) * sum (fun p => sum (fun q => (coin p q : ℤ)) (targets ds)) (targets cs)
      = sum (fun p => (numOnes p : ℤ)) (targets cs) * sum (fun q => (numOnes q : ℤ)) (targets ds)
        + cov (occupation (targets cs)) (occupation (targets ds)) (cells A) :=
  sub_population A (targets cs) (targets ds) (targets_length A cs hc) (targets_length A ds hd)

/-! ## (K1b) Additivity over the classes -/

/-- a reading added over the targets is added class by class -/
theorem sum_targets (f : List Bool → ℤ) : ∀ cs : List ((List Bool → List Bool) × List (List Bool)),
    sum f (targets cs) = sum (fun c => sum (fun p => f (c.1 p)) c.2) cs
  | [] => rfl
  | c :: cs => by
      show sum f (c.2.map c.1 ++ targets cs)
        = sum (fun p => f (c.1 p)) c.2 + sum (fun c => sum (fun p => f (c.1 p)) c.2) cs
      rw [sum_append, sum_map, sum_targets f cs]

/-- the same-target count of one pair of classes -/
def pairCount (c d : (List Bool → List Bool) × List (List Bool)) : ℤ :=
  sum (fun p => sum (fun q => (coin (c.1 p) (d.1 q) : ℤ)) d.2) c.2

/-- (K1b) the same-target count over the joined targets is the sum over pairs of classes -/
theorem coin_targets (cs ds : List ((List Bool → List Bool) × List (List Bool))) :
    sum (fun p => sum (fun q => (coin p q : ℤ)) (targets ds)) (targets cs)
      = sum (fun c => sum (fun d => pairCount c d) ds) cs := by
  rw [sum_targets]
  apply sum_congr_mem
  intro c _
  exact (sum_congr_mem _ _ c.2 (fun p _ => sum_targets (fun q => (coin (c.1 p) q : ℤ)) ds)).trans
    (sum_comm (fun p d => sum (fun q => (coin (c.1 p) (d.1 q) : ℤ)) d.2) ds c.2)

/-- (K1b) the target occupation is the sum of the classes' target occupations -/
theorem occupation_targets (i : ℕ) : ∀ cs : List ((List Bool → List Bool) × List (List Bool)),
    occupation (targets cs) i = sum (fun c => occupation (c.2.map c.1) i) cs
  | [] => rfl
  | c :: cs => by
      show sum (fun p => bit (occ p i)) (c.2.map c.1 ++ targets cs)
        = occupation (c.2.map c.1) i + sum (fun c => occupation (c.2.map c.1) i) cs
      rw [sum_append, ← occupation_targets i cs]
      rfl

/-- (K1b) the carried term adds over the classes of one side -/
theorem cov_targets (g : ℕ → ℤ) (L : List ℕ) :
    ∀ cs : List ((List Bool → List Bool) × List (List Bool)),
    cov (occupation (targets cs)) g L = sum (fun c => cov (occupation (c.2.map c.1)) g L) cs
  | [] => Partition.cov_const_left _ g 0 L (fun _ _ => rfl)
  | c :: cs => by
      show cov (occupation (c.2.map c.1 ++ targets cs)) g L
        = cov (occupation (c.2.map c.1)) g L + sum (fun c => cov (occupation (c.2.map c.1)) g L) cs
      rw [cov_occupation_append, cov_targets g L cs]

/-- (K1b) the carried term is the sum over pairs of classes of the pair's carried term -/
theorem cov_classes (L : List ℕ) (cs ds : List ((List Bool → List Bool) × List (List Bool))) :
    cov (occupation (targets cs)) (occupation (targets ds)) L
      = sum (fun c => sum (fun d => cov (occupation (c.2.map c.1)) (occupation (d.2.map d.1)) L) ds)
          cs := by
  rw [cov_targets]
  apply sum_congr_mem
  intro c _
  rw [cov_symm (occupation (c.2.map c.1)), cov_targets]
  apply sum_congr_mem
  intro d _
  exact cov_symm _ _ _

/-- (K1b) maps that keep the mass: the mass of the targets is the swarm's mass, class by class -/
theorem mass_targets (cs : List ((List Bool → List Bool) × List (List Bool)))
    (hm : ∀ c ∈ cs, ∀ p ∈ c.2, numOnes (c.1 p) = numOnes p) :
    sum (fun p => (numOnes p : ℤ)) (targets cs)
      = sum (fun c => sum (fun p => (numOnes p : ℤ)) c.2) cs := by
  rw [sum_targets]
  apply sum_congr_mem
  intro c hc
  apply sum_congr_mem
  intro p hp
  show ((numOnes (c.1 p) : ℕ) : ℤ) = numOnes p
  rw [hm c hc p hp]

/-- (K1b) THE LAW IN THE SWARM'S OWN MASSES, FOR ANY NUMBER OF CLASSES. If every map keeps the
length and the mass on its class: `A × Σ_{pairs of classes} pairCount = (Σ masses) × (Σ masses)
+ Σ_{pairs of classes} cov`, the carried term added pair by pair. -/
theorem classes_law_split (A : ℕ) (cs ds : List ((List Bool → List Bool) × List (List Bool)))
    (hc : ∀ c ∈ cs, ∀ p ∈ c.2, (c.1 p).length = A)
    (hd : ∀ d ∈ ds, ∀ q ∈ d.2, (d.1 q).length = A)
    (hmc : ∀ c ∈ cs, ∀ p ∈ c.2, numOnes (c.1 p) = numOnes p)
    (hmd : ∀ d ∈ ds, ∀ q ∈ d.2, numOnes (d.1 q) = numOnes q) :
    (A : ℤ) * sum (fun c => sum (fun d => pairCount c d) ds) cs
      = sum (fun c => sum (fun p => (numOnes p : ℤ)) c.2) cs
          * sum (fun d => sum (fun q => (numOnes q : ℤ)) d.2) ds
        + sum (fun c => sum (fun d =>
            cov (occupation (c.2.map c.1)) (occupation (d.2.map d.1)) (cells A)) ds) cs := by
  rw [← coin_targets, classes_law A cs ds hc hd, mass_targets cs hmc, mass_targets ds hmd,
    cov_classes]

/-! ## (K1c) The carry is zero -/

/-- (K1c) THE CARRY ZERO, LEFT: the target occupation of the first side uniform over the cells -/
theorem classes_uniform_left (A : ℕ) (cs ds : List ((List Bool → List Bool) × List (List Bool)))
    (hc : ∀ c ∈ cs, ∀ p ∈ c.2, (c.1 p).length = A)
    (hd : ∀ d ∈ ds, ∀ q ∈ d.2, (d.1 q).length = A)
    (hmc : ∀ c ∈ cs, ∀ p ∈ c.2, numOnes (c.1 p) = numOnes p)
    (hmd : ∀ d ∈ ds, ∀ q ∈ d.2, numOnes (d.1 q) = numOnes q)
    (c₀ : ℤ) (uniform : ∀ i, i < A → occupation (targets cs) i = c₀) :
    (A : ℤ) * sum (fun c => sum (fun d => pairCount c d) ds) cs
      = sum (fun c => sum (fun p => (numOnes p : ℤ)) c.2) cs
          * sum (fun d => sum (fun q => (numOnes q : ℤ)) d.2) ds := by
  rw [← coin_targets, uniform_left A _ _ (targets_length A cs hc) (targets_length A ds hd) c₀ uniform,
    mass_targets cs hmc, mass_targets ds hmd]

/-- (K1c) THE CARRY ZERO, RIGHT: the target occupation of the second side uniform -/
theorem classes_uniform_right (A : ℕ) (cs ds : List ((List Bool → List Bool) × List (List Bool)))
    (hc : ∀ c ∈ cs, ∀ p ∈ c.2, (c.1 p).length = A)
    (hd : ∀ d ∈ ds, ∀ q ∈ d.2, (d.1 q).length = A)
    (hmc : ∀ c ∈ cs, ∀ p ∈ c.2, numOnes (c.1 p) = numOnes p)
    (hmd : ∀ d ∈ ds, ∀ q ∈ d.2, numOnes (d.1 q) = numOnes q)
    (c₀ : ℤ) (uniform : ∀ i, i < A → occupation (targets ds) i = c₀) :
    (A : ℤ) * sum (fun c => sum (fun d => pairCount c d) ds) cs
      = sum (fun c => sum (fun p => (numOnes p : ℤ)) c.2) cs
          * sum (fun d => sum (fun q => (numOnes q : ℤ)) d.2) ds := by
  rw [← coin_targets, uniform_right A _ _ (targets_length A cs hc) (targets_length A ds hd) c₀ uniform,
    mass_targets cs hmc, mass_targets ds hmd]

/-- classes each a whole swarm `swarm A mᵢ` turned by `shiftN kᵢ`, from a list of pairs `(kᵢ, mᵢ)` -/
def turned (A : ℕ) (ks : List (ℕ × ℕ)) : List ((List Bool → List Bool) × List (List Bool)) :=
  ks.map (fun km => (shiftN km.1, swarm A km.2))

theorem turned_length (A : ℕ) (ks : List (ℕ × ℕ)) :
    ∀ c ∈ turned A ks, ∀ p ∈ c.2, (c.1 p).length = A := by
  intro c hc p hp
  obtain ⟨km, _, e⟩ := List.mem_map.mp hc
  subst e
  have hp' : p ∈ swarm A km.2 := hp
  show (shiftN km.1 p).length = A
  rw [length_shiftN, len_swarm hp']

theorem turned_mass (A : ℕ) (ks : List (ℕ × ℕ)) :
    ∀ c ∈ turned A ks, ∀ p ∈ c.2, numOnes (c.1 p) = numOnes p := by
  intro c hc p _
  obtain ⟨km, _, e⟩ := List.mem_map.mp hc
  subst e
  exact FullTurn.numOnes_shiftN km.1 p

/-- the mass of turned whole swarms: `Σ mᵢ × C(A, mᵢ)` -/
theorem turned_masses (A : ℕ) (ks : List (ℕ × ℕ)) :
    sum (fun c => sum (fun p => (numOnes p : ℤ)) c.2) (turned A ks)
      = sum (fun km => (km.2 : ℤ) * (A.choose km.2 : ℤ)) ks := by
  unfold turned
  rw [sum_map]
  apply sum_congr_mem
  intro km _
  exact swarm_mass A km.2

/-- (K1c) THE TARGET OCCUPATION OF TURNED WHOLE SWARMS IS UNIFORM, at every cell, for any turns
and any number of classes (`occCount_shiftN`, the per-cell lemma of `shifted_total`). -/
theorem turned_uniform (A : ℕ) (ks : List (ℕ × ℕ)) :
    ∀ i, i < A → occupation (targets (turned A ks)) i = occupation (targets (turned A ks)) 0 := by
  intro i hi
  cases A with
  | zero => exact absurd hi (Nat.not_lt_zero i)
  | succ n =>
      have per : ∀ (k m j : ℕ), j ≤ n →
          occupation ((swarm (n + 1) m).map (shiftN k)) j = occCount 0 m (allAddr (n + 1)) := by
        intro k m j hj
        show sum (fun p => bit (occ p j)) ((swarm (n + 1) m).map (shiftN k)) = _
        rw [sum_map]
        exact occCount_shiftN n m k j hj
      rw [occupation_targets, occupation_targets]
      unfold turned
      rw [sum_map, sum_map]
      apply sum_congr_mem
      intro km _
      show occupation ((swarm (n + 1) km.2).map (shiftN km.1)) i
        = occupation ((swarm (n + 1) km.2).map (shiftN km.1)) 0
      rw [per km.1 km.2 i (Nat.le_of_lt_succ hi), per km.1 km.2 0 (Nat.zero_le n)]

/-- (K1c) THE LAW OF TURNED WHOLE SWARMS, ANY NUMBER OF CLASSES. Each class a whole swarm turned
by any amount: `A × Σ_{pairs of classes} pairCount = (Σ mᵢ C(A, mᵢ)) × (Σ nⱼ C(A, nⱼ))`,
exactly. -/
theorem turned_law (A : ℕ) (ks ls : List (ℕ × ℕ)) :
    (A : ℤ) * sum (fun c => sum (fun d => pairCount c d) (turned A ls)) (turned A ks)
      = sum (fun km => (km.2 : ℤ) * (A.choose km.2 : ℤ)) ks
          * sum (fun lm => (lm.2 : ℤ) * (A.choose lm.2 : ℤ)) ls := by
  rw [classes_uniform_left A _ _ (turned_length A ks) (turned_length A ls) (turned_mass A ks)
    (turned_mass A ls) _ (turned_uniform A ks), turned_masses, turned_masses]

/-- (K1c) one pair of turned classes totals the population's total (`shifted_total`) -/
theorem pair_turned (A k l m n : ℕ) :
    pairCount (shiftN k, swarm A m) (shiftN l, swarm A n) = total A m n :=
  shifted_total A m n k l

/-- (K1c) THE INSTANCE WITH FOUR CLASSES ON EACH SIDE (four hop directions on a grid). -/
theorem four_classes (A k₁ k₂ k₃ k₄ m₁ m₂ m₃ m₄ l₁ l₂ l₃ l₄ n₁ n₂ n₃ n₄ : ℕ) :
    (A : ℤ) * sum (fun c => sum (fun d => pairCount c d)
        (turned A [(l₁, n₁), (l₂, n₂), (l₃, n₃), (l₄, n₄)]))
        (turned A [(k₁, m₁), (k₂, m₂), (k₃, m₃), (k₄, m₄)])
      = ((m₁ : ℤ) * (A.choose m₁ : ℤ) + (m₂ : ℤ) * (A.choose m₂ : ℤ)
          + (m₃ : ℤ) * (A.choose m₃ : ℤ) + (m₄ : ℤ) * (A.choose m₄ : ℤ))
        * ((n₁ : ℤ) * (A.choose n₁ : ℤ) + (n₂ : ℤ) * (A.choose n₂ : ℤ)
          + (n₃ : ℤ) * (A.choose n₃ : ℤ) + (n₄ : ℤ) * (A.choose n₄ : ℤ)) := by
  rw [turned_law]
  simp only [sum]
  ring

/-! ## (K1d) The walled class -/

/-- classes whose maps are `unshiftN k` (the walled step on the ring), from pairs `(k, records)` -/
def walledClasses (ws : List (ℕ × List (List Bool))) :
    List ((List Bool → List Bool) × List (List Bool)) :=
  ws.map (fun w => (ClosedWindow.unshiftN w.1, w.2))

theorem walled_length (A : ℕ) (ws : List (ℕ × List (List Bool)))
    (hw : ∀ w ∈ ws, ∀ p ∈ w.2, p.length = A) :
    ∀ c ∈ walledClasses ws, ∀ p ∈ c.2, (c.1 p).length = A := by
  intro c hc p hp
  obtain ⟨w, hw', e⟩ := List.mem_map.mp hc
  subst e
  show (ClosedWindow.unshiftN w.1 p).length = A
  rw [ClosedWindow.length_unshiftN]
  exact hw w hw' p hp

theorem walled_mass (ws : List (ℕ × List (List Bool))) :
    ∀ c ∈ walledClasses ws, ∀ p ∈ c.2, numOnes (c.1 p) = numOnes p := by
  intro c hc p _
  obtain ⟨w, _, e⟩ := List.mem_map.mp hc
  subst e
  exact Counted.numOnes_unshiftN w.1 p

/-- (K1d) THE LAW WITH WALLED CLASSES. Classes whose maps are `unshiftN kᵢ` on records of length
`A` (rings of walled windows): the law of K1a–K1b with the masses of the unturned records. -/
theorem walled_classes_law (A : ℕ) (ws vs : List (ℕ × List (List Bool)))
    (hw : ∀ w ∈ ws, ∀ p ∈ w.2, p.length = A) (hv : ∀ v ∈ vs, ∀ q ∈ v.2, q.length = A) :
    (A : ℤ) * sum (fun c => sum (fun d => pairCount c d) (walledClasses vs)) (walledClasses ws)
      = sum (fun w => sum (fun p => (numOnes p : ℤ)) w.2) ws
          * sum (fun v => sum (fun q => (numOnes q : ℤ)) v.2) vs
        + sum (fun c => sum (fun d =>
            cov (occupation (c.2.map c.1)) (occupation (d.2.map d.1)) (cells A))
            (walledClasses vs)) (walledClasses ws) := by
  have h := classes_law_split A (walledClasses ws) (walledClasses vs) (walled_length A ws hw)
    (walled_length A vs hv) (walled_mass ws) (walled_mass vs)
  rw [show sum (fun c => sum (fun p => (numOnes p : ℤ)) c.2) (walledClasses ws)
      = sum (fun w => sum (fun p => (numOnes p : ℤ)) w.2) ws from sum_map _ _ ws,
    show sum (fun d => sum (fun q => (numOnes q : ℤ)) d.2) (walledClasses vs)
      = sum (fun v => sum (fun q => (numOnes q : ℤ)) v.2) vs from sum_map _ _ vs] at h
  exact h

/-- (K1d) THE WALLED WINDOW IS A CLASS. Inside the slab of the walled window of `m + 1` cells on
axis `b`, the ring after `k` walled steps is the target of the class `(unshiftN k, [its ring])`
(`WalledWindow.wallStepN_ring`): the blocked moves at the walls are inside `walled_classes_law`. -/
theorem walled_window_class (b : Fin 3) (m : ℕ) (x : Fin 3 → ℤ) (s : List Stress.Placed)
    (inside : ∀ p ∈ s, x b ≤ p.1 b ∧ p.1 b ≤ x b + m) (k : ℕ) :
    targets (walledClasses [(k, [ClosedWindow.ring (Window.record (b, true) (Window.run b (m + 1) x) s)
        (Window.record (b, false) (Window.run b (m + 1) x) s)])])
      = [ClosedWindow.ring
          (Window.record (b, true) (Window.run b (m + 1) x) (WalledWindow.wallStepN b (x b) (x b + m) k s))
          (Window.record (b, false) (Window.run b (m + 1) x) (WalledWindow.wallStepN b (x b) (x b + m) k s))] := by
  rw [WalledWindow.wallStepN_ring b m x s inside k]
  rfl

end HopClasses
end Physics
end InformationTheory
