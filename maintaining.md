# Maintaining this repository

> **In one line.** How a change reaches `main`, what checks it, how its text is written, how
> the map of the implementation is reconciled, and how a tag is cut. Each part says what
> happens and why; none of it is a recipe to copy.

This repository was a snapshot, drawn from one working project's rules, genericized, and
refreshed by hand before each publish. That source is retired. This repository is now where
the method is written, and hidwid-tools is where it is implemented; nothing syncs the two.
Instead, [`implementations.md`](implementations.md) names one hidwid-tools release, and is
reconciled with a newer one when a tag is cut.

## What survives of the old maintenance notes

This page replaces the maintenance notes the `v2026-09` snapshot carried. From them, these
survive: a tag's message is its release note, corrections are listed apart from additions,
tags are never rewritten, a pull request merges with a merge commit, never a squash, and the
checklist's steps for a changed chapter, now under [When a chapter changes](#when-a-chapter-changes).
These are cut: the checklist's steps that read the source (finding what landed there since the
last snapshot, triaging each change against the genericization bar, and the litmus grep for the
source's own nouns), since the source is retired; the list of what never gets ported, since
nothing is ported any more; and the hand-run grep sweep, which `scripts/check.sh` now runs as
code.

## Changes come by pull request

The method's own merge is direct to the trunk, and [the fit page](start/fit.md#when-this-fits-and-when-it-doesnt)
calls a pull-request-gated merge a structural mismatch for its merge mechanics. This
repository uses one anyway. It is public, and it has no private gate: the forge's required
check is the only thing that sees a change before `main` does. Branch protection on `main`
requires that check, named `check`, on a branch up to date with `main`, and binds
administrators too.

A pull request merges with a merge commit. The forge allows merge commits only (squash and
rebase merges are switched off), so this is a mechanism, not a habit. A merge commit keeps
each commit as it was pushed, and so as the pre-push scan read it; a squash has also been
known, on some forges, to rewrite a file's line endings on the way in.

## The check

`scripts/check.sh` is the consistency check. It reads every Markdown page and the root
`llms.txt`, and refuses a dead relative link or `#anchor`, a backticked page name that names
no file, a glossary term no line uses, a chapter missing a header element, an em dash, and a
slot marker, the double angle quotes of the notation the chapters once used. Its header lists
every arm. Run it before a push; it needs no network.

The em-dash arm reads every page, with no exempt list, and skips a fenced block and inline
code, as the link arm does. Its header names its limits: an indented code block is read as
prose, an HTML entity for the dash is not caught, and en dashes and double hyphens are not
read.

Every chapter (each page under `practice/` or `domains/`, the persona guide and template
included) carries four header elements, which the check's `HEADER` arm reads: the `> **In one line.**` lead, the
`**TL;DR**` block, the `**Read this when**` line and the `**Big ideas:**` line. The on-ramps
(the pages under `start/`, `adapting.md` and the README) carry the lead and not the rest.

`scripts/check.sh --self-test` runs every control under `scripts/testdata/cases/`: a small
tree broken in one way, and the exact output the check must print for it. An arm that has
gone vacuous fails its control instead of passing every page, so a new arm comes with a new
control. `scripts/check.sh --against <ref>` compares the tree with a base commit, so the list
of exempt files and the list of the reader's own file names can only shrink.

CI runs the controls, then the check against the base branch, on every pull request, and the
check on every push to `main`.

## When a chapter changes

The check reads none of these, so the change's author keeps them. When a chapter's "What a
project supplies" section changes (directing craft's is "What a setup supplies"), its
paragraph in [`adapting.md`](adapting.md) changes with it; the
persona template's angle placeholders are prompts for its author, not decisions an adopter
makes, and are left out of `adapting.md` on purpose. When a file is added, removed or retitled,
the README's navigation table changes with it. When a chapter's body changes, the layers above
it are re-read: its TL;DR block, the overview's paragraph for any big idea it touches and the
overview's map table, and the beat table in [`start/day-in-the-life.md`](start/day-in-the-life.md).
Ideas 8 and 9 are not beats in that table: the floor holds under every session rather than
being one step of the day, and the day it follows has no lead dispatching lanes.

## How the text is written

This section is the voice guide: the rules a page's text follows, as a list a reviewer can
check a change against. One part of one rule is checked mechanically: the check refuses an em
dash outside code. Every other rule, the dash's stand-ins included, is a promise the author and
the reviewer keep.

Every page is impersonal except [the overview's pitch](start/overview.md#the-pitch), which
is the author speaking. The four pages in `principles/` are the model, and each chapter
follows their shape: the idea and why it holds, then what it gives up and when it does not
apply, each where a source states it, so an idea may carry neither.

- **Person.** No "I" or "we" outside the pitch, and "you" only in the pitch or inside a
  quoted prompt.
- **One idea to a sentence.** The failure comes first, then the rule, then what the rule
  costs.
- **Tense.** Past tense for what happened, present tense for what is done now. A passage
  about a retired practice says that it is retired in its first sentence.
- **Punctuation and bold.** No em dash, and no stand-in for one: an en dash, a double hyphen
  or a spaced hyphen. Bold marks only the lead-in of a list item or a term being defined,
  never words inside a paragraph.
- **One word for one thing.** A thing takes the word [the glossary](start/glossary.md) gives
  it, and only that word. A new word is glossed where it first appears and gets a glossary
  entry. The repository is a "method" made of "chapters", never a "doctrine", a "corpus" or a
  "playbook".
- **No stock moves.** No maxim to close a paragraph, and no "not X but Y" unless someone
  claimed X. None of "the single most", "genuinely", "worth internalizing" or "load-bearing".
  No opening or closing paragraph pasted from another page.
- **Grades and tools.** A rule's grade (mechanism, tripwire or promise, as
  [promises versus mechanisms](principles/promises-and-mechanisms.md) defines them) is said
  once. A chapter names a tool only to point at [`implementations.md`](implementations.md),
  and carries no command line, field name or path of that tool.
- **Once, and dated.** A chapter states each rule once in its body; its summary may repeat
  it. A claim about a tool or a model carries the version or the date it was measured at.
- **Absolutes.** A rule that says "never" or "always" says whether a mechanism or a promise
  holds it. A claim that something cannot happen names whom it holds against: a careless
  agent, not a deliberate one.

## The pre-push scan

The repository is public, and a branch is public the moment it is pushed, so the scan for
personal content runs before the push, not in CI. Every fresh clone installs it once, from the
clone's root, with `scripts/install-hook`. Nothing installs it automatically, and a clone
without it pushes unscanned. It scans ref names, an annotated tag's message, every line and
message of each new commit, and the whole tree pushed, against a denylist kept outside the
repository; `scripts/pre-push`'s header says where.

A pull request's title and body never pass through the hook. Each is piped through
`scripts/scan-text`, which prints only `hit` or `clean`, before the pull request is opened. A
tag message passes through it too, before the tag is made, since the hook would refuse to push
a tag whose message hits.

## Reconciling the map

The header of [`implementations.md`](implementations.md) names one hidwid-tools release and
the date it was reconciled. A reconcile is a re-read: the reviewer opens hidwid-tools at the
release the header will name, re-reads every row and every "Not implemented" item against it,
rewrites any row its source no longer supports, and re-dates the header. A row cites a file, a
directory or a doc section, never a line, and never says more than its source.

## Tags

Readers pin a tag, not `main`. A tag is named `vYYYY-MM` for the month it is cut, one a month;
a correction cut in the same month takes a `.1` suffix (`v2026-12.1`). Each tag is annotated,
and its message is the release note: what changed and which chapters are new, with corrections
listed apart from additions, because a reader who adopted a chapter needs to know what was
retracted, which is a different thing from there being more to read.

The message also names the hidwid-tools release `implementations.md` was reconciled with, and
it must equal the page's header. If a newer release exists when the tag is cut, the map is
either re-checked against it and re-dated first, or the message names the older release, as
the header does.

Tags are never rewritten. `v2026-09` stays as it is: the snapshot at the old paths, from
before the pages moved into `start/`, `principles/`, `practice/` and `domains/`.

## What is a promise here

The check, its controls, the required CI check and the merge-commit setting are mechanisms:
the forge refuses what they refuse. The pre-push scan is a mechanism only in a clone that
installed it.

The rest is a promise. Before a tag is cut, the operator reads the principles (the four pages
in `principles/`, or a digest of them) and skims the diff since the last tag; a reconcile is a
re-read by a reviewer. Nothing records or checks that any of these happened.
