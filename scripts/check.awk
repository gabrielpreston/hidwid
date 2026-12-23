# The arms of scripts/check.sh, run from the checked tree's root. Read that script's header first.
# Input: one line per path, "f ./path" for a file and "d ./path" for a directory. LQ and RQ are
# the two slot-marker characters, and EM the em dash, passed in so that no file here carries
# one. POSIX awk only:
# no gawk extensions, no regex intervals, no \s.

function dirname_of(p,    i) {
	i = match(p, /\/[^\/]*$/)
	return i ? substr(p, 1, i - 1) : ""
}

function basename_of(p) {
	sub(/^.*\//, "", p)
	return p
}

# norm(p): p with "." and ".." segments resolved; ESCAPE when a ".." climbs above the root.
function norm(p,    n, seg, i, out, k, j, r) {
	n = split(p, seg, "/")
	k = 0
	for (i = 1; i <= n; i++) {
		if (seg[i] == "" || seg[i] == ".") continue
		if (seg[i] == "..") {
			if (k == 0) return ESCAPE
			k--
			continue
		}
		out[++k] = seg[i]
	}
	r = ""
	for (j = 1; j <= k; j++) r = r (j > 1 ? "/" : "") out[j]
	return r
}

# slug(t): GitHub's id for a heading whose text is t, before the "-1" duplicate suffix.
function slug(t) {
	gsub(/!?\[/, "", t)          # a link or image in a heading keeps its text only
	gsub(/\]\([^)]*\)/, "", t)
	gsub(/<[^>]*>/, "", t)       # inline HTML
	t = tolower(t)
	gsub(/[^a-z0-9 _-]/, "", t)  # punctuation, and (a stated limit) every non-ASCII byte
	gsub(/ /, "-", t)
	return t
}

function trim(s) {
	sub(/^[ \t]+/, "", s)
	sub(/[ \t]+$/, "", s)
	return s
}

function defect(where, tag, detail) {
	print where ": " tag " " detail
	bad = 1
}

# load_list(path, set): each non-blank, non-# line of path into set; 0 when the file is absent.
function load_list(path, set,    line, n) {
	n = 0
	while ((getline line < path) > 0) {
		line = trim(line)
		if (line == "" || line ~ /^#/) continue
		set[line] = 1
		n++
	}
	close(path)
	return n
}

function add_link(f, n, target) {
	nl++
	lf[nl] = f
	ln[nl] = n
	lt[nl] = target
}

# scan(f): read one Markdown page: its headings (anchors), links, backticked names, glossary terms,
# chapter header elements and the text that counts as glossary use.
function scan(f,    path, line, n, fence, m, lvl, text, s, t, inner, tgt, dir, wholeglos, inglos, gl, isch, k, term, base) {
	path = f
	dir = dirname_of(f)
	base = basename_of(f)
	wholeglos = (tolower(base) == "glossary.md")
	if (wholeglos) nglos++
	inglos = 0
	isch = (f ~ /^(practice|domains)\//)
	if (isch) {
		nch++
		for (k = 1; k <= NEEDLES; k++) have[k] = 0
	}
	fence = ""
	n = 0
	while ((getline line < path) > 0) {
		n++
		sub(/\r$/, "", line)
		if (fence != "") {
			if (line ~ ("^ ? ? ?" fence)) fence = ""
			continue
		}
		if (line ~ /^ ? ? ?```/) { fence = "```"; continue }
		if (line ~ /^ ? ? ?~~~/) { fence = "~~~"; continue }

		if (line ~ /^#+([ \t]|$)/) {
			m = match(line, /^#+/)
			lvl = RLENGTH
			if (lvl <= 6) {
				text = substr(line, lvl + 1)
				sub(/[ \t]+#+[ \t]*$/, "", text)
				text = trim(text)
				s = slug(text)
				if ((f SUBSEP s) in seen) {
					seen[f, s]++
					s = s "-" (seen[f, s] - 1)
				} else {
					seen[f, s] = 1
				}
				anchor[f "#" s] = 1
				if (lvl <= 2 && tolower(text) == "glossary") {
					inglos = lvl
					nglos++
				} else if (inglos && lvl <= inglos) {
					inglos = 0
				}
			}
		}

		if (isch)
			for (k = 1; k <= NEEDLES; k++)
				if (index(line, needle[k])) have[k] = 1

		gl = wholeglos || inglos
		if (gl && line ~ /^- \*\*[^*]+\*\*/) {
			term = substr(line, 5)
			sub(/\*\*.*$/, "", term)
			sub(/ *\/.*$/, "", term)   # "Trunk / base branch" is the term "Trunk"
			gsub(/`/, "", term)
			nt++
			tw[nt] = f ":" n
			tt[nt] = term
		}
		if (!gl) used[++nu] = tolower(line)

		# Backticked names, read before inline code is stripped.
		t = line
		while (match(t, /`[^`]+`/)) {
			inner = substr(t, RSTART + 1, RLENGTH - 2)
			t = substr(t, RSTART + RLENGTH)
			if (inner ~ /^[A-Za-z0-9._\/-]+\.md$/) {
				nn++
				nf[nn] = f
				nw[nn] = n
				nm[nn] = inner
			}
		}

		# Links and em dashes, outside inline code. The dash is read here, before the link loop
		# below consumes t, so a dash ahead of a link on the same line is seen.
		t = line
		gsub(/`[^`]*`/, "", t)
		if (index(t, EM)) defect(f ":" n, "DASH", "em dash")
		if (t ~ /^ ? ? ?\[[^]]+\]:[ \t]*[^ \t]/) {
			tgt = t
			sub(/^ ? ? ?\[[^]]+\]:[ \t]*/, "", tgt)
			add_link(f, n, tgt)
		}
		while (match(t, /\]\([^)]*\)/)) {
			add_link(f, n, substr(t, RSTART + 2, RLENGTH - 3))
			t = substr(t, RSTART + RLENGTH)
		}
	}
	close(path)
	if (isch)
		for (k = 1; k <= NEEDLES; k++)
			if (!have[k]) defect(f ":1", "HEADER", "missing [" needle[k] "]")
}

# check_link(i): the LINK and ANCHOR arms for one recorded link.
function check_link(i,    f, tgt, p, a, h, r, where) {
	f = lf[i]
	where = f ":" ln[i]
	tgt = trim(lt[i])
	if (tgt ~ /^</) {
		sub(/^</, "", tgt)
		sub(/>.*$/, "", tgt)
	} else {
		sub(/[ \t].*$/, "", tgt)   # a link title
	}
	if (tgt == "" || tgt ~ /^[A-Za-z][A-Za-z0-9+.-]*:/ || tgt ~ /^\/\//) return
	p = tgt
	a = ""
	h = index(p, "#")
	if (h) {
		a = substr(p, h + 1)
		p = substr(p, 1, h - 1)
	}
	sub(/\?.*$/, "", p)
	if (p == "") {
		r = f
	} else if (p ~ /^\//) {
		r = norm(substr(p, 2))
	} else {
		r = norm((dirname_of(f) == "" ? "" : dirname_of(f) "/") p)
	}
	nlk++
	if (r == ESCAPE) { defect(where, "LINK", tgt " (climbs out of the tree)"); return }
	if (r == "") r = "."
	if (!(r in exists)) { defect(where, "LINK", tgt); return }
	if (a == "" || !(r in isfile) || r !~ /\.md$/) return
	nan++
	if (!((r "#" a) in anchor)) defect(where, "ANCHOR", tgt)
}

# check_name(i): the NAME arm: beside the naming page, or at the root.
function check_name(i,    x, d) {
	x = nm[i]
	if (x in external) return
	nnc++
	d = dirname_of(nf[i])
	if ((norm((d == "" ? "" : d "/") x) in isfile) || (norm(x) in isfile)) return
	defect(nf[i] ":" nw[i], "NAME", x)
}

# scan_slots(f): the SLOT arm over one file of any kind.
function scan_slots(f,    line, n, hit) {
	n = 0
	hit = 0
	while ((getline line < f) > 0) {
		n++
		if (index(line, LQ) || index(line, RQ)) {
			hit = 1
			if (!(f in slotexempt)) defect(f ":" n, "SLOT", "slot marker")
		}
	}
	close(f)
	return hit
}

BEGIN {
	ESCAPE = "\001"
	NEEDLES = 4
	needle[1] = "> **In one line"
	needle[2] = "**TL;DR"
	needle[3] = "**Read this when"
	needle[4] = "**Big ideas:"
	bad = 0
}

{
	kind = substr($0, 1, 1)
	p = substr($0, 3)
	sub(/^\.\/?/, "", p)
	if (p == "") p = "."
	exists[p] = 1
	if (kind == "f") {
		isfile[p] = 1
		nfile++
		file[nfile] = p
	}
}

END {
	load_list("scripts/external-names.txt", external)
	nex = load_list("scripts/slot-exempt.txt", slotexempt)

	# The pages: every Markdown file, and the root llms.txt, which is a page of links.
	for (i = 1; i <= nfile; i++)
		if (file[i] ~ /\.md$/ || file[i] == "llms.txt") { nmd++; scan(file[i]) }
	for (i = 1; i <= nl; i++) check_link(i)
	for (i = 1; i <= nn; i++) check_name(i)

	if (nglos == 0) defect(".:0", "NOGLOSSARY", "no glossary.md and no Glossary section in any page")
	for (i = 1; i <= nt; i++) {
		term = tolower(tt[i])
		for (j = 1; j <= nu; j++)
			if (index(used[j], term)) break
		if (j > nu) defect(tw[i], "ORPHAN", tt[i])
	}

	for (i = 1; i <= nfile; i++)
		if (scan_slots(file[i])) slotted[file[i]] = 1
	for (x in slotexempt) {
		if (!(x in isfile)) defect("scripts/slot-exempt.txt:0", "SLOTEXEMPT", x " names no file")
		else if (!(x in slotted)) defect("scripts/slot-exempt.txt:0", "SLOTEXEMPT", x " has no slot marker left: drop it from the list")
	}

	if (nlk == 0) defect(".:0", "EMPTY", "links: no relative link found")
	if (nan == 0) defect(".:0", "EMPTY", "anchors: no #anchor link found")
	if (nnc == 0) defect(".:0", "EMPTY", "names: no backticked .md filename found")
	if (nglos > 0 && nt == 0) defect(".:0", "EMPTY", "glossary: a glossary with no terms")
	if (nch == 0) defect(".:0", "EMPTY", "headers: no chapter found")
	if (nfile == 0) defect(".:0", "EMPTY", "slots: no file found")

	printf "check: %d pages, %d links, %d anchors, %d names, %d glossary terms, %d chapters, %d files, %d slot-exempt\n", \
		nmd, nlk, nan, nnc, nt, nch, nfile, nex > "/dev/stderr"
	exit bad
}
