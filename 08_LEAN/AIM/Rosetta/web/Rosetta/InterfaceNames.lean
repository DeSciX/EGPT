
/-!
# The names of an interface, as the checks of the build read them

THIS FILE'S ONE JOB is the two rules about an interface's names that more than one check of the
build reads; it is no check. THE MEMBER A CONTRACT BELONGS TO (`memberOfContract`): a contract
`x_y` belongs to the member `x`; a contract with no `_` is the member of its own name. WHAT A
DERIVED DEFINITION IS (`derivedOn`): a definition `<interface>.<name>` that is no field. They are
called by `Conformance.lean::conformance`, `TermCheck.lean::termCheck` and
`FormCheck.lean::formCheck`.
Declares: `memberOfContract`, `derivedOn`.
-/
