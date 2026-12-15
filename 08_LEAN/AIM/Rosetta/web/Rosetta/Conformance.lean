import Rosetta.Source
import Rosetta.InterfaceNames

/-!
# The conformance check: a check of the build

It reads an interface (a structure), the enumeration of its members and the theorem that proves
every member's statement by cases on the member. The member a contract belongs to is
`InterfaceNames.lean::memberOfContract`. The build stops when:
* NO CONTRACT: a member has the name of no contract;
* OTHER NAME: a member's case reads a contract that is not of its name;
* NOT READ: a contract of a member's name is not read by that member's case;
* NO MEMBER: a contract's name is the name of no member.
It prints, on its line `conformance reads:`, the contracts each member's case reads
(`tools/doc_lists.py --conformance` holds the documents' own reading to that line).
Declares: `conformance`.
-/
