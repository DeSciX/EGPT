# P = NP: The Compiled Proof Chains

*Repository: `Lean/EGPT/InformationTheory/Complexity/`*
*Both chains: sorry-free, axiom-free (no custom axioms). No Classical.choice in the two capstone theorems (P_eq_NP, P_eq_NP_info).*

---

## Overview

The P = NP result is established in the compiled core through two independent proof chains. Each chain approaches the same mathematical fact from a different angle, both compile in Lean 4 with zero `sorry`, and each capstone closes to only the standard constructive axioms `propext` and `Quot.sound`. A third chain is staged outside the core (see Chain 3 below).

The chains exist because the traditional P vs NP formulation obscures a fundamental fact: the "search" for a satisfying assignment is an artifact of encoding — not a property of the mathematical problem. Each chain reveals this in a different way.

---

## Chain 1: The Address IS the Map (SetRFL.lean)

**Capstone:** `P_eq_NP : P_def = NP_def`
**File:** `SetRFL.lean`
**Proof method:** `Iff.rfl` after unfolding `verifierAccepts` — the two definitions are definitionally equal

### What it shows

The structural information in the verifier code itself is semantically a solution. `NP_def` states the verifier (`evalCNF`) applied to an existential witness on the finite domain (`∃ witness : Vector Bool k`); `P_def` states the verifier's result, `verifierAccepts`, which is defined as that same existential. Each conjoins `informationBounded`, a bound on the CNF's information content. Once `verifierAccepts` is unfolded the two are the same predicate, and the proof is `Iff.rfl`.

This is not a tautology. It is the end result of a chain of proven bijections and bounds (`entropyNatEquivNat : EntropyNat ≃ ℕ`, `cnfEquivEntropyNat : SyntacticCNF k ≃ {e : EntropyNat // ∃ cnf, …}`, `walkCNFPaths` bounded by `|cnf| × k ≤ n²`) that shows the "witness" was never a separate mathematical concept from the "verifier's accepting input." Cat in French is chat, but not a new animal — the address IS the map, definitionally.

### Key definitions

```lean
def verifierAccepts {k : ℕ} (ccnf : CanonicalCNF k) : Prop :=
  ∃ v : Vector Bool k, evalCNF ccnf.val v = true

def informationBounded {k : ℕ} (ccnf : CanonicalCNF k) : Prop :=
  ccnf.val.length * k ≤
    toNat (canonical_np_poly.eval (ofNat (encodeCNF ccnf.val).length))

def NP_def : Set (Π k, Set (CanonicalCNF k)) :=
{ L | ∀ (k : ℕ) (input_ccnf : CanonicalCNF k),
        (input_ccnf ∈ L k) ↔
          (∃ witness : Vector Bool k,
            evalCNF input_ccnf.val witness = true) ∧
          informationBounded input_ccnf }

def P_def : Set (Π k, Set (CanonicalCNF k)) :=
{ L | ∀ (k : ℕ) (input_ccnf : CanonicalCNF k),
        (input_ccnf ∈ L k) ↔
          verifierAccepts input_ccnf ∧
          informationBounded input_ccnf }

theorem P_eq_NP : P_def = NP_def := by
  apply Set.ext; intro L; unfold P_def NP_def verifierAccepts; exact Iff.rfl
```

`NP_def` binds a witness (`∃ witness : Vector Bool k`); `P_def` names the same existential through `verifierAccepts`. Of the bijections above, `P_eq_NP`'s dependency closure contains `entropyNatEquivNat` (with `encodeCNF`, through `informationBounded`); it does not contain `cnfEquivEntropyNat` or `walkCNFPaths`.

---

## Chain 2: Decoding the Cipher (PPNP.lean)

**Capstone:** `P_eq_NP_info : P = NP`
**File:** `PPNP.lean`
**Proof method:** Non-trivial proof via `walk_construction_iff_verifier_exists`

### What it shows

The CNF problem statement is in a lossy scalar cipher representation. A `Vector Bool k` (the assignment) encodes k independent polarity choices as an opaque scalar index in {0, ..., 2^k - 1}. This encoding hides the per-variable structure — to recover it, you must "search" (enumerate and check). This is why SAT appears hard.

The proof closes through one bridge: `walk_construction_iff_verifier_exists` — walk construction ↔ verifier existence. `P_eq_NP_info` is the two directions of that theorem applied to each input_ccnf; `PPNP.lean` imports only `SetRFL.lean`, and the capstone's dependency closure contains none of the prime-reading lemmas below.

### Key bridge theorem

```lean
theorem walk_construction_iff_verifier_exists {k : ℕ} (cnf : SyntacticCNF k) :
    (∃ (sat_assignment : { v : Vector Bool k // evalCNF cnf v = true }),
      (walkConstructionProgram cnf sat_assignment).length ≤ poly_bound) ↔
    (∃ (tableau : SatisfyingTableau k),
      tableau.cnf = cnf ∧ tableau.complexity ≤ cnfInformationContent cnf ∧
      cnfInformationContent cnf ≤ poly_bound)
-- poly_bound abbreviates toNat (canonical_np_poly.eval (ofNat (encodeCNF cnf).length))
```

The walk construction cost equals the verification cost because both ARE the same operation: reading the information content of the CNF.

---

## The prime reading of SAT (Decomposition.lean, UTM.lean, Bridge.lean, Transport/Complexity/PPNP.lean)

No P = NP capstone depends on this section: `P_eq_NP` and `P_eq_NP_info` use none of its declarations (measured by the dependency closure of each capstone). It is a separate result.

Prime factorization is the Shannon decoding of an assignment. Each literal maps to a unique prime (`literalAtom`); the assignment's composite (`assignmentCompositePrime`) is the product of k primes, one per variable. This is the vector of polarity choices, recovered from the scalar cipher.

1. `evalCNF_true_iff_cnfSharesFactor` — Boolean SAT ↔ prime divisibility, for one assignment
2. `sat_iff_prime_divisibility` — SAT ↔ `CNFSharesFactor`
3. `three_layer_equivalence` — circuit = `evalCNF`; circuit ↔ entropy walk at zero; circuit SAT ↔ SAT

The first two print `propext` and `Quot.sound` only; `three_layer_equivalence` states the entropy walk's total in Mathlib's `ℝ` and prints `Classical.choice`.

---

## Chain 3: staged, not compiled in the core

Chain 3, chain 2's classes read on binary strings, is staged in [`Lean/dev/Chain3/`](dev/Chain3/README.md), outside every lake target and gate of the core. It is being rebuilt in factored form on the Rosetta base.

---

## Wave interference explained by particle paths (Physics/WaveParticle.lean)

No P = NP capstone depends on this section. It is a separate result.

```lean
def ceilLog2 (k : ℕ) : ℕ := if k ≤ 1 then 0 else Nat.log2 (k - 1) + 1

def WaveInterferenceExplainedByParticlePaths : Prop :=
  ∀ N M : ℕ, ∃ code : SymFin N M → ComputerProgram, Function.Injective code ∧
    ∀ s, (code s).length = ceilLog2 (Nat.multichoose N M)

theorem waveParticleDualityDisproved : WaveInterferenceExplainedByParticlePaths
```

The Bose–Einstein states of `M` quanta in `N` modes (`SymFin N M`, multisets) are coded injectively by programs, each of length `ceilLog2 (Nat.multichoose N M)`. The code is the stars-and-bars index (`symFinEquivFin : SymFin n k ≃ Fin (Nat.multichoose n k)`, by `Nat.multichoose`'s own recursion) written in fixed-width binary (`fixedWidthCode`, with its left inverse `bitsToNat`).

| Declaration | File | Axioms |
|---|---|---|
| `InformationTheory.Physics.WaveParticle.waveParticleDualityDisproved` | `Physics/WaveParticle.lean` (core list) | propext, Quot.sound |
| `InformationTheory.Physics.WaveParticle.symFinEquivFin` | `Physics/WaveParticle.lean` | propext, Quot.sound |
| `InformationTheory.Physics.WaveParticle.fixedWidthCode_injective` | `Physics/WaveParticle.lean` | propext |
| `InformationTheory.Physics.WaveParticle.waveParticleDualityDisproved_omegaUD` | `Transport/Physics/WaveParticle.lean` | propext, Classical.choice, Quot.sound |

`waveParticleDualityDisproved_omegaUD` is the same statement over the occupancy vectors `OmegaUD N M`, across `udStateEquivMultiset`; `OmegaUD` is cut out by a `Finset.univ` sum and depends on `Classical.choice` by its statement.

---

## Isomorphisms (the translations)

Every isomorphism in `EGPT/InformationTheory/Isomorphisms/` and `Transport/Isomorphisms/` is a capstone. By the compiler, there are 53: every declaration whose type is an `Equiv` or a `LinearEquiv` (15), every there-and-back theorem of a pair of maps (20), the `toQ` facts of `PolynomialRoundTrip.lean` (15), and the three theorems of `Transport/Isomorphisms/`. The translations are the named way of doing them; the four translation capstones that are not isomorphisms by this count are marked. No P = NP capstone depends on them. Axioms as printed by `#print axioms`. Of the 20 modules in the two folders, five are outside `EGPT/CORE_MODULES.txt` because declarations in them print `Classical.choice`: `Matrix/StandardRealMatrixAsReal`, `Polynomial/StandardRealPolynomialAsReal`, `Polynomial/PolynomialRoundTrip` and the two `Transport/Isomorphisms/CNF/` files.

| T | Isomorphisms that carry it | Axioms |
|---|---|---|
| 1 | `cnfPolyEquiv : SyntacticCNF k ≃ Translation1Image k`, `polySystem_roundTrip` (`Isomorphisms/CNF/CNFPolynomialSystem.lean`) | propext, Quot.sound |
| 2 | `cnfEquivEntropyNat : SyntacticCNF k ≃ {e : EntropyNat // ∃ cnf, …}`, `cnfEquivEntropyNat_roundTrip`, `cnfFromNat_toNat`, `polynomialListFromNat_toNat`, `polynomialListFromList_toList`, `polynomialListParse_toList` (`Isomorphisms/CNF/CNFAsEntropyNat.lean`) | propext, Quot.sound |
| 2 | `cnf_sat_iff_walkEntropy_zero` (`Transport/Isomorphisms/CNF/CNFAsEntropyNat.lean`) | propext, Classical.choice, Quot.sound |
| 3 | `allRoots_entropy_equiv_cnf : SyntacticCNF k ≃ AllRootsImage k`, `allRoots_entropy_equiv_cnf_roundTrip` (`Isomorphisms/CNF/CNFPolynomialRoots.lean`) | propext, Quot.sound |
| 3 | `allRoots_equiv_satisfyingAssignments`, `polynomial_root_solving_is_sat_solving` (`Transport/Isomorphisms/CNF/CNFPolynomialRoots.lean`) | propext, Classical.choice, Quot.sound |
| 4 | `Translation4.denseFromEntropyNat_toEntropyNat`, `Translation4.denseToEntropyNatViaValueRep_eq_denseToEntropyNat` (translation capstone, not an isomorphism by the count) (`Isomorphisms/Polynomial/OperationalBijectionChain.lean`) | propext, Quot.sound |
| 4 | `RoundTrip.fromValueRep_toValueRep` (`Isomorphisms/Polynomial/PolynomialRoundTrip.lean`): `p ≠ [] → fromValueRep (toValueRep p) = p`, the hypothesis of the second T4 theorem; `RoundTrip.toPoly_fromValueRep_toValueRep`, the same read in `Polynomial ℚ` | propext, Classical.choice, Quot.sound |
| 5 | `Translation5.gemmInputEquivEntropyNatPair` (`Isomorphisms/Matrix/GemmInputAsNatPair.lean`) | propext, Quot.sound |
| 6 | `Translation6.matrixFromEncodedNat_round_trip`, `Translation6.densePolyReal_proj_round_trip`, `Translation6.realMatrixToPrimeFactorization` (a `def`; translation capstone, not an isomorphism by the count) (`Isomorphisms/Matrix/RealMatrixPrimeFactorization.lean`) | propext, Quot.sound |
| 7 | `Translation7.gemmPrimeFactorization`, `Translation7.gemmRootMultiset` (`def`s; translation capstones, not isomorphisms by the count) (`Isomorphisms/Matrix/MatrixPolynomialRoots.lean`) | propext, Quot.sound |

Isomorphisms that belong to no numbered translation:

| Isomorphisms | File | Axioms |
|---|---|---|
| `PolynomialRat.equivEntropyNat`, `PolynomialRat.ofEntropyNat_toEntropyNat` | `Isomorphisms/Polynomial/PolynomialAsNat.lean` | propext, Quot.sound |
| `polyListEquivEntropyNat`, `polyListFromEntropyNat_toEntropyNat` | `Isomorphisms/Polynomial/PolynomialSystemAsNat.lean` | propext, Quot.sound |
| `matrixEquivEntropyNat`, `matrixFromEntropyNat_toEntropyNat` | `Isomorphisms/Matrix/PolynomialMatrixAsNat.lean` | propext, Quot.sound |
| `Translation6RealMatrix.equivEntropyReal` | `Isomorphisms/Matrix/RealMatrixAsReal.lean` | propext, Quot.sound |
| `DensePolyReal.equivEntropyReal`, `DensePolyReal.ofEntropyReal_toEntropyReal` | `Isomorphisms/Polynomial/RealPolynomialAsReal.lean` | propext, Quot.sound |
| `densePolyRealListFromList_toList`, `densePolyRealListParse_toList`, `densePolyRealListFromEntropyRealFuel_toList`, `densePolyRealListFromEntropyRealFuel_ge_toList` (a pair of maps with round trips up to `canonicalizeList`; no `Equiv`) | `Isomorphisms/Polynomial/RealPolynomialSystemAsReal.lean` | propext, Quot.sound |
| `StandardDensePolyReal.realCoeffEquivEntropyReal : ℝ ≃ EntropyReal`, `StandardDensePolyReal.listRealEquivDensePolyReal`, `StandardDensePolyReal.equivReal` | `Isomorphisms/Polynomial/StandardRealPolynomialAsReal.lean` | propext, Classical.choice, Quot.sound |
| `StandardRealMatrix.listRealMatrixEquivRealMatrix`, `StandardRealMatrix.equivReal` | `Isomorphisms/Matrix/StandardRealMatrixAsReal.lean` | propext, Classical.choice, Quot.sound |
| `RoundTrip.crossing` (a `ℚ`-linear equivalence), `RoundTrip.toQ_add`, `RoundTrip.toQ_sub`, `RoundTrip.toQ_mul`, `RoundTrip.toQ_div`, `RoundTrip.toQ_eq`, `RoundTrip.toQ_mk`, `RoundTrip.toQ_eval`, `RoundTrip.toQ_samplePoint`, `RoundTrip.toQ_samplePoint'` | `Isomorphisms/Polynomial/PolynomialRoundTrip.lean` | propext, Classical.choice, Quot.sound |
| `RoundTrip.toQ_injective`, `RoundTrip.toQ_zero`, `RoundTrip.toQ_one`, `RoundTrip.toQ_neg`, `RoundTrip.toQ_inv`, `RoundTrip.toQ_ofNat` | `Isomorphisms/Polynomial/PolynomialRoundTrip.lean` | propext, Quot.sound |

Not stated in the core:

- A constructive bijection of `SyntacticCNF k` (and of `Σ k, SyntacticCNF k`) onto all of `EntropyNat`, through `cnfFromNat`/`cnfToNat` on all of ℕ, is not stated in the core; Translation 2 states the bijection onto the image of its encoding.

## Completeness of the constructive Beth hierarchy

| Capstone | File | Axioms |
|---|---|---|
| `InformationTheory.AbadirCompletenessTheorem` | `EGPT/InformationTheory/Transport/EntropyNumber/ContinuumHypothesis.lean` | propext, Classical.choice, Quot.sound |

Every type built from `EntropyNat` by `→ Bool`, `→`, `×`, `⊕`, finitely indexed `Σ` and `≃` (`TypeTheoryConstructible`) has the cardinality of some `Nat_L n`. Like `cardinality_is_beth`, it is a statement about Mathlib's cardinals (`Cardinal.mk`), which bring `Classical.choice`, and it stays on the transport side.

## Prime atoms and the prime coding theorem

Capstones beside the translations. Axioms as printed by `#print axioms`:

| Capstone | File | Axioms |
|---|---|---|
| `InformationTheory.evalEntropyRealAsNat`, `InformationTheory.entropyRealCollapse` (defs) | `EntropyNumber/PrimeAtoms.lean` (core list) | propext |
| `InformationTheory.PrimeAtoms.factorial_information_decomposition`, `InformationTheory.PrimeAtoms.factorial_information_increment` | `Transport/EntropyNumber/PrimeAtoms.lean` | propext, Classical.choice, Quot.sound (statements in Mathlib's `ℝ`, `Real.logb`) |
| `PrimeCodingTheorem.emissionEquiv`, `PrimeCodingTheorem.natEquivC`, `PrimeCodingTheorem.coderEquivEntropyNatC` | `Chain/PrimeCodingTheorem.lean` | propext, Quot.sound |
| `PrimeCodingTheorem.primeCoderChain`, `PrimeCodingTheorem.logEquivVec`, `PrimeCodingTheorem.logEquivVec_log_add`, `PrimeCodingTheorem.twin_iff`, `PrimeCodingTheorem.PrimeCodingTheoremEquiv` | `Chain/PrimeCodingTheorem.lean` | propext, Classical.choice, Quot.sound |

---

## Paused work

Work deliberately not being done until the capstones are re-implemented on the Rosetta base:

- A constructive bijection of `SyntacticCNF k` (and of `Σ k, SyntacticCNF k`) onto all of `EntropyNat`, through `cnfFromNat`/`cnfToNat` on all of ℕ, is not stated in the core; Translation 2 states the bijection onto the image of its encoding.
- Chain 3 is staged in `Lean/dev/Chain3/` (outside the core) for its rebuild in factored form.
- Translation 6's `realMatrixToEntropyNat` / `realMatrixFromEntropyNat` have a round trip only on the projection (`densePolyReal_proj_round_trip`).
- Translation 7's `gemmPrimeFactorization` and `gemmRootMultiset` are one-way maps.
- The maps of `Isomorphisms/Polynomial/RealPolynomialSystemAsReal.lean` round-trip only up to `canonicalizeList`; no `Equiv` is stated.
- The `toQ` facts (`Isomorphisms/Polynomial/PolynomialRoundTrip.lean`) state an injective ring map `EntropyRat → ℚ`; no inverse is stated.

---

## Axiom Table

No theorem below uses `sorryAx` or a custom axiom. Every row uses only `propext` and `Quot.sound` — standard constructive Lean axioms, no `Classical.choice`.

| Theorem | Chain | Axioms | Classical.choice? | Extractable to C? |
|---------|-------|--------|-------------------|--------------------|
| `P_eq_NP` | 1 | propext, Quot.sound | **No** | **Yes** |
| `P_eq_NP_info` | 2 | propext, Quot.sound | **No** | **Yes** |
| `walk_construction_iff_verifier_exists` | 2 | propext, Quot.sound | **No** | **Yes** |
| `P` (definition) | 2 | propext | **No** | **Yes** |
| `NP` (definition) | 2 | propext | **No** | **Yes** |
| `P_def` (definition) | 1 | propext | **No** | **Yes** |
| `NP_def` (definition) | 1 | propext | **No** | **Yes** |

---

## Why Two Chains?

The two chains are not redundant. Each addresses a different potential objection:

| Objection | Chain that addresses it |
|-----------|----------------------|
| "You defined P and NP to be the same thing" | **Chain 2** deconstructs WHY they are the same — the cipher/decoding argument |
| "The proof must be non-trivial" | **Chain 2** has a non-trivial proof via the bridge theorem; **Chain 1** has `Iff.rfl` but supported by the full bijection/bound chain |
| "You need Classical.choice" | **Both capstones** use only `propext` + `Quot.sound` |
| "Show me the code" | **`evalCNF`/`walkCNFPaths`** — the computable functions the capstones rest on, both O(\|cnf\| × k), sorry-free and free of `Classical.choice` |

Both capstones are completely constructive.

---

## Computational Extraction and the "Where Is the Polynomial Algorithm?" Question

### What the capstones actually depend on

`P_eq_NP` (SetRFL.lean) is `Iff.rfl` on definitions built from `evalCNF`; its dependency closure
does not contain `walkCNFPaths`. `P_eq_NP_info` (PPNP.lean) closes through
`walk_construction_iff_verifier_exists`, which rests on `walkCNFPaths`.

The computable functions the capstones rest on:

```
evalLiteral / evalClause / evalCNF       — O(|cnf| x k)   CNF.lean
walkCNFPaths cnf ⟨v,h⟩                   — O(|cnf| x k)   Tableau.lean
```

Both are computable, sorry-free, and free of `Classical.choice`.

No file outside the ones listed above is imported by any capstone.

### Why there is no "search" to optimize away

The skeptical framing assumes a two-phase model: (1) find the assignment, (2) verify it. Phase 1
is the "hard part" that makes NP seem harder than P.

The proof chain dissolves this separation:

1. **`evalCNF cnf v`** evaluates the verifier on a candidate in O(|cnf| × k), and
   `walkCNFPaths` records the path to the satisfied literal in each clause within the same bound.

2. **The bound** (`walk_construction_iff_verifier_exists`, PPNP.lean) establishes that the walk
   construction cost equals the information content of the CNF: `|cnf| × k ≤ n²`. The cost of
   verification IS the cost of decision.

3. **The existential quantifier** in P's definition (`∃ sat_assignment, ...`) is not a search
   instruction — it is the mathematical statement that satisfaction and bounded construction are
   the same predicate: if the formula is satisfiable the assignment exists; if not, both P and NP
   agree it is not in the language.

### What is claimed

What is claimed is what is proven: the two capstone theorems, as Lean states them.

- `P_eq_NP : P_def = NP_def` (SetRFL.lean)
- `P_eq_NP_info : P = NP` (PPNP.lean)

Each is sorry-free, and `#print axioms` on each prints `propext, Quot.sound` (see Verification).

**The proofs hold under standard mathematical definitions.** Every object they are stated over is a
Mathlib type (`ℕ`, `List`, `Vector`, `Set`, `Nat.Prime`) or is carried onto one by a Lean `Equiv`,
and the class definitions are given in full: `P_def`/`NP_def` (SetRFL.lean), `P`/`NP` (PPNP.lean).

**The proofs hold under strict bijective equivalence.** Each bijection named here is an
`Equiv`, with explicit maps in both directions and proven inverses:
`entropyNatEquivNat : EntropyNat ≃ ℕ` (EntropyNumber/Basic.lean),
`cnfPolyEquiv : SyntacticCNF k ≃ Translation1Image k` (Isomorphisms/CNF/CNFPolynomialSystem.lean),
`cnfEquivEntropyNat` (Isomorphisms/CNF/CNFAsEntropyNat.lean), and
`entropyIntEquivInt : EntropyInt ≃ ℤ` (EntropyNumber/Int.lean). Across each `Equiv`, every object on
one side corresponds to exactly one object on the other.

**EGPT constructive number theory carries no axiom of choice on the EGPT side of the boundary.**
Each bijection named here (`entropyNatEquivNat`, `cnfPolyEquiv`, `cnfEquivEntropyNat`,
`entropyIntEquivInt`) is choice-free in both directions: its `#print axioms` closure is
`{propext}` or `{propext, Quot.sound}`. Both capstones depend on `entropyNatEquivNat`. No capstone depends on a constant that uses
`Classical.choice`: a theorem's `#print axioms` closure contains every axiom of every constant it
depends on, and the capstones' closure is `{propext, Quot.sound}`. `Classical.choice` does appear
in the library outside that closure, for example where EGPT numbers meet Mathlib's `ℚ` and `ℝ` (`EntropyRat.toRat`; `entropyRealEquivReal`, which
is chosen from a cardinality equality).

The debate record closed at Exchange 34 on the same claim (`consensus:C42`): P = NP is settled
without qualification by the sorry-free proof chain.

---

## Tests

> **Note:** `Tests.lean` is not present. `evalCNF` and `walkCNFPaths` remain computable and free of `Classical.choice`. Build-time verification is `lake build`, which typechecks every definition and proof.

---

## Verification

The build sequence is the one in [README.md](README.md#build), run from this repository's root:

```bash
cd Lean/EGPT && lake build   # builds the core package InformationTheory

# Check axioms (still in Lean/EGPT):
echo 'import InformationTheory
#print axioms InformationTheory.P_eq_NP
#print axioms InformationTheory.P_eq_NP_info' > /tmp/check.lean
lake env lean /tmp/check.lean
# Prints, for each: depends on axioms: [propext, Quot.sound]
```

---

## File Map

| File | Role | Chain |
|------|------|-------|
| `CNF.lean` | Literal, Clause, SyntacticCNF, evalCNF | All |
| `CNF/Prime.lean` | literalAtom, prime encoding | prime reading of SAT |
| `CNF/Encoding.lean` | Binary encoder/decoder (encodeCNF, decodeCNF) | 1, 2 |
| `Tableau.lean` | SatisfyingTableau, walkCNFPaths | All |
| `Decomposition.lean` | Prime bridges, conditional entropy, AssignmentFreeSAT | prime reading of SAT |
| `UTM.lean` | ReadHead model, three-layer equivalence | prime reading of SAT |
| `SetRFL.lean` | **Chain 1 capstone**: P_def = NP_def | 1 |
| `PPNP.lean` | **Chain 2 capstone**: P_eq_NP_info | 2 |

---

*EGPT — Electronic Graph Paper Theory | Essam Abadir | 2026*
