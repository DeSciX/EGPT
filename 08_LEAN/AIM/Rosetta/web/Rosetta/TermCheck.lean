import Rosetta.Stone
import Rosetta.Source
import Rosetta.InterfaceNames

/-!
# The term check: a check of the build

It reads the enumeration of a stone's terms, an interface (a structure) and the enumeration of
the interface's members. The build stops, by the clause NO NAME, when a term has the name of no
signature of the interface, no member, and no definition derived on the interface
(`InterfaceNames.lean::derivedOn`).
Declares: `termCheck`.
-/
