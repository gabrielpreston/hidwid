# A file-per-work-item backlog system

> **In one line.** One Markdown file per work item, its state in the file and its owner in
> a git ref, so the backlog is diffable, needs no server, and stays safe for many concurrent
> worktrees.

**TL;DR**
- **One file per item.** Its stage lives in the file's frontmatter, moves one way through a short ladder, and never moves the file between folders.
- **The board first.** Items live best on a shared board with one writer; a project tree can hold them instead, at the cost of a stage that can differ between branches.
- **A claim is an exclusive-create git ref**, so of two sessions racing for one item, exactly one wins, and a liveness probe tells a dead claimant from a live one.
- **One relation orders work.** Only the hard dependency orders items; the soft link carries no direction, as a count of real links showed.
- **Decomposition before ready.** A spec too large for one session is split into children before it can be marked ready, and that check is one condition among several.
- **Pause drops the claim and keeps the branch**, so a fresh session can adopt the work.
- **Read state through the tool**, never with a text search over the files, and keep one invariant suite that reports every problem in one run.
- **Ids are provenance.** They belong in commits, comments and the archive, not in the names of code.
- **Revival clears what the close kept.** A closed item keeps the marks of its review; reviving it strips them from its fields and from its body.

**Read this when** a backlog has to be safe for concurrent sessions without a server or a
database.
**Big ideas:** [concurrency without collision](../start/overview.md#2-concurrency-without-collision) · [durable handoff](../start/overview.md#4-durable-re-derivable-handoff)
**Depends on:** [work-item refinement](work-item-curation.md) (the procedure that makes an item ready for this machine to hand out)

Terms used here: a **work item**, or item, is one unit of planned work; a **session** is one
bounded unit of agent work; the **trunk** is the shared branch sessions merge back into, and
to **land** a change is to merge it there; a **claim** records that exactly one session owns
an item; **liveness** is the probe that tells a dead session's claim from a live one; an
**epic** is a parent item that groups child items, and its **close check** is the stanza that
re-reads its intent against its children before it closes as done; the **operator** is the
one human who owns the project. The [glossary](../start/glossary.md) holds the rest.

A backlog that several sessions edit at once fails in three ways. A single index file
conflicts on every concurrent edit. An owner field kept in the item races: two sessions both
read "unclaimed", both write "claimed" on their own branches, and the conflict surfaces only
at merge, after both did the work. And a stage changed on one branch is invisible to a
sibling worktree reading its own checkout, which hands the same item out again. The parts
below are the smallest set that answers all three while the backlog stays plain files a
person can read, edit and diff. Four of them make it safe for concurrent sessions: one file
per item, its state in the file's frontmatter, claims as exclusive-create refs, and one pure
eligibility function. The rest is ergonomics on top of those four.

hidwid-tools is one implementation of this method, as one command-line tool. What it does
for this chapter is mapped in [`implementations.md`](../implementations.md).

## The item and its state

Each work item is one Markdown file. Its body is prose that says what the work is. Its
frontmatter, a short typed block at the top, is the whole of its machine-readable state: an
id, a title, a stage, a priority bucket and its relations to other items. The id is the
file's name, whole and verbatim. A pattern for the id's shape may skip files that are not
items, but it never cuts an id down to its prefix, which silently breaks every dependency
check that names the item.

The stage moves one way, through a short ladder:

- **triage**: captured, not yet specified.
- **designing**: being specified, and split when it is too large.
- **ready**: specified and claimable, and the only stage the picker draws from.
- **in progress**: claimed and being worked.
- **terminal**: closed as shipped, deferred, superseded, or decided, when the item's
  deliverable was a decision recorded in place of a build.

A stage changes by an edit to the frontmatter in place, never by moving the file between
folders. The file moves once, at its close, into a terminal archive, and the archive is never
deleted: it is the project's durable record of what was delivered and why. A stage moves
through the tool, which runs the check for the current stage first, and the step to ready is
the mark-ready step of [work-item refinement](work-item-curation.md), which re-derives every
readiness condition. A stage edited by hand skips those checks, so no one edits a stage by
hand. That rule is a promise; a guard that refuses raw writes to the items can back it as a
tripwire against a careless edit.

The ladder was reshaped more than once as real collisions surfaced, and it is what converged,
not a design fixed up front. The frontmatter's schema changes too, so old files are read
forward: each load applies, in memory, an ordered list of upgrades from the version a file
records, and a file is rewritten in the new shape only when it is next edited.

At the close the frontmatter is trimmed to the fields that still mean something afterwards:
the id, the title, the relations, the branch it closed on, and how it closed. Working state,
such as the stage and the priority, is dropped. A named set of working sections is stripped
from the body too, so the archive records what the item delivered and not the scaffolding
around it. The spec section stays under every kind of close, so the archive still says what
was specified.

Reviving a closed item is a real and recurring step, and it has a verb of its own. Anything
kept on a closed item comes back when the item is revived. In the system this chapter draws
on, the close keeps the record that the item's review ran and any override of the
decomposition check it was granted, so a revived item would arrive looking reviewed and
excused when it was neither. Reviving therefore clears those marks on both channels they live
on: the frontmatter fields, and the committed review stanzas in the body, which the mark-ready
step reads for presence and which the close was never designed to drop. A revived item lands
at the first stage with no priority, since a deferred item carries a "not yet" verdict that a
straight return to a claimable stage would ignore. The validator warns on a live item that
still carries a terminal field, which catches a revival done by hand.

### Why it holds

Two sessions creating two items touch two different files, so nothing conflicts. A stage kept
in the file and changed in place leaves one place to read it and one diff to review. A short
ladder with one claimable stage means an item that is not yet specified cannot be handed out
as work.

### What it gives up

Every reader needs a parser: state in frontmatter is plain to a person and opaque to a text
search, so the tool becomes the only reliable reader. The archive only grows. And each field
the close keeps is one more thing revival has to clear, so the terminal record and the revive
step change together or the revive step goes stale.

### When it does not apply

The shape pays when two or more agents or people work one repository at once and a shared
index would conflict, or when work routinely spans sessions and needs a durable handoff that
can be re-derived. A solo, single-stream backlog gains little from it over a flat list,
though the decomposition check and the terminal archive are worth borrowing even then. A
project whose items carry no stages has no ladder to keep.

## Where items live: the board first

Items live in one of two homes.

- **A shared board.** A separate repository on the host holds the items of every project
  there, so no project tree carries them. An item's stage is one shared fact, the same from
  every branch, and a newly filed item is visible to every session the moment it is filed. A
  board has one writer: a host whose board lives on another host sends its board work there
  as a request between sessions, the form [multi-agent coordination](multi-agent-coordination.md)
  describes.
- **The project tree.** The item files travel with the project's repository, in a backlog
  directory and a shipped directory. This home is simpler to start, and it brings two
  problems of its own, each answered below: a stage can differ between branches, and an item
  filed on a branch is stranded there until that branch lands.

In either home a claim is a ref local to the host that made it.

In the project tree, a session that files a new item while working on something else does
not wait for its own branch to land. A newly filed item reaches the trunk on its own commit,
under the merge-lock: it is committed alone, with no code beside it. The item stays on the
session's branch as well, and when that branch lands git sees the same content and adds
nothing twice. The route is for new work that is independent of the branch's code, and only
when the merge-lock can be had within the session; otherwise the item rides the branch to its
land.

In the project tree, too, the trunk is the one branch where an in-progress stage is always
wrong: that stage belongs on a working branch, so on the trunk a merge carried it there by
accident. Readers across branches treat an in-progress item on the trunk as a phantom, and the
validator flags it for cleanup.

### Why it holds

A shared board removes the cross-branch problems instead of working around them: there is one
stage to read, and a new item is not lost with an abandoned branch. Taking the merge-lock
even for a one-file commit keeps the discipline the same for every trunk write, so no write
skips the lock on the grounds that it was too small to need it.

### What it gives up

A board is one more repository to keep and back up, and a host that is not its writer waits
on a request for every board change. An in-tree item filed on its own costs a commit and a
wait for the merge-lock of its own.

### When it does not apply

A project whose items one person edits on one host gets nothing from the one-writer rule, and
one whose work never spans branches never meets the stranded item.

## The claim: an exclusive-create ref

A claim is not a field in the item. It is a git ref at `refs/claims/<id>`, created with git's
create-only ref update: the update names an all-zero old value, which means "create only if
absent", and git refuses it when the ref already exists. Of two sessions racing to claim one
item, exactly one update succeeds, and the other is told the item is taken. No lockfile and no
daemon take part, and the step is atomic across every worktree that shares the object store.

The ref lives in a namespace of its own, outside the branches. It stays out of branch
listings, an ordinary push does not send it, so claims never leak to a remote, and listing the
namespace gives exactly the active claims. A claim is made when work starts and deleted when
the item closes or is released. Its reflog message records the identity of the session that
made it, which is what liveness reads.

A claim that outlives its session, through a crash, a killed terminal or an archived remote
session, would block its item for good. A process id cannot always tell: under some supervised
harnesses every worktree lock names the same long-lived supervisor, which always reads as
alive. Liveness reads two signals for each session instead, both reliable on a single local
filesystem.

- **The session's id**, stamped into the claim's reflog when the claim is made, from a value
  the harness sets for each session. A claim made without one carries no stamp.
- **A per-session heartbeat.** This signal belongs to the harness: the last write to the
  harness's per-session transcript, which the harness rewrites on every message and tool
  result, or the harness's own session registry. A project on another harness supplies
  whatever per-session record it keeps, or falls back to claim absence alone and a manual
  clear.

From those, the verdict is one of three:

- **unknown**: the claim has no session stamp, and a person resolves it.
- **dead**: the stamp is present and the heartbeat is gone, or older than a generous
  threshold. 90 minutes is a sound default, long enough for a wait on human input or a
  dispatch of several agents.
- **live**: the stamp is present and the heartbeat is within the threshold.

Claim absence, not process liveness, is the main signal that work was abandoned. The probe is
the recovery path for a claim that was never released because its session died first.

### Why it holds

Git's create-only update is a compare-and-swap the object store already provides, so the
exclusivity needs no new machinery. Keeping the owner out of the item file means two sessions
never race on one file to say who owns it. And a heartbeat read from a record the harness
already keeps is one no session has to remember to write.

### What it gives up

A claim is local to its host, so two hosts do not see each other's claims, and their people
have to say what they are working on. The exclusivity holds only across worktrees that share
one object store. The liveness verdict rests on a record the harness owns, so a change to the
harness can silently change what "live" means, and the threshold trades a slow reclaim against
reclaiming a session that was only waiting.

### When it does not apply

The claim model assumes git's create-only ref update on a local filesystem. A different
version-control system, or git reached over a network backend, has to supply its own atomic
primitive, verified before it is trusted, as [when this fits](../start/fit.md) says. A
project where only one session ever runs at a time has no race to settle.

## The dependency graph and eligibility

Three relations carry three meanings.

- **Requires**: a hard dependency. An item is not eligible until every item it requires is
  terminal. This is the one ordering relation.
- **Conflicts with**: mutual exclusion. An item is blocked while any item it conflicts with
  is claimed, for two items that touch the same volatile surface.
- **Informs**: a soft link with no effect on its own. Not even a parent reads it: an epic
  finds its children by each child's own pointer to it, never by this list.

The soft link carries no direction, though the opposite reading is the natural one. Over 211
soft links in one mature backlog, 17 ran from parent to child, 21 from child to parent and 173
(82%) neither way, with 12 pairs pointing at each other. A sweep that assumed a direction found
21 "inversions" to fix, and every one was false. So when a child is split off an epic, two
edges carry two facts: the child names its epic, and any order between items that have to
land in sequence goes in a requires edge. The link never stands in for the order.

The validator keeps the graph whole. It refuses a required id that exists nowhere, a cycle
among requires edges (a depth-first walk finds one), and a duplicate id, two files claiming
one id or a live id colliding with a closed one, which is what a race between two sessions
minting ids produces.

Eligibility is one pure function, called by the picker and the listing alike, so "eligible"
means one thing across the project. An item is eligible when it is at ready, is not claimed,
has every requirement terminal, has no conflicting peer claimed, is not an epic, and is not
already in progress on another branch. The picker sorts the eligible items by priority bucket,
highest first, with a fixed tie-break inside a bucket.

An item that exists to organize other items is a parent. The two kinds of parent differ in
where they live, whether they are ever worked and how they close, so the kind is a typed
field, not a convention. A single yes-or-no flag, which this chapter once carried, merged the
two behaviors and mishandled one of them.

- **Epic.** Each child names it. It lives in the live backlog at any open stage, and it is
  never claimed or handed out: its work is its children. Once every child is terminal, the
  validator says it is ready to close. An epic that delivered something closes as done only
  through its close check, which re-reads its intent against its roster of children and says
  whether anything it named went unowned. One that delivered nothing is retired instead, as
  deferred or decided, with no close check.
- **Record.** A parent that is a record and not work, such as an incident with follow-ups. It
  goes into the terminal archive when it is created, while its children stay live, and a
  record in the live backlog is a validation error.

The kind names here are illustrative: an implementation may store an epic under another name,
and [`implementations.md`](../implementations.md) says what hidwid-tools stores. A third kind,
a planning epic that sat at designing and wrote a rollout plan, is retired; that planning is
now an ordinary child of the epic. The picker and the claim refuse an epic at every stage, and
the validator refuses a record in the live backlog. A typed kind is what lets those refusals
be checks instead of conventions someone forgets.

### Why it holds

Naming one relation as the only ordering channel stops a reader from inferring an order from
a link that was never meant to carry one. One eligibility function means the picker and the
listing cannot disagree about what is workable. And a typed parent kind lets the one consumer
that must never be surprised, the picker, refuse a parent by rule.

### What it gives up

Every ordering edge is added by hand, since a soft link implies none, and splitting an item
does not rewire the items that already required it. The validator's whole-graph walks cost
time on a large backlog, which is why the invariant suite below keeps them out of its fast
tier.

### When it does not apply

A backlog with no parallel work and no items that have to land in order needs only a list,
and a project with no parent items has no kind to type.

## Decomposition before ready

The step from designing to ready refuses a spec that is too large to be one session of work.
The decomposition check reads the spec section and refuses it when:

- the section is missing;
- it has more than 4 top-level items;
- a top-level item or a sub-heading starts with a sequenced-pass word ("Pass 1", "Step 2",
  "Phase A", "first pass"), the sign of several sessions of work under one title. The scan
  reads only those positions, since a pass word in ordinary prose is mostly a citation of
  another procedure's numbering: measured over 187 specs before the scan was anchored, 5 of
  its 6 hits were such citations.

When the check refuses, the answer is to split the item into children, each its own claimable
unit; decomposition is the normal way out of designing, not an exception. A parent's children
are minted together, in one commit, each naming its parent, and an optional chain mode makes
each child require the one before it. Each child starts as a stub and is refined in its own
right before it can be marked ready. The step from triage to designing has a lighter check: an
item needs an intent section, so it cannot reach designing as a bare title.

The decomposition check is one of several conditions for ready. Marking an item ready also
needs a recorded review verdict, a declared scope and no open question for the human, among
others, and [work-item refinement](work-item-curation.md) lists them all.

An override field lets a wordy but single-session spec past the check, with a reason. It is
the human's exit, not a refiner's: it skips the review checks at the same time, so a refiner
splits the item instead.

One class of item hides its size from this check. A coverage-add item applies an instrument
to an area for the first time: a lint rule newly pointed at a directory, a stricter compiler
setting on a loose module, a test suite over a service that had none, an accessibility audit
on a surface never audited. Its real cost is the area's latent debt, unknown until the
instrument first runs over the whole of it. Two rules make that cost visible before the item
is handed out.

- **Enumerate before ready.** Run the whole instrument over the whole area once, paste its
  violations into the spec as a checklist, and record the instrument's own total beside the
  list, so a reader can check that the list sums to it. A hand-picked subset can look complete
  and still mis-size the work: one enumeration that measured the logic files and silently
  skipped the interface layer reported a fraction of the real count, consistent with itself
  and wrong overall. A rule enforced globally cannot be switched on until it is at zero
  everywhere, so a partial count sizes the wrong program of work.
- **Split the point fix from the sweep.** Fixing one instance costs what the spec says;
  bringing the whole area clean and adding the check costs the latent debt. A title written
  for the first that silently bundles the second hides the sweep's cost, so one designing
  item that holds both is split before ready.

### Why it holds

An item too large for one session, with nothing to check it, is found at the worst moment:
after a branch exists. The check is mechanical, so it holds without anyone remembering it, and
its refusal points at the one fix, a split. Enumerating a coverage-add item turns a surprise
during the session into a budgeted list.

### What it gives up

The check reads the spec's shape, not its content: a large item written as four dense items
passes, and a wordy single-session one is refused until it is split or excused. Each split
adds items to refine, every child going through refinement on its own. And enumerating a
coverage-add item costs a full run of the instrument before any work is planned.

### When it does not apply

A project where one person plans and builds each item in one sitting has no handoff for the
check to protect. A point fix whose cost the spec already shows is not a coverage-add item,
and needs no enumeration.

## Release on pause and adopt

Work that spans sessions needs a way to put an item down so that a fresh session, in another
worktree, can pick it up without the first one's local state.

- **Pause** drops the claim ref and keeps the item in progress. The branch, not the worktree,
  carries the work, and with the claim gone the item reads as held by nobody, which is the
  right signal that it was put down.
- **Adopt**, from a fresh worktree, takes up a paused or dead-claimed item: it frees the
  branch from its old worktree, checks it out, and claims the item again. The liveness probe
  decides the case: a live claim is refused, and a dead one is cleared.

Before a pause, the item gets a handoff block in its body, under a resume section, in three
parts:

- **Done**: the work committed so far, with commit ids where they help.
- **Next**: the single next concrete action.
- **In flight**: open decisions, partial state and constraints.

The block is working state, not a contract, so its heading belongs in the set the close
strips. It stays short: a pointer back into durable state, the commits and the graph, not a
transcript. The validator notes a missing block on an in-progress item without refusing
anything, and the pause itself refuses an item with none, since the block is what marks an
item paused rather than abandoned.

### Why it holds

Everything a fresh session needs is in durable, shared places: the branch, the item and its
handoff block. Nothing depends on the old worktree surviving, so a closed window or a crashed
session costs nothing the commits did not already hold.

### What it gives up

Nothing checks that the handoff block is true or current, only that it exists. A paused item
stays in progress, so it is out of the picker until someone adopts it on purpose.

### When it does not apply

An item finished in one session never pauses, and needs no handoff block.

## Reading state, and the invariant suite

Two traps catch a reader of the backlog.

- **A raw text search over the item files finds phantom items.** A search for a stage
  matches every line that looks like the field: example blocks in a README, draft fragments,
  this chapter. The tool is the reader: it parses frontmatter and skips files that are not
  items. As a second defense, a README's schema example uses an id no real item can have.
- **In the project tree, a question about the whole project reads every branch.** The steps
  that change the current branch, such as claiming, marking ready, closing and releasing,
  read and write the working tree, which is right for them. The steps that answer what is
  known across the project, such as the picker, id minting and validation, read each local
  branch's committed state from the object store, because a sibling worktree's branch may
  carry work this checkout has never seen. On a shared board the stage is one shared fact,
  read from the board, and no branch can disagree with it.

One check step keeps the invariants, in tiers that share one rule set and differ in cost.

- **fast** skips the whole-graph and cross-branch walks and runs everything cheap: the
  schema, orphaned claim refs, the parent-kind rule, and the signal that an epic is ready to
  close. It is cheap enough to run on every commit.
- **full** adds the expensive walks, and is the tier the gate runs.
- **strict** treats warnings as errors too.

Beside errors and warnings sits a third class, the advisory, which every tier prints and which
never changes the exit code; a missing handoff block is one. Which check sits in which tier is
an implementation's cost decision, and the escalating shape is the pattern. The check never
stops at the first problem: it gathers every one and reports them together, so one run shows
the whole state.

### Why it holds

A parser that skips non-items does not mistake an example for a live item, and a read from
every branch sees work this checkout has not merged. A suite that reports everything at
once turns a repair into one pass, not one run per error.

### What it gives up

Every reader goes through the tool, so a bug in its parser misleads all of them at once.
Reading every branch costs time on a large repository, which is why the index is cached for
the life of one process and why the fast tier skips it.

### When it does not apply

On a shared board the cross-branch read is not needed, since the board holds the one stage. A
backlog small enough to read whole has little use for tiers.

## Ids are provenance, not identifiers

A work-item id is a handle for managing the work. It stays out of the code's own names: the
names of source files and test files, and the labels of the tests inside them. A reader learns
what a module or a test covers from its name, without translating an id back into what that
work was.

- **Names describe intent.** `retryBackoff.test.ts`, not `T7Retry.test.ts`; `describe('retry backoff', …)`, not a label that starts with an item's id.
- **One exception: a real sequence number.** A data migration's index, as in
  `migration65BackfillTimestamps.ts`, anchors a real position in an ordered list and is a fair
  part of its name. The part to drop is the item's id, not the structural number.
- **Ids are welcome as provenance**, in comments, commit messages and the terminal archive,
  where an id is a durable, searchable link to the reason.

### Why it holds

The tracker churns: ids are superseded, renamed and merged, so a codebase that embedded them
makes a reader look each one up before a name means anything. Names that describe intent read
on their own, and the ids that explain why stay one search away.

### What it gives up

The link from a file to the item that created it moves out of the name, into the commits and
comments, so finding it takes a search instead of a glance.

### When it does not apply

A project with no tracker ids has nothing to keep out of its names.

## What a project supplies

Everything project-specific in this chapter is one of the values below. A coding agent can
read a repository and propose them; [`start/overview.md`](../start/overview.md) has a prompt
for that.

| What a project supplies | What it is |
|---|---|
| The id prefixes | The set of id domains (features, infrastructure, content and so on) that minting and validation read. |
| Where items live | A shared board, or a backlog directory and a shipped directory in the project tree. |
| The base branch | The trunk sessions merge into (for example `main`), and the branch the trunk-leak check reads. |
| The spec and intent sections | The pair of section headings the stage checks read. |
| The decomposition words | The sequenced-pass words the decomposition check looks for at the start of a top-level item or a sub-heading. |
| The resume section | The heading of the handoff block. The validator notes its absence on an in-progress item; the pause refuses an item that lacks it. |
| The priority buckets | The few ordered values a priority may take, lowest first, and the one an item with no priority ranks at. |
| The session id source | The value the harness sets for each session, which the claim's reflog stamp and the liveness probe read. |
| The heartbeat source | The per-session record whose last write shows that a claim is live. It is tied to the harness, not a value to swap. |

The claim namespace, `refs/claims/<id>`, needs no change. Whether the rest live as constants
in the source or in one configuration object is an implementation choice, and one object pays
only when the values vary between deployments. The heartbeat source is the one value that is
not a simple swap: a project on a different harness supplies its own record, or falls back to
claim absence alone.

Every chapter's decisions, gathered in one place, are in [`adapting.md`](../adapting.md).

## Related

- [Work-item refinement](work-item-curation.md): the procedure that marks an item ready, and
  every condition it checks.
- [Session lifecycle](session-lifecycle.md): how a session picks, claims and closes an item.
- [Worktree workflow](worktree-git-workflow.md): the worktrees that share the object store
  the claim relies on.
- [Multi-agent coordination](multi-agent-coordination.md): requests between sessions, the
  route for board work from a host that is not the board's writer.
- [Promises versus mechanisms](../principles/promises-and-mechanisms.md): the grades this
  chapter gives its rules.
