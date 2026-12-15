-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.


module

public import Mathlib.Data.Nat.Notation

/-!
# `Nat.findC`: a choice-free least-witness search

`Nat.find` is built on `WellFounded.fix`, which carries `Classical.choice` on
Lean ≥ 4.37. `Nat.findC` is the same search — the `lbp` relation and the
accessibility proof of Mathlib's `Nat.findX` — but recursed through `Acc.rec`
directly, which is axiom-free. It is a drop-in for `Nat.find`:

* `Nat.findC_spec : p (Nat.findC H)`
* `Nat.findC_min : m < Nat.findC H → ¬p m`
* `Nat.findC_min' : p m → Nat.findC H ≤ m`

The accessibility proof is a theorem, so `Nat.findC` does not evaluate by
kernel reduction (`decide`/`rfl`); it is a term for proofs, not a program.
-/

@[expose] public section

set_option linter.unusedVariables false

namespace Nat

/-- The successor-with-no-witness-below relation of Mathlib's `Nat.findX`, tree-local. -/
def lbpC (p : ℕ → Prop) (m n : ℕ) : Prop :=
  m = n + 1 ∧ ∀ k ≤ n, ¬p k

/-- Every `k` is accessible for `lbpC p` once a witness of `p` exists
(Mathlib's private `wf_lbp`, reproduced). -/
theorem acc_lbpC {p : ℕ → Prop} (H : ∃ n, p n) (k : ℕ) : Acc (lbpC p) k :=
  let ⟨n, pn⟩ := H
  suffices ∀ m k, n ≤ k + m → Acc (lbpC p) k from this _ _ (Nat.le_add_left _ _)
  fun m =>
  Nat.recOn m
    (fun _ kn =>
      ⟨_, fun y r =>
        match y, r with
        | _, ⟨rfl, a⟩ => absurd pn (a _ kn)⟩)
    fun m IH k kn =>
    ⟨_, fun y r =>
      match y, r with
      | _, ⟨rfl, _a⟩ => IH _ (by rw [Nat.add_right_comm]; exact kn)⟩

variable {p : ℕ → Prop} [DecidablePred p] (H : ∃ n, p n)

/-- `Nat.findX` through `Acc.rec` directly (no `WellFounded.fix`). -/
protected def findXC : { n // p n ∧ ∀ m < n, ¬p m } :=
  @Acc.rec ℕ (lbpC p)
    (fun k _ => (∀ n < k, ¬p n) → { n // p n ∧ ∀ m < n, ¬p m })
    (fun m _ IH al =>
      if pm : p m then ⟨m, pm, al⟩
      else
        have hall : ∀ n ≤ m, ¬p n := fun n h =>
          Or.elim (Nat.lt_or_eq_of_le h) (al n) fun e => by rw [e]; exact pm
        IH (m + 1) ⟨rfl, hall⟩ fun n h => hall n (Nat.le_of_succ_le_succ h))
    0 (acc_lbpC H 0) (fun _ h => absurd h (Nat.not_lt_zero _))

/-- The least `n` with `p n`, choice-free. Drop-in for `Nat.find`. -/
protected def findC : ℕ := (Nat.findXC H).val

/-- `Nat.findC H` satisfies `p` (peer of `Nat.find_spec`). -/
protected theorem findC_spec : p (Nat.findC H) := (Nat.findXC H).property.left

/-- Nothing below `Nat.findC H` satisfies `p` (peer of `Nat.find_min`). -/
protected theorem findC_min : ∀ {m : ℕ}, m < Nat.findC H → ¬p m :=
  @(Nat.findXC H).property.right

/-- `Nat.findC H` is at most any witness (peer of `Nat.find_min'`). -/
protected theorem findC_min' {m : ℕ} (h : p m) : Nat.findC H ≤ m :=
  Nat.le_of_not_gt fun l => Nat.findC_min H l h

end Nat
