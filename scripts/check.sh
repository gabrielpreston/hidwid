#!/usr/bin/env bash
# The consistency gate for this method. CI runs it on every pull request and every push to
# main (.github/workflows/check.yml); run it locally before you push.
#
#   scripts/check.sh                check the tree this script sits in
#   scripts/check.sh --root DIR     check the tree at DIR instead
#   scripts/check.sh --against REF  check the tree, then compare it with commit REF (CI passes
#                                   the pull request's base branch)
#   scripts/check.sh --self-test    run every control fixture under scripts/testdata/
#
# Exit 0: clean. Exit 1: defects, one line each as "path:line: TAG detail". Exit 2: a usage or
# environment error. A one-line summary of what was checked goes to stderr.
#
# The pages read are every *.md file and the root llms.txt. The arms, by the tag each defect
# carries:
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
#   HEADER      a chapter (any page under practice/ or domains/, at any depth) lacks one of
#               the four header elements maintaining.md names
#   DASH        an em dash (U+2014) in a line of any page, outside a fenced block and outside
#               inline code; there is no exempt list
#   SLOT        a slot marker (U+00AB or U+00BB, the double angle quotes) in any file not
#               listed in scripts/slot-exempt.txt
#   SLOTEXEMPT  an exempt-list entry naming a missing file, or a file with no marker left
#   EMPTY       an arm found nothing to check, so its pass would be vacuous
#
# With --against REF, two more (git is needed for these only):
#   GROWN       scripts/slot-exempt.txt or scripts/external-names.txt has a line REF's copy
#               lacks (a list missing at REF counts as empty)
#   MORESLOTS   an exempt file holds more slot markers than it does at REF
# So on every pull request the exempt list only shrinks and no exempt file gains a marker; the
# slot-removal step empties the list. A REF without scripts/check.sh predates the gate, and the
# comparison is skipped with a notice on stderr.
#
# Not read: .git and scripts/testdata (the fixtures are broken on purpose; --self-test reads them).
# Fenced code blocks and inline code are not links. Known limits: setext (underlined) headings and
# HTML anchors are not anchors here; a heading's non-ASCII letters are dropped from its id (GitHub
# keeps them; the method has none); a %-encoded link target is compared as written. The DASH arm
# reads an indented (four-space) code block as prose; a fence whose closing line is indented
# four spaces or more does not close there, so the page is exempt up to the next fence line;
# an escaped or stray backtick pairs with the next backtick on its line, hiding a dash between
# them; and an HTML entity for the dash, named or numeric, renders as one and is not caught. En
# dashes and double hyphens are not read.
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
# A case holding an `against` file is run as --against: base is committed first as the branch
# `base`, then the case is applied on top. Every name here must have a directory and every
# directory a name here, so a control cannot be dropped without editing this list.
CASES="base
link-moved
link-climbs
anchor-renamed
name-missing
llms-dead-link
glossary-orphan-file
glossary-overview
glossary-orphan-overview
glossary-missing
headers-missing
dash-em
slot-marker
slot-exempt-stale
empty-tree
against-clean
against-shrink
against-exempt-grows
against-names-grows
against-more-markers
against-more-markers-no-eol"

usage() {
	echo "usage: scripts/check.sh [--root DIR | --against REF | --self-test]" >&2
	exit 2
}

# count_marks: the number of slot markers on stdin.
count_marks() {
	"$AWK" -v LQ="$(printf '\302\253')" -v RQ="$(printf '\302\273')" \
		'{ n += gsub(LQ, "") + gsub(RQ, "") } END { print n + 0 }'
}

# against ROOT REF: the GROWN and MORESLOTS arms; exit 0 clean, 1 on a defect, 2 on an error.
against() {
	local root=$1 ref=$2 list tmp bad=0 out entry now was
	git -C "$root" rev-parse --verify -q "$ref^{commit}" >/dev/null ||
		{ echo "check: --against: $ref names no commit" >&2; return 2; }
	if ! git -C "$root" cat-file -e "$ref:scripts/check.sh" 2>/dev/null; then
		echo "check: --against: $ref has no scripts/check.sh (it predates the gate); nothing to compare" >&2
		return 0
	fi
	tmp=$(mktemp) || return 2
	for list in scripts/slot-exempt.txt scripts/external-names.txt; do
		: >"$tmp"
		git -C "$root" show "$ref:$list" >"$tmp" 2>/dev/null
		[ -f "$root/$list" ] || continue
		out=$("$AWK" -v BASE="$tmp" -v LIST="$list" -v REF="$ref" '
			function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
			BEGIN { while ((getline l < BASE) > 0) { l = trim(l); if (l != "" && l !~ /^#/) had[l] = 1 } }
			{ l = trim($0); if (l != "" && l !~ /^#/ && !(l in had)) print LIST ":" FNR ": GROWN " l " is not in " REF "'"'"'s copy" }
		' "$root/$list")
		[ -n "$out" ] && { printf '%s\n' "$out"; bad=1; }
	done
	if [ -f "$root/scripts/slot-exempt.txt" ]; then
		# `|| [ -n ... ]` reads a last line that has no newline, which a bare read drops.
		while IFS= read -r entry || [ -n "$entry" ]; do
			entry=$(printf '%s' "$entry" | "$AWK" '{ sub(/^[ \t]+/, ""); sub(/[ \t]+$/, ""); print }')
			case $entry in '' | '#'*) continue ;; esac
			[ -f "$root/$entry" ] || continue
			now=$(count_marks <"$root/$entry")
			was=$(git -C "$root" show "$ref:$entry" 2>/dev/null | count_marks)
			if [ "$now" -gt "$was" ]; then
				echo "$entry:0: MORESLOTS $now markers, $was at $ref"
				bad=1
			fi
		done <"$root/scripts/slot-exempt.txt"
	fi
	rm -f "$tmp"
	return "$bad"
}

# check ROOT: print every defect under ROOT; exit 0 clean, 1 on a defect, 2 on an error.
check() {
	local root=$1
	[ -d "$root" ] || { echo "check: no such directory: $root" >&2; return 2; }
	local lq rq em
	lq=$(printf '\302\253')
	rq=$(printf '\302\273')
	em=$(printf '\342\200\224')
	(
		cd "$root" || exit 2
		# Sorted, so the defect order (and so every control's expected output) is the same on
		# every filesystem.
		{
			find . \( -path ./.git -o -path ./scripts/testdata \) -prune -o -type f -print | "$AWK" '{ print "f " $0 }'
			find . \( -path ./.git -o -path ./scripts/testdata \) -prune -o -type d -print | "$AWK" '{ print "d " $0 }'
		} | sort | "$AWK" -v LQ="$lq" -v RQ="$rq" -v EM="$em" -f "$here/check.awk"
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
		if [ -f "$d/against" ]; then
			# The base commit stands for the pull request's base branch. Its scripts/check.sh is
			# a placeholder that marks the gate as present, so the comparison is not skipped.
			mkdir -p "$tmp/tree/scripts"
			echo '# placeholder: the gate is present at this commit' >"$tmp/tree/scripts/check.sh"
			(
				cd "$tmp/tree" || exit 1
				export HOME=$tmp GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=$tmp/gitconfig
				export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.invalid
				export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.invalid
				git init -q . && git add -A && git commit -q -m base && git branch base
			) || { echo "self-test: FAIL $c: cannot make the base commit" >&2; fails=$((fails + 1)); continue; }
		fi
		[ -d "$d/tree" ] && cp -R "$d/tree/." "$tmp/tree/"
		if [ -f "$d/remove" ]; then
			while IFS= read -r p || [ -n "$p" ]; do
				[ -n "$p" ] && rm -rf "$tmp/tree/$p"
			done <"$d/remove"
		fi
		if [ -f "$d/against" ]; then
			out=$(check_against "$tmp/tree" base 2>/dev/null)
		else
			out=$(check "$tmp/tree" 2>/dev/null)
		fi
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

# check_against ROOT REF: check, then against; the worse exit wins.
check_against() {
	local rc1 rc2
	check "$1"
	rc1=$?
	against "$1" "$2"
	rc2=$?
	[ "$rc1" -gt "$rc2" ] && return "$rc1"
	return "$rc2"
}

case $# in
0) check "$here/.." ;;
1) [ "$1" = --self-test ] || usage
   self_test ;;
2) case $1 in
   --root) check "$2" ;;
   --against) check_against "$here/.." "$2" ;;
   *) usage ;;
   esac ;;
*) usage ;;
esac
