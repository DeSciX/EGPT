#!/bin/sh
# Git figures for the library. Read only; never changes directory.
# usage: git_stats.sh <worktree> [<base-ref>]     (base-ref defaults to origin/main)
W="$1"; BASE="${2:-origin/main}"
RANGE="$BASE..HEAD"
set -- 'Lean/Rosetta*' '.claude/agents/rosetta-*.md'

echo "## head"
git -C "$W" log -1 --format='%h %ad' --date=short HEAD

echo "## commits in $RANGE touching Lean/Rosetta* or .claude/agents/rosetta-*.md"
git -C "$W" log --format='%h' "$RANGE" -- "$@" | wc -l | tr -d ' '

echo "## the same, per day (author date)"
git -C "$W" log --format='%ad' --date=short "$RANGE" -- "$@" | sort | uniq -c

echo "## the same, per day, by first word group of the subject"
git -C "$W" log --format='%ad %s' --date=short "$RANGE" -- "$@" \
  | awk '{d=$1; k="other";
          if ($0 ~ / Rosetta grader/) k="grader rubric";
          else if ($0 ~ / Rosetta builder/) k="builder instructions";
          else if ($0 ~ / Rosetta showcase/) k="showcase record";
          else if ($0 ~ / (The )?[Bb]ridge/) k="bridge";
          else if ($0 ~ / RosettaSamples/) k="samples";
          else if ($0 ~ / Rosetta/) k="rosetta (core or the single package)";
          c[d" | "k]++} END {for (x in c) print x" | "c[x]}' | sort

echo "## commits per path group"
for p in 'Lean/Rosetta/' 'Lean/RosettaSamples/' 'Lean/RosettaBridge/' 'Lean/RosettaShowcase/' 'Lean/RosettaDeck/' '.claude/agents/rosetta-*.md'; do
  n=$(git -C "$W" log --format='%h' "$RANGE" -- "$p" | wc -l | tr -d ' ')
  echo "$p $n"
done

echo "## lines of Lean now (tracked *.lean files at HEAD, wc -l)"
for p in Lean/Rosetta Lean/Rosetta/Rosetta Lean/Rosetta/Rosetta/Foundation Lean/RosettaSamples Lean/RosettaSamples/RosettaSamples Lean/RosettaBridge Lean/RosettaBridge/RosettaBridge Lean/RosettaShowcase Lean/RosettaDeck; do
  files=$(git -C "$W" ls-files "$p/" | grep -c '\.lean$')
  lines=$(git -C "$W" ls-files "$p/" | grep '\.lean$' | while read -r f; do git -C "$W" show "HEAD:$f"; done | wc -l | tr -d ' ')
  echo "$p files=$files lines=$lines"
done

echo "## lines added and removed in *.lean files under Lean/Rosetta* over $RANGE (numstat, summed over commits)"
git -C "$W" log --numstat --format= "$RANGE" -- 'Lean/Rosetta*' \
  | awk '$3 ~ /\.lean$/ && $1 != "-" {a+=$1; r+=$2} END {print "added=" a " removed=" r}'

echo "## declaration lines added and removed in *.lean files under Lean/Rosetta* over $RANGE"
echo "## (diff lines that open a theorem, lemma, def, abbrev, structure, class, instance or inductive;"
echo "##  a moved or renamed declaration counts once as removed and once as added)"
git -C "$W" log -p --format= "$RANGE" -- 'Lean/Rosetta*' \
  | awk '/^diff --git/ {lean = ($0 ~ /\.lean$/)}
         lean && /^[+-][ \t]*(private |protected |noncomputable |@\[[^]]*\] *)*(theorem|lemma|def|abbrev|structure|class|instance|inductive)[ \t]/ {
           if (substr($0,1,1)=="+") a++; else r++}
         END {print "declaration lines added=" a " removed=" r}'

echo "## declaration lines in *.lean under Lean/Rosetta* at HEAD (same pattern)"
git -C "$W" ls-files 'Lean/Rosetta*' | grep '\.lean$' | while read -r f; do git -C "$W" show "HEAD:$f"; done \
  | grep -cE '^[ \t]*(private |protected |noncomputable |@\[[^]]*\] *)*(theorem|lemma|def|abbrev|structure|class|instance|inductive)[ \t]'
