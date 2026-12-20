# Maintaining this corpus

This doctrine is a **snapshot**, not a live mirror. It was drawn from a working
project's operating rules at a point in time, genericized, and published for others
to read. It does **not** track every change to those source rules — a
per-source-change sync obligation would be overkill for a secondary shareable.

Instead it is **refreshed on demand, right before each publish**. The procedure
below *is* that refresh. Run it as a checklist whenever you re-publish; skip it
otherwise.

## The source is retired

The working project this corpus was drawn from is retired, and so is its `doctrine/`
directory. The refresh-from-source steps below record how the snapshots up to `v2026-09`
were made; they are no longer a live procedure. This repository is now where the method is
written, a separate tools repository (private for now) implements it, and the rework under
way replaces those steps.

## The gate

`scripts/check.sh` is the consistency check of step 7 below, as code: links and anchors
across directories, backticked filenames, glossary terms, chapter headers, and slot markers
(the double angle quotes of the notation the chapters used to write), which it now refuses in
every file. CI runs it, with its controls, on every pull request and every push to `main`; on
a pull request it also runs `--against` the base branch, so the slot-exempt list, now empty,
cannot grow back.

Every fresh clone must install the personal-content scan before its first push, from the
clone's root: `scripts/install-hook`. Nothing installs it automatically, and a clone without
it pushes unscanned. Its denylist lives outside the repository; `scripts/pre-push`'s header
says where. A pull request's title and body never pass through the hook, so pipe each through
`scripts/scan-text` (it prints only `hit` or `clean`) before creating the pull request.

## Why on-demand, not continuous

The corpus's value is the distilled doctrine and the *why* behind each mechanism —
both of which are stable. The source rules churn at the speed of one project's daily
work; most of that churn is project-specific detail that never reaches the
generalized form. Mirroring it continuously would cost constant effort to keep a
secondary artifact in lockstep with a primary one almost nobody reads in real time.
On-demand refresh spends that effort once, when it actually matters: at publish.

Revisit this stance only if the corpus gains an external audience that expects
continuous freshness. Until then, snapshot-before-publish is the right ceremony for
the stakes.

### Watch-item that still applies

- **Never use a forge's "Squash and merge" button on a PR that touches `<vendor-dir>`.**
  A line-ending normalization in some forges (the 2024 GitHub CRLF case is the known
  example) silently rewrites the corpus's bytes, breaking a clean byte-for-byte compare
  on the next sync. Merge such PRs with a normal merge commit.

## Refresh-before-publish checklist

1. **Find what landed since the last snapshot.** Identify the date/commit the corpus
   was last frozen (the previous publish, or the first snapshot). List the work items and
   commits to the source operating rules since then:

   ```bash
   git log --since=<last-snapshot-date> --oneline -- <your-rules-dir> <your-claude-config>
   ```

   The relevant sources are wherever your operating doctrine lives — agent
   instructions, rule files, lifecycle scripts, and the backlog/feature records that
   explain *why* a rule changed.

2. **Triage each change against the genericization bar.** For every change, ask: *is
   this a transferable doctrine shift, or project-specific detail?*
   - **Transferable** (a new invariant, a changed model, a hard-won gotcha that any
     team would hit) → port it into the matching corpus file in generic form, naming
     what a project must supply instead of writing in your own value.
   - **Project-internal** (tool internals, a renamed local path, a one-off) → skip it,
     and note below the bar that you consciously skipped it (so the next refresh
     doesn't re-litigate).

3. **Re-run the genericization litmus.** No project-specific noun should survive.
   Adapt this grep to your project's identifiers:

   ```bash
   grep -rniE "<your-project-name>|<your-domain-nouns>|<your-core-type-files>" .
   ```

   Any hit is a candidate to genericize. Legitimate generic uses of a word (e.g.
   "type *contract*", a persona *roster*) are fine — judge by whether a reader
   outside your project would be confused or would just read it as the common term.

4. **Re-check `adapting.md`.** If you added or changed something a project must supply,
   update:
   - the **What you supply** section of the file you touched, if it has one, and
   - the matching paragraph in [`adapting.md`](adapting.md).

   The `domains/stakeholder-persona-template.md` angle placeholders are **authoring prompts, not
   decisions an adopter makes**, so [`adapting.md`](adapting.md) deliberately leaves them
   out; do not chase them as missing paragraphs.

5. **Re-read the navigation table.** If you added, removed, or retitled a file,
   update the navigation table and the "read it when" column in the README.

6. **Re-sync the altitude headers.** The corpus carries a layered on-ramp — two sibling
   on-ramps, [`start/overview.md`](start/overview.md) (the anatomy: ideas named one at a time) and
   [`start/day-in-the-life.md`](start/day-in-the-life.md) (the physiology: those ideas shown in
   motion across one slice), plus a standardized header on each chapter; when a body
   changes, the layers above it can silently go stale. For every chapter you edited:
   - Re-check its **`TL;DR — the mechanisms`** block still matches the body's actual
     mechanisms (a removed/added Part means a removed/added bullet).
     **One deliberate variation, checked and kept:** [`practice/directing-craft-doctrine.md`](practice/directing-craft-doctrine.md)
     heads its block `TL;DR — **the craft**`, because the chapter covers human craft rather
     than mechanisms. That is intentional prose, not drift — do not homogenize it, and do
     not let a literal header check re-flag it each refresh.
   - Re-check the **`In one line`** and **`Read this when`** lines still hold.
   - If the change touched one of the nine big ideas, re-check that idea's paragraph in
     `start/overview.md`, the chapter's `Big ideas` / `Depends on` back-links, **and** the
     beat-index table in `start/day-in-the-life.md` (it labels each beat with an idea + chapter,
     so a renamed idea or retitled chapter stales a cell or a link there). Ideas 8–9 (the
     unattended fleet) are deliberately absent from `start/day-in-the-life.md` — that on-ramp
     follows a present-lead afternoon, which never meets them.
   - If you added, removed, or retitled a chapter, update the `start/overview.md` map table and
     the chapter's row, add/remove its altitude header, and re-check the
     `start/day-in-the-life.md` beat-index links into it.

7. **Run the consistency check.** A grep-level sweep that catches header drift, broken
   cross-links, and orphaned glossary terms. None of these should print anything:

   ```bash
   # (a) every chapter has the four required header elements (the §6 set: In one line,
   #     TL;DR, Read this when, Big ideas). The roster is the chapters only — OVERVIEW.md,
   #     adapting.md, and A-DAY-IN-THE-LIFE.md are sibling on-ramps (see §6), not
   #     chapters: they carry the `> **In one line.**` lead but deliberately omit the
   #     chapter header, so they are excluded here by design rather than flagged MISSING.
   for f in *-doctrine.md stakeholder-persona-guide.md stakeholder-persona-template.md; do
     for needle in '> **In one line' '**TL;DR' '**Read this when' '**Big ideas:'; do
       grep -qF "$needle" "$f" || echo "MISSING [$needle] in $f"
     done
   done

   # (b) every cross-link into an OVERVIEW heading resolves to a real heading slug
   grep -rhoE 'OVERVIEW\.md#[a-z0-9-]+' *.md | sort -u | sed 's#OVERVIEW.md##' | while read -r a; do
     grep -E '^#{1,3} ' OVERVIEW.md \
       | sed -E 's/^#+ //; s/[^A-Za-z0-9 -]//g; s/.*/\L&/; s/ +/-/g; s/^/#/' \
       | grep -qx "$a" || echo "BROKEN anchor $a"
   done

   # (c) every Depends-on / sibling chapter link points at a file that exists
   grep -rhoE '\]\(([a-zA-Z0-9_-]+\.md)\)' *.md | sed -E 's/.*\(([^)]+)\)/\1/' | sort -u \
     | while read -r m; do [ -f "$m" ] || echo "DEAD link target $m"; done

   # (d) every bolded term in OVERVIEW.md's ## Glossary appears in some chapter body.
   #     Scope extraction to the Glossary section (awk range) — a file-wide `- **…**`
   #     match also catches the pitch/assumption bullets, which are not glossary terms.
   #     Normalize a term by dropping any " / alternate-form" tail (e.g. "Trunk / base
   #     branch" → "Trunk"). Pass the chapter set as a literal glob, not a variable, so it
   #     word-splits under bash *and* zsh (an unquoted string var stays one word in zsh).
   #     (The awk range assumes `## Glossary` is the LAST `## ` section in OVERVIEW.md; if
   #     a later `## ` section is ever added, re-bound the range to that heading.)
   awk '/^## Glossary/{g=1;next} /^## /{g=0} g' OVERVIEW.md \
     | grep -oE '^- \*\*[^*]+\*\*' | sed -E 's/^- \*\*([^*]+)\*\*/\1/; s# */.*##' \
     | while read -r term; do
       grep -rilqF "$term" *-doctrine.md stakeholder-persona-guide.md stakeholder-persona-template.md \
         || echo "ORPHAN glossary term: $term"
     done
   ```

   A `MISSING`/`BROKEN`/`DEAD`/`ORPHAN` line is a real defect — fix it before publishing.
   (Check (d) is advisory: a glossary term may legitimately appear only in OVERVIEW's own
   pitch or map, not in a chapter body — confirm by eye rather than auto-trusting it.)

8. **Re-publish the snapshot.** Push the refreshed files to the publish target and
   update the recorded URL / date wherever you track it. State the new snapshot date
   in the README's provenance section if you keep one there.

## Publishing a refresh

Once the checklist above is clean:

1. **Push the snapshot** with the sync script — one commit per sync, parented on the
   remote tip, carrying the corpus tree directly.
2. **Cut a dated tag** — `vYYYY-MM` on the commit the push created. This is the
   consumer-pin contract stated in the [README](README.md): readers pin to a tag, not to
   `main`. Write the tag message as the release note — what changed, and which chapters
   are new — because for a snapshot corpus the tag *is* the changelog.
3. **Note any corrections separately from additions** in that message. A reader who
   already adopted a chapter needs to know that something they were told is now retracted;
   that is a different obligation from "there is more to read."

Tags are never rewritten. A correction ships as the next tag.

## What never gets ported

- **Runnable tool internals** (CLI argument parsing, file-path constants, framework
  glue). The doctrine documents the *contract*; the code stays at the source.
- **Project-specific content and examples.** Genericize or drop.
- **Churn that didn't change the doctrine.** A refactor that left the invariant
  intact is not a corpus change.

Keep **model-specific** guidance (e.g. a current model's behavioral defaults) — that
transfers to anyone using the same model, even though it's not "project-agnostic" in
the strict sense.
