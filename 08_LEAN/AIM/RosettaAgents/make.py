"""The agent files for users of Rosetta, made from the repository's working agent files.

The one owner of each text is `.claude/agents/rosetta-*.md`. This tool writes the copies in this
folder from them by the fixed replacements below, and with `--check` fails if a copy is not what
the owner now gives (so the two cannot drift).
Usage: python3 make.py [--check]
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
OWNER = HERE.parent.parent.parent / ".claude" / "agents"
NAMES = ["rosetta-builder.md", "rosetta-identity-builder.md", "rosetta-grader.md"]
# words of the working session, said for a reader outside it
WORDS = [
    ("The director approved.", "The author approved."),
    ("the director's", "the author's"),
    ("the director", "the author"),
    ("the orchestrator", "the maintainer"),
    ("orchestrator", "maintainer"),
    (".claude/agents/", "Lean/AIM/RosettaAgents/"),
]
# rules of one machine and one session: left out of the copy (each must be found in its owner)
DROP = {
    "rosetta-builder.md": [
        "- Never `cd`: absolute paths, `git -C`, pathspec commits. Never push. No co-author trailer.\n",
        "- Never touch the main checkout, `Lean/Archive`, `Lean/EGPT`, or a `scratch/` folder. Scratch\n"
        "  files go where the brief says, never `/tmp`.\n",
    ],
}


def made(name: str) -> str:
    s = (OWNER / name).read_text()
    for line in DROP.get(name, []):
        if s.count(line) != 1:
            sys.exit(f"{name}: a line to leave out is not found once in its owner:\n{line}")
        s = s.replace(line, "")
    for a, b in WORDS:
        s = s.replace(a, b)
    for word in ("/Users/", "director", "orchestrator"):
        if word in s:
            sys.exit(f"{name}: the copy would still say `{word}`")
    return s


check = "--check" in sys.argv[1:]
bad = []
for n in NAMES:
    text = made(n)
    out = HERE / n
    if check:
        if not out.exists() or out.read_text() != text:
            bad.append(n)
    else:
        out.write_text(text)
if bad:
    sys.exit("not what the owner gives (run make.py): " + ", ".join(bad))
print(("checked " if check else "wrote ") + ", ".join(NAMES))
