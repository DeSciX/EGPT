import Rosetta.Forms
import Rosetta.Source
import Rosetta.InterfaceNames

/-!
# The form check: a check of the build

It reads the forms of a law on an interface's names (a constant of type `Forms`, or a function
from the terms to their texts), the interface (a structure), the enumeration of its members, a
table that gives each slot the constant it reads, and the signature the folds read. A term's
name HAS AN EQUATION TO READ when it is a member with a contract that is an equation, or a
definition derived on the interface (`InterfaceNames.lean::derivedOn`); a contract's member is
`InterfaceNames.lean::memberOfContract`. WHEN A TEXT READS AN EXPRESSION is said case by case in
`texReads`, each case one exact shape:
* the flip reads the numeral `2`;
* the folds read the contract's first variable, or the folds' signature at `2 ^` that variable;
* a reference to a word reads the interface's name of that word, applied to variables or to `2 ^`
  the contract's first variable, and to nothing else;
* a slot the table gives a constant reads that constant applied to variables alone; applied to a
  text, it reads the constant applied to one explicit argument that the text reads;
* a slot the table gives no constant reads nothing by itself; applied to a text, it reads a
  variable of the contract applied to one argument that the text reads;
* a product reads a product or a whole multiple, part by part; a power reads a power.
The build stops, by the clause named, when:
* NO READING: a slot of the forms has no entry in the table;
* OWN NAME: a term's form is neither the term itself nor an equation whose left side is the reference to that term and nothing else;
* BARE: a term's form is the term itself, and the term's name has an equation to read;
* OWN REFERENCE: the right side of a term's form refers to the term itself;
* READS: the right side of a term's form reads the right side of no contract of the term's
  name, or does not read the body of its derived definition.
A form's right side is what is held to the contract; its left side is the term's own reference
(OWN NAME).
Declares: `texReads`, `texRefers`, `formCheck`.
-/
