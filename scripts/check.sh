#!/usr/bin/env bash
# The consistency gate for this corpus. CI runs it on every pull request and every push to
# main (.github/workflows/check.yml); run it locally before you push.
#
#   scripts/check.sh              check the tree this script sits in
#   scripts/check.sh --root DIR   check the tree at DIR instead
#   scripts/check.sh --self-test  run every control fixture under scripts/testdata/
#
# Exit 0: clean. Exit 1: defects, one line each as "path:line: TAG detail". Exit 2: a usage or
# environment error. A one-line summary of what was checked goes to stderr.
#
# The arms, by the tag each defect carries:
#   LINK        a relative Markdown link whose target does not exist, at any directory depth
#               (`../start/x.md` is resolved from the linking page's own directory; a link that
#               climbs out of the tree is dead too)
#   ANCHOR      a link's #anchor names no heading of the target page, by GitHub's heading ids
#   NAME        a backticked `*.md` filename names no file beside the page or at the root; names
#               of the reader's own files are listed in scripts/external-names.txt
#   ORPHAN      a glossary term that no line outside the glossary uses. The glossary is any
#               glossary.md (the whole file) plus any "# Glossary" or "## Glossary" section,
#               wherever they live
#   NOGLOSSARY  no glossary was found at all, so the ORPHAN arm would pass by reading nothing
#   HEADER      a chapter (*-doctrine.md, stakeholder-persona-guide.md or -template.md, at any
#               depth) lacks one of the four header elements MAINTAIN.md names
#   SLOT        a slot marker (U+00AB or U+00BB, the double angle quotes) in any file not
#               listed in scripts/slot-exempt.txt
#   SLOTEXEMPT  an exempt-list entry naming a missing file, or a file with no marker left: the
#               list only shrinks, and the slot-removal step empties it
#   EMPTY       an arm found nothing to check, so its pass would be vacuous
#
# Not read: .git and scripts/testdata (the fixtures are broken on purpose; --self-test reads them).
# Fenced code blocks and inline code are not links. Known limits: setext (underlined) headings and
# HTML anchors are not anchors here; a heading's non-ASCII letters are dropped from its id (GitHub
# keeps them; the corpus has none); a %-encoded link target is compared as written.
#
# The arms themselves are scripts/check.awk. No network. Tools: bash, find, sort and a POSIX awk
# (mawk and gawk both run it; set AWK to choose one), plus mktemp, cp, mkdir and rm for
# --self-test.

set -u
export LC_ALL=C
AWK=${AWK:-awk}

here=$(cd "$(dirname "$0")" && pwd) || exit 2

# The control cases --self-test runs, each a directory under scripts/testdata/cases/. A case is
# scripts/testdata/base with the case's tree/ copied over it and every path in its `remove` file
# deleted; its `expect` file is the exact stdout the check must print (empty: the check passes).
# Every name here must have a directory and every directory a name here, so a control cannot be
# dropped without editing this list.
CASES="base
link-moved
link-climbs
anchor-renamed
name-missing
glossary-orphan-file
glossary-overview
glossary-orphan-overview
glossary-missing
headers-missing
slot-marker
slot-exempt-stale
empty-tree"

usage() {
	echo "usage: scripts/check.sh [--root DIR | --self-test]" >&2
	exit 2
}

# check ROOT: print every defect under ROOT; exit 0 clean, 1 on a defect, 2 on an error.
check() {
	local root=$1
	[ -d "$root" ] || { echo "check: no such directory: $root" >&2; return 2; }
	local lq rq
	lq=$(printf '\302\253')
	rq=$(printf '\302\273')
	(
		cd "$root" || exit 2
		# Sorted, so the defect order (and so every control's expected output) is the same on
		# every filesystem.
		{
			find . \( -path ./.git -o -path ./scripts/testdata \) -prune -o -type f -print | "$AWK" '{ print "f " $0 }'
			find . \( -path ./.git -o -path ./scripts/testdata \) -prune -o -type d -print | "$AWK" '{ print "d " $0 }'
		} | sort | "$AWK" -v LQ="$lq" -v RQ="$rq" -f "$here/check.awk"
	)
}

self_test() {
	local data=$here/testdata fails=0 ran=0 c d out want rc tmp
	[ -d "$data/base" ] || { echo "self-test: missing $data/base" >&2; return 2; }
	for d in "$data"/cases/*/; do
		c=$(basename "$d")
		case $'\n'"$CASES"$'\n' in
		*$'\n'"$c"$'\n'*) ;;
		*) echo "self-test: FAIL $c: a case directory not listed in CASES" >&2; fails=$((fails + 1)) ;;
		esac
	done
	tmp=$(mktemp -d) || return 2
	for c in $CASES; do
		d=$data/cases/$c
		if [ ! -f "$d/expect" ]; then
			echo "self-test: FAIL $c: no $d/expect" >&2
			fails=$((fails + 1))
			continue
		fi
		rm -rf "$tmp/tree"
		mkdir "$tmp/tree"
		cp -R "$data/base/." "$tmp/tree/"
		[ -d "$d/tree" ] && cp -R "$d/tree/." "$tmp/tree/"
		if [ -f "$d/remove" ]; then
			while IFS= read -r p; do
				[ -n "$p" ] && rm -rf "$tmp/tree/$p"
			done <"$d/remove"
		fi
		out=$(check "$tmp/tree" 2>/dev/null)
		rc=$?
		want=$(cat "$d/expect")
		ran=$((ran + 1))
		if [ -z "$want" ] && [ "$rc" -ne 0 ]; then
			echo "self-test: FAIL $c: want a clean pass, got exit $rc:" >&2
			printf '%s\n' "$out" >&2
			fails=$((fails + 1))
		elif [ -n "$want" ] && [ "$rc" -ne 1 ]; then
			echo "self-test: FAIL $c: want exit 1 (the control's defect), got exit $rc" >&2
			fails=$((fails + 1))
		elif [ "$out" != "$want" ]; then
			echo "self-test: FAIL $c: want exactly:" >&2
			printf '%s\n' "$want" >&2
			echo "got:" >&2
			printf '%s\n' "$out" >&2
			fails=$((fails + 1))
		else
			echo "self-test: ok $c" >&2
		fi
	done
	rm -rf "$tmp"
	if [ "$fails" -ne 0 ]; then
		echo "self-test: $fails of $ran controls failed" >&2
		return 1
	fi
	echo "self-test: all $ran controls held" >&2
	return 0
}

case $# in
0) check "$here/.." ;;
1) [ "$1" = --self-test ] || usage
   self_test ;;
2) [ "$1" = --root ] || usage
   check "$2" ;;
*) usage ;;
esac
