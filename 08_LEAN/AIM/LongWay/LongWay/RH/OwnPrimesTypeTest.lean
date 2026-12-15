-- EGPT — Electronic Graph Paper Theory
-- Copyright (C) 2026 Essam Abadir
-- Licensed under the DeSciX Community Source Code License (DCSL) v1.0.
-- See LICENSE and DeSciX_Community_License_v1.pdf in the repository root.
-- Provided WITHOUT ANY WARRANTY. See the DCSL for details.

module

public import LongWay.RH.OwnPrimes
public import InformationTheory.EntropyNumber.ContinuumHypothesis
public import LongWay.Source.CountPrice

/-!
# The type test of the owner's two types

`TypeTheoryConstructible PosEntropyNat` through `oneMoreUnit` (a count and the count with one
unit more), and `TypeTheoryConstructible SourceRecord` through the owner
`EntropyNat.givesItsOwnPrimes`. The proof terms use only `.base`, `.equiv` and Equivs whose two
sides are on the source.
-/

@[expose] public section

namespace InformationTheory

namespace EntropyNat

/-- **THE TYPE TEST: the source's records**, through the owner. -/
theorem sourceRecord_constructible : TypeTheoryConstructible SourceRecord :=
  .equiv posEntropyNat_constructible givesItsOwnPrimes

end EntropyNat

end InformationTheory
