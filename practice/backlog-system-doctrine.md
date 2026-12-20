# A file-per-work-item backlog system

> **In one line.** One markdown file per work item, lifecycle state in its frontmatter
> and ownership in a git ref — diffable, server-free, and safe for many concurrent
> worktrees.

**TL;DR — the mechanisms**
- One file per work item; lifecycle stage lives in frontmatter, not in folders.
- "Who owns it" is an exclusive-create git ref — a claim exactly one session can win.
- A stage machine with a decomposition gate stops an over-large item from starting.
- Typed parent items (epic / record) model the work-about-work.
- Tooling parses committed frontmatter across branches; a raw grep is not the read path.
- **One** relation field carries ordering; the soft `informs` link carries no direction — measured, not assumed.
- The archive is never deleted, and reviving from it re-arms the gates on **two** channels — every field made durable at close is a revival hazard.

**Read this when** you need a concurrent-safe backlog without a server or a database.
**Big ideas:** [concurrency without collision](../start/overview.md#2-concurrency-without-collision) · [durable handoff](../start/overview.md#4-durable-re-derivable-handoff)
**Depends on:** [work-item refinement](work-item-curation-doctrine.md) (the procedure that produces an item worth promoting through this machine)

---

How to run a backlog where each work item is **one markdown file**, its lifecycle
state lives in that file's **frontmatter**, and "who is working on it" lives in a
**git ref** rather than the file. The result is a backlog that is diffable,
grep-resistant-but-tool-readable, and **safe for many concurrent worktrees on one
repo** without a server, a database, or a lock daemon.

This is project-agnostic doctrine drawn from a working implementation. It names the
things a project must supply for itself, such as its id prefix, its directory names
and its section headings, and leaves each value to you. The *What you supply* section
near the end collects them in one place.

A companion runnable tool ships the verbs described here as a single CLI (referred
to throughout as **`bl`**, the "backlog" tool — rename to taste).

What hidwid-tools, one implementation of this method, does for this chapter is mapped in
[`implementations.md`](../implementations.md).

---

## Why this shape

Three problems sink most lightweight backlogs as soon as more than one person — or
more than one agent in more than one worktree — touches them at once:

1. **Merge conflicts on a shared index.** A single `BACKLOG.md` or a tickets table
   in one file conflicts on every concurrent edit. *Fix: one file per item.* Two
   sessions creating two items touch two different files; nothing conflicts.
2. **Lost claims / double-claims.** "Who's working on this?" stored *in* the item
   file races: two sessions both read "unclaimed," both write "claimed," both
   commit on their own branches, and the conflict only surfaces at merge — after
   both did the work. *Fix: claims are git refs created with exclusive semantics*,
   atomic across worktrees that share one object store.
3. **State drift between branches.** A long-lived branch flips an item to
   in-progress; a sibling worktree querying "what's next?" from its own checkout
   never sees that flip and hands the same item out again. *Fix: cross-branch reads
   straight from the git object store*, not the current working tree.

The system below is the smallest set of mechanisms that solves all three while
keeping the backlog as plain files a human can read, edit, and diff.

---

## The four moving parts

| Part | Where it lives | What it answers |
|---|---|---|
| **The item file** | `<backlog-dir>/<id>.md` | What is the work? (prose body) |
| **Frontmatter** | YAML block at the file top | What stage / priority / dependencies? |
| **The claim** | `refs/claims/<id>` git ref | Who is working on it right now? |
| **The terminal archive** | `<shipped-dir>/<id>.md` | What closed, and on which branch? |

Stage, priority, and dependencies move by **editing frontmatter in place** — never
by moving the file between folders. The file moves exactly once, at the end of its
life, from the backlog directory to the shipped directory.

That table is the **in-tree** home, where the item files travel with the project
repo. There is a second home: a **shared board**, a separate repository on the host
that holds the items of every project there, so the project tree carries none of them.
On a shared board an item's stage is one shared fact, the same from every branch, and
a claim stays a ref local to the host that made it. Several sections below solve
problems of the in-tree home (an item stranded on a branch, a stage that differs
between branches); each says so, and on a shared board the problem does not arise.

---

## The stage machine

Every item has a `stage`, advancing in one direction through a fixed ladder:

```
triage → designing → ready → in-progress → (terminal)
```

- **triage** — captured, not yet specified. The inbox.
- **designing** — being specified; the spec is being written and decomposed.
- **ready** — specified, decomposed, and claimable. This is the *only* stage the
  "what's next?" picker draws from.
- **in-progress** — claimed and being worked. Set by the claim verb.
- **terminal** — shipped, deferred, superseded, or decided (the item's deliverable
  was a decision, recorded in place of a build). The file has moved to the
  shipped directory and dropped its `stage` field (see *Terminal items*).

The ladder is deliberately short. The load-bearing transition is
**designing → ready**, because that is where the *decomposition gate* fires (below).
Everything upstream of `ready` is invisible to the work picker, so an
under-specified item cannot be handed out as work. This shape is not the first — the
ladder and its stages were reshaped more than once as real collisions surfaced (the
`parentKind` migration below is one such reshape); treat it as what converged, not a
design fixed up front.

Stage transitions go through the tool, which runs the check for the current stage
before advancing. The step to ready has a verb of its own, which re-derives every
readiness condition and refuses on any failure (see
[work-item refinement](work-item-curation-doctrine.md)). A stage edited by hand skips
those checks, so the stage is not edited by hand. That rule is a promise; a guard that
refuses raw writes to the items can back it as a tripwire against a careless edit.

---

## Frontmatter: the item's state

The frontmatter is the entire machine-readable surface of an item. Keep it small
and typed. A representative schema:

```yaml
---
id: <prefix>-<n>          # canonical id; also the filename stem
title: <one line>
schemaVersion: 1          # frontmatter schema version (see Migrations)
stage: <triage|designing|ready|in-progress>
priority: <bucket>        # one of a few ordered buckets; absent ranks at the default
requires: [<id>]          # ids that must be terminal before this is eligible
conflict-with: []         # ids that must not be *claimed* concurrently
supersedes: []            # ids this replaces
informs: []               # soft relationship links (a child ticket lists its epic)
arc: <id>                 # optional: the epic this child ticket belongs to
single-session-justified: # optional: bypass the decomposition gate, with a reason
parentKind: <kind>        # optional: the parent's kind, epic or record (see Parent items)
---
```

Rules that keep the schema honest:

- **The full filename stem is the canonical id, verbatim.** The file T-7.md *is*
  item `T-7`. A suffixed archive filename keeps its **whole** stem as the id — the
  file T-7-some-slug.md is the id `T-7-some-slug`, and `requires:` references it by
  that full stem, *not* a truncated `T-7`. Treat the stem as opaque; an anchored
  `<prefix>-<digits>` pattern is a *sanity filter* for skipping non-item files,
  never a truncation extractor. Above all, never derive an
  id with `split('-')[0]` (that yields the prefix alone and silently breaks every
  dependency check).
- **`id` carries a typed prefix.** The **id prefix** registry (your domains: features,
  infra, content, …) is a configurable set. New ids are minted by scanning all
  known ids — across the backlog dir, the shipped archive, **and** live claim refs
  — and taking the next free number, never by counting files.
- **Arrays are arrays.** `requires`, `conflict-with`, `supersedes`, `informs` are
  lists of ids. Empty is `[]`, not absent.

### Terminal items

On close, an item file moves to the shipped directory and its frontmatter is trimmed
to a fixed **whitelist** — the fields that still mean something after the close
(`id`, `title`, `schemaVersion`, the dependency arrays, plus `shipped-on: <branch>`
and an optional `terminal: deferred|superseded|decided`; absence of `terminal` means
shipped). Working-state fields (`stage`, `priority`, the gate-override flag) are
dropped — they have no post-close meaning. The body is collapsed too: a **designated
set of ephemeral section headings** is stripped so the archive records *what the
item delivered*, not the scaffolding around it. The reference set drops an open-questions
section always and rewrites a history section to a one-line "shipped on `<branch>`"
stamp. It keeps the spec section under every terminal kind, so the archive still says
what was specified. Any working section you want gone post-close must be an explicit
member of that strip set.

Terminal files are **never deleted.** The archive is the project's durable memory.

**Terminal is terminal — but revival is real, and it needs its own verb.** Moving an
archived item back into the live backlog is a legitimate, recurring operation. Do it by
hand and you import the archive's state into a fresh design cycle, which is a specific and
non-obvious hazard:

> **Every field you make durable at close becomes a revival hazard.** The moment you widen
> the terminal whitelist to keep a gate-attendance marker — *this item's review pass
> fired*, *this item was granted an override* — you have created a path by which a revived
> item arrives carrying a **fired-pass claim and a bypass token it never re-earned**. Before
> the widening, the close erased them and revival was self-cleaning.

So a `revive` verb must re-arm the gates on **both** channels, and the second is easy to
miss:

- the **frontmatter** strip set (the attendance markers, plus `shipped-on` and `terminal`), and
- the stale **body stanza** — a committed review block that the promote gate reads for
  presence. In the reference implementation this is the **larger** channel by roughly
  20×, precisely because body-collapse-on-close was never designed to drop it.

Land a revived item at the *first* stage, unconditionally. A revived item has no
priority, so it ranks at the default bucket, and a **deferred** one carries an explicit
"don't work this yet" verdict — so restoring it straight to a claimable stage is a trap.
And have the validator warn on a live item still carrying `shipped-on`/`terminal`, which
catches the hand-edited door.

---

## The git-ref claim model (the crux)

A claim is **not** a frontmatter field. It is a git ref at `refs/claims/<id>`,
created atomically:

```
git update-ref --create-reflog -m "session:<session-uuid>" \
    refs/claims/<id> <HEAD-sha> 0000…0000
```

The trailing all-zeros old-value is the load-bearing trick: `update-ref` with an
old-value of "0000…" means **"create only if it does not already exist"** — the
kernel-level compare-and-swap fails if the ref is already present. So two sessions
racing to claim the same id: exactly one `update-ref` succeeds, the other gets
`reference already exists` and is told the item is taken. No lockfile, no daemon,
atomic across every worktree sharing the object store.

Why a custom ref namespace (`refs/claims/…`, not `refs/heads/…`):
- It stays out of `git branch` output and ordinary tooling.
- It is not pushed by a normal `git push`, so claims never leak to a remote.
- `for-each-ref refs/claims/` enumerates exactly the active claims.

Claims are created by `claim`, deleted by `ship` and by `release`. The reflog
message stamps the **session identity** (`session:<uuid>`), which is what makes
liveness detection possible.

### Claim liveness — surviving a dead session

A claim that outlives its session (hard crash, killed terminal, remote archive)
would otherwise block the item forever. Detecting "is the claimant still alive?"
cannot always rely on a process PID — in some deployments (e.g. a supervised
remote-fleet harness) worktree locks share an immortal supervisor PID, so
`kill -0` always says "alive" and cannot tell a dead session from a live one. The
reference implementation instead uses two per-session signals, both reliable on a
single local (non-network) filesystem:

1. **A session id** stamped into the claim's reflog at claim time (the value of an
   env var the harness exports per session; absent → the stamp is the bare word
   `claim` and liveness reads `unknown`).
2. **A per-session heartbeat artifact's mtime.** *This signal is harness-specific.*
   The reference implementation reads the AI coding harness's per-session
   transcript file (`<config>/projects/<slug>/<session-id>.jsonl`), which the
   harness rewrites on every message/tool result — so its mtime is a free passive
   heartbeat. **A consumer on a different harness substitutes whatever per-session
   liveness artifact its environment maintains** (a heartbeat file, a touched
   lockfile, a process registry), or — if it has none — drops to *claim-absence
   only* plus a manual stale-clear.

Given those two signals, liveness is a three-way verdict (`live` / `dead` /
`unknown`):
- `unknown` — the claim has no session stamp (an old-format or env-less claim).
  Refuse to guess; a human resolves it.
- `dead` — session id present but the heartbeat artifact is gone, or its mtime is
  older than a generous threshold (90 minutes is a sound default — long enough to
  tolerate a multi-agent dispatch or a wait on human input).
- `live` — session id present and heartbeat mtime within the threshold.

The *adopt* handoff (below) uses this verdict to auto-clear a dead claim while
still refusing a live one. **Claim-absence — not PID-liveness — is the primary
abandonment signal;** the liveness probe is only the recovery path for a claim
that was never released because the session died before it could.

---

## Forward-only frontmatter migrations

The frontmatter schema *will* change (a new field, a renamed key). Old item files
on disk and on long-lived branches must keep parsing. The pattern mirrors an
application's migration of its stored data:

- An ordered **migration array**: index `N` is a pure function `fm → fm` that
  upgrades a schema-`N` frontmatter object to schema-`N+1`.
- `schemaVersion` on each file records the last migration applied. On load, run
  migrations from the file's version up to `array.length`; a fresh file starts at
  `array.length`. An **absent** `schemaVersion` defaults to `0` (a pre-schema file),
  not an error.
- **Append-only.** Never edit a shipped migration — old files migrate forward
  through the whole chain on every load. A version *above* the current max is a hard
  error (a file from the future). A configurable **minimum-version floor** (default
  0, i.e. no floor) lets you hard-fail or wipe files too old to migrate, mirroring
  stored-data migration — raise it only as a deliberate break-glass.

This runs at *parse* time, in memory, every load — so every consumer (the picker,
the validator, the listing) sees a uniform current-schema object regardless of what
shape is on disk. The files themselves are rewritten to the new shape only when a
verb next edits them.

---

## The dependency graph

Three relationship fields, three distinct meanings:

- **`requires: [ids]`** — a hard gate. An item is not *eligible* (not handed out by
  the picker) until every id in `requires` is **terminal** (shipped). This is the
  ordering primitive.
- **`conflict-with: [ids]`** — a mutual-exclusion lock. An item is blocked while any
  id in `conflict-with` is **claimed** (not closed — *claimed*). Use it for two
  items that touch the same volatile surface and shouldn't be in flight together.
- **`informs: [ids]`** — a soft link, no gating effect on its own. Not even a typed
  **parent** (below) reads it: an epic finds its child tickets by their own `arc:`
  field, never by this list.

> **`requires:` is the ONLY ordering channel, and `informs:` carries no direction at
> all.** This is worth stating as a prohibition because the opposite reading is the
> natural one and it is wrong. Measured over 211 live `informs` edges in a mature
> backlog: parent→child 17, child→parent 21, **neither 173 (82%)**, plus 12 reciprocal
> pairs. It cannot bear ordering semantics in either direction — and a single sweep that
> assumed it could produced 21 "inversions" to fix, **every one of them false.**
>
> When you split a child ticket off an epic, two edges carry two different facts: the
> **link on the child** (the child names its epic, in its own `informs:` and in `arc:`;
> the epic's list does not grow), and **ordering in `requires:`**, between whichever
> items must land in sequence. Never let the link stand in for the order: `informs:`
> says only that two items are related, and reading a direction into it silently
> inverts the intended order.

The validator enforces the graph's integrity:
- **No dangling requires** — every required id must exist (in backlog or archive).
- **No cycles** — `requires` edges are checked for cycles via a depth-first
  three-color walk; a cycle is a hard error.
- **No duplicate ids** — two files claiming the same id, or a backlog id colliding
  with a closed item's id, is a hard error (this is the failure a parallel-id-minting race
  produces, so guard it explicitly).

### Eligibility, in one place

The picker ("what should I work on?") draws from exactly the items that are:
`stage === ready` **and** not claimed **and** all `requires` terminal **and** no
`conflict-with` peer claimed **and** not an *epic* (an epic is never handed out as
work; the picker reports it as waiting on its child tickets, or as ready to close)
**and** not already in-progress on another branch — sorted by priority bucket, highest
first, with a fixed tie-break inside a bucket. Keep this predicate as **one pure
function** the picker and the listing both call, so "eligible" means exactly one thing
project-wide.

### Parent items: one typed `parentKind`, two shapes

An item that exists to *organize other items* rather than carry its own unit of work
is a **parent**. There are two genuinely distinct parent shapes, and the
load-bearing lesson is that **they differ in where they live, whether they are ever
worked, and how they close** — so the kind must be a *typed field*
(`parentKind`), not a memorized convention. Encoding it as one boolean
(`coordinator: true`, the shape this doctrine originally carried) collapses the two
behaviors into one and silently mis-handles one of them; a typed enum lets the
validator enforce the right rule per kind instead of leaving it to prose.

| Kind | How its children link | Lives at | Close |
|---|---|---|---|
| **epic** | each child ticket names it (`arc:`, and its own `informs:`) | the live backlog, at any open stage | Never claimed and never handed out as work: its work *is* its child tickets. Once **every child ticket is terminal** the validator says the epic is ready to close, or ready to retire if none of them delivered anything. A delivered epic closes as done only through its **close check**: a stanza that re-reads the epic's intent against its roster of child tickets and says whether anything it named went unowned. An epic that delivered nothing is retired instead (deferred or decided), with no close check. |
| **record** | *down* at its children | terminal (archived) | An incident/record parent — a *record*, not work; never claimed or worked. It goes into the terminal archive **on creation** while its children stay live in the backlog. A record parent sitting in the active backlog is a validation error. |

A third kind once existed, a planning epic that sat at `designing` and wrote a rollout
playbook; it is retired, and that planning work is now an ordinary child ticket of the
epic.

Why the kind matters and is enforced, not just documented: the picker is the one
consumer that must never be surprised, and both kinds are *defined* by "don't hand me
out the way you'd hand out ordinary work." So the picker and the claim verb refuse an
epic at every stage, and the validator refuses a record in the live backlog, as hard
invariants. A boolean cannot express that; the typed kind is what
makes "this parent was handed out as work" a caught error rather than a convention
someone forgets.

> **Migrating off a boolean.** If you started with a `coordinator: true` boolean (the
> epic case), introduce `parentKind` and add a forward frontmatter migration
> (above) that rewrites `coordinator: true` to the epic kind. Old items
> migrate forward on load; the boolean is retired without touching archived files.

---

## Decomposition: the designing → ready gate

The single most valuable rule in the system. Promotion from **designing → ready**
fails unless the spec is genuinely one session of work. Concretely, the gate
rejects a spec that is too big to be one claimable unit:

- The **spec section** (e.g. `## Spec`) must exist.
- It must have **≤ 4 top-level bullets**.
- It must contain **no sequenced-pass keywords** (`Pass N`, `Step N`, `Phase N`,
  "first/second pass" …) **leading a top-level item or a sub-heading**. These signal
  multi-session work masquerading as one item. The scan is position-anchored: a keyword in
  ordinary prose — overwhelmingly a *citation* of some other procedure's numbering — is
  exempt. Measured over 187 Specs before anchoring, 5 of 6 hits were such citations.
- **Override:** a `single-session-justified: <reason>` frontmatter field bypasses
  the gate, for the rare genuinely-atomic-but-wordy spec.

> Implementation note: the section names (e.g. `## Intent`, `## Spec`) and the keyword
> blocklist are genuinely yours to supply (*What you supply* below lists them). Whether
> they live as constants in the source or in a config object is an implementation
> choice; pull them into a config object only if you expect to vary them from one
> deployment to the next.

When the gate fails, the fix is **decomposition** — split the item into children
(below), each its own claimable unit. Decomposition is the *default exit shape* of
the designing stage, not an exception.

The triage → designing gate is lighter: it just requires an **intent section**
(e.g. `## Intent`) so an item can't reach designing as a bare title.

### Children

A `new-child` verb mints letter-suffixed children of a parent
(`T-8` → `T-8a`, `T-8b`, …), one per supplied title. Each
child links back to its epic, in `informs:` and in `arc:`; the epic's own `informs:`
does not change. The epic is ready to close once every child ticket is terminal. An
optional **chain** mode additionally sets each child's `requires:` to the previous
child, forcing sequential execution. Mint children in one atomic commit.

The same verb family sets the parent's kind at mint time rather than by hand-editing
frontmatter: a `--kind` flag on `new-child` marks the parent an *epic*, and a
separate `new-record` verb mints a *record* parent straight into the terminal archive
(it is archived on creation) while leaving its children live in the backlog. An epic is
the only kind the child-spawning path creates.

### Coverage-add items: enumerate the debt before promoting

One class of item resists the decomposition gate because its true size is *hidden at
groom time*. A **coverage-add item** is any item whose deliverable is "apply
\<instrument\> to \<area\> for the first time" — a lint rule newly pointed at a
directory, a `strict` flag on a loose module, a test suite over a service that had
none, an accessibility audit on a surface never audited. Unlike a point fix (whose
cost you can read off the spec), a coverage-add item's real cost equals the area's
**latent debt**, which is unknown until the instrument first runs over the whole
area.

Two obligations make that cost visible *before* the item is handed out:

- **Enumerate at groom time.** Before promoting a coverage-add item designing →
  ready, run the instrument over the area **once** and paste its violations into the
  spec as a checklist. The instrument already exists as a runnable tool in the cases
  that matter, so the run is cheap; it converts a session-time surprise into a
  budgeted list. **Run the *whole* instrument over the *whole* area and cross-check
  its headline total** — a hand-picked file subset whose per-rule counts merely
  *look* complete will mis-size the work, and a per-rule *global* gate cannot flip to
  enforcing until that rule is globally zero, so a partial enumeration sizes the
  wrong program. Record the instrument's own total next to the checklist so a reader
  can confirm the list sums to it. (Worked failure: an enumeration that measured the
  logic files but silently dropped the UI layer reported a fraction of the real
  violation count — internally consistent, globally wrong.)
- **Split the point fix from the sweep.** "Fix this one instance" (cost knowable
  from the spec) and "bring the whole area instrument-clean and add the gate" (cost =
  latent debt) are *different units of work*. A title written for the one-liner that
  silently bundles the sweep hides the sweep's cost from estimation and scheduling.
  When both live in one designing item, split before promoting: one item for the
  named instance, one for the sweep with its debt enumerated as above.

---

## Release-on-pause and the adopt handoff

Multi-session work needs a way to put an item down without finishing it, such that
a *fresh session in a different worktree* can pick it up — without returning to the
original local state.

- **pause** (release-on-pause): drop the claim ref but **keep the item at
  `in-progress`**. The branch — not the worktree — carries the work. Because the
  claim is gone, the item reads as "nobody is holding this," which is the correct
  abandonment signal (claim-absence, per the liveness discussion). Commit a handoff
  note first (below).
- **adopt**: from a fresh worktree, re-acquire a paused (or dead-claimed) item:
  free the branch from its old (possibly locked/zombie) worktree, check it out
  here, and re-create the claim. The liveness probe gates this — a *live* claim is
  refused, a *dead* one is auto-cleared.

### The handoff block

A multi-session item carries a small, re-derivable **handoff block** in its body
(under a **resume section** heading, e.g. `## Resume`) with three labelled parts:

- **Done.** Committed work so far (with SHAs where it helps).
- **Next.** The single next concrete action.
- **In flight.** Open decisions, partial state, constraints (e.g. "these commits
  intentionally not on the trunk until phase N").

It is working state, not a contract — intended to be ephemeral, so add its heading
to the close-time strip set (above) if you want it guaranteed gone on close. Keep it
terse: it is a pointer back into durable state (commits, the dependency graph), not
a transcript. The validator surfaces its *absence* on an in-progress item as a
**non-blocking notice**, nudging the handoff without ever gating on it. The pause verb
is stricter: it refuses an item with no handoff block, because that block is what marks
the item paused rather than abandoned.

---

## New doc-only items reach the trunk immediately

This section is for the in-tree home. On a shared board a new item reaches shared
state the moment it is filed, and none of what follows is needed.

When a session discovers new work and files a work-item for it, that item is a
**pure doc change** — one new markdown file, no code. The default close ceremony
would carry it to the trunk only when the current branch closes, which may be
sessions away. That delay has real cost: parallel sessions cannot see or claim the
item in the interim, and if the current branch is abandoned the item disappears
with it.

The fix: a doc-only item is **cherry-picked to the trunk under the same merge-lock
used for every trunk write**, as a standalone operation independent of the current
branch's close. The steps are:

1. **Commit the item in isolation** — not bundled with code — so it is
   cleanly cherry-pickable with no unintended diff.
2. **Acquire the merge-lock**, cherry-pick that commit to the trunk, push, release
   the lock. Because it is doc-only, no merge gate run is needed (or rather, any gate
   that auto-skips doc-only changes will auto-skip it — the discipline is the same
   machinery, not a special bypass).
3. **Leave the item on the current branch too.** At close, the branch-to-trunk merge
   sees identical content and git deduplicates it cleanly — no conflict, no
   double-add.

**Why use the merge-lock for something this cheap?** Uniformity. The lock is the
single point where trunk-ref writes serialize. Honoring it even for a doc-only
cherry-pick keeps the discipline uniform and avoids a class of "it's trivial so I
skipped the lock" races. The wait is short; correctness beats shaving it.

The rule applies only when all three hold: (1) the item is **new** work discovered
this session, not a refile of existing work; (2) it is **independent** of the
current branch's code — a pure new file, no code entanglement; (3) the merge-lock
is acquirable within the session. If any condition fails, let the item ride the
branch to close as usual.

---

## Reading state correctly (two traps)

1. **Never grep the raw item files for state.** A `grep 'stage: ready' *.md`
   matches any field-shaped line — example blocks in a README, draft fragments,
   this very doctrine — yielding *phantom items*. The tool is the read surface: it
   parses frontmatter and skips non-item files. (Defensive belt-and-braces: write
   the schema *example* in your README with a reserved non-matching id and the
   `stage:` enum spelled as a union, so a stray grep can't mistake the example for
   a live item.)
2. **Cross-branch reads come from the object store, not the working tree.** Verbs
   that *mutate the current branch* (claim, promote, ship, release) read and write
   the working tree — correct. Verbs that answer *"what is known across the whole
   project?"* (the picker, id-minting, validation) must read item presence and
   stage from **every local branch's committed state** (`ls-tree` + `cat-file`
   over `refs/heads/`), because a sibling worktree's branch may carry committed
   work this checkout has never seen. Cache the cross-branch index per process.
   This trap belongs to the in-tree home: on a shared board the stage is one shared
   fact, read from the board, and no branch can disagree with it.

### The trunk-leak caveat

In the in-tree home, the trunk branch (the **base branch**, e.g. `main`) is the one
branch where an `in-progress` stage is always spurious: the in-progress flip is meant
to live only on a feature branch, so if it reached the trunk, a merge carried it there
by accident. Cross-branch consumers should treat an `in-progress` item on the trunk as
phantom (exclude it from "blocked, in flight elsewhere" reasoning), and the
validator should flag it for cleanup.

---

## The invariant suite

A single `check` verb is the project's truth-keeper. Give it tiers that share one rule
set and differ in cost and strictness:

- **fast** — skips the expensive whole-graph and cross-branch walks; everything cheap
  still runs (schema/parse, orphaned claim refs, the **parent kind** rule — a record
  not terminal is an error — and the **epic-ready-to-close** signal).
  Cheap enough for a pre-commit hook.
- **default** (full) — adds the expensive walks on top of the fast set. This is the
  real CI gate.
- **strict** — treats warnings as errors too.

Beside errors and warnings, keep a third class: an **advisory**, printed by every tier
and never changing the exit code, for a nudge such as a missing handoff block. Which
check sits in which tier is a cost decision for your implementation, not doctrine;
the escalating fast → default → strict shape is the pattern to copy.

`check` never throws on the first problem — it accumulates and reports all of them,
so one run surfaces the whole mess rather than one error at a time.

---

## IDs are provenance, not identifiers

A work-item id (`T-7`) is a *project-management* handle. Keep it out of
**codebase identifiers** — the names of source files, test files, and the
`describe`/`test` labels inside them. A reader should learn what a module or test
covers from its name, not by translating an id back into "what that work was." This
keeps a clean seam between the tracker and the code.

- **Names describe intent, not tickets.** `retryBackoff.test.ts`, not
  `T7Retry.test.ts`; `describe('retry backoff', …)`, not `describe('T-3 — …', …)`.
- **One durable exception: a real sequence number that indexes a structure.** A
  migration's index (`migration65BackfillTimestamps.ts`) is a legitimate
  identifier — the index anchors a real array position. The redundant part to drop
  is the *ticket* id, not the structural number.
- **Ids stay welcome as provenance** — in comments, commit messages, and the
  terminal archive (`<shipped-dir>/<id>.md`, never deleted), so an id in a comment
  is a durable, greppable link to the *why*.
- **The boundary in one line:** codebase identifiers say *what*; the ids that link
  to *why* live in comments, commits, and the archive.

Why it pays off: the tracker churns — ids get superseded, renamed, merged — so a
codebase that embedded them forces a reader to look each id up before the name means
anything. Intent-named identifiers read on their own.

---

## What you supply

Everything project-specific in this chapter is one of the things below. Lift the
doctrine around them verbatim and supply your own value for each. You can work them
out yourself, or let a coding agent read your repo and propose them —
[`start/overview.md`](../start/overview.md) has a prompt for that.

| What you supply | What it is, and how to choose it |
|---|---|
| The **id prefix** registry | The set of id domains (features / infra / content / …). Id-minting and validation read it. |
| The backlog directory | Where active item files live. |
| The shipped directory | The terminal archive, where an item file moves once, at close, and stays. |
| The **base branch** | The trunk you merge from (e.g. `main`), and the branch the trunk-leak check reads. |
| The **spec section** and **intent section** | The pair of section headings the promotion gates fire against (e.g. `## Spec` and `## Intent`). |
| Decomposition keywords | The sequenced-pass keyword blocklist the designing → ready gate scans for, anchored to the start of an item or a sub-heading. |
| The **resume section** | The heading of the multi-session handoff block (e.g. `## Resume`). The validator notes its absence on an in-progress item without blocking; the pause verb refuses an item that lacks it. |
| The priority buckets | The few ordered values an item's priority may take, lowest first (e.g. low, normal, high, now), and the one an item with no priority ranks at. |
| The session id source | The env var your harness exports per session (e.g. a Claude Code-style session-id variable). The claim's reflog stamp and the liveness probe read it. |
| The liveness heartbeat source | The per-session artifact whose mtime proves a claim is live (e.g. the harness's transcript `.jsonl`). **Harness-coupled, not a constant swap.** |

The claim namespace, `refs/claims/<id>`, is already project-neutral and needs no
change. Whether the rest live as constants in the source or in one config object is
an implementation choice. Centralize them into a config object only if you expect to
vary them from one deployment to the next.

One of them is *not* a simple constant swap: the **liveness heartbeat source** (the
per-session artifact whose mtime proves a claim is live) is coupled to the host
harness. See *Claim liveness* — a consumer on a different harness must supply its
own heartbeat artifact or fall back to claim-absence only.

Every chapter's decisions, gathered in one place, are in [`adapting.md`](../adapting.md).

---

## When to adopt this

This system pays for itself when **two or more agents or people work the same repo
concurrently** and a shared index would conflict, or when work routinely spans
multiple sessions and needs durable, re-derivable handoff. For a solo, single-stream
backlog it is more machinery than a flat list needs — though the decomposition gate
and the terminal archive are worth borrowing even then.

The core that has repeatedly earned its keep, if you adopt nothing else: **one file per item**, **state
in frontmatter**, **claims as exclusive-create git refs**, and **one pure
eligibility predicate**. Those four are what make it concurrent-safe; the rest is
ergonomics on top.
