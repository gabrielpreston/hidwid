# Parallel-worktree git workflow

> **In one line.** Let many worktrees on one repository sync from a shared trunk and land
> back on it without corrupting each other, using git, four operations and one lock.

**TL;DR**
- Each session works in its own worktree, on a branch named from its work item's id.
- Sync takes the trunk in as a merge commit, so every integration can be pointed at.
- One merge-lock lets one land run at a time; sync and the pre-check run before it.
- The land grades the exact commit with the checks the trunk declares, then fast-forwards
  the trunk to it or refuses.
- Reaping removes dead worktrees behind data-loss guards, and is the operator's job or
  a dedicated tool's.
- Automated merges skip the local commit hooks; the land's grading is out of their reach.

**Read this when** several worktrees share one `.git` and must not collide.
**Big ideas:** [concurrency without collision](../start/overview.md#2-concurrency-without-collision)
**Depends on:** [backlog system](backlog-system.md) (claims it keeps live)

---

Terms used here: the **trunk** is the shared branch sessions sync from and land back on; a
**worktree** is a working copy of the repository that shares its one git database; the
**gate** is the set of checks a change must pass to land, declared once and read from the
trunk; to **land** a change is to bring it onto the trunk under the merge-lock; the
**merge-lock** is the single-holder lock that lets one land run at a time; a **pre-check** is
a session's own early run of the gate before it lands, which can pass while the land fails and
does not replace the land; **reaping** is reclaiming what dead or finished sessions left behind;
the **operator** is the one human who owns the project.

This chapter covers how the branches of many concurrent sessions converge: the sync, the
lock and the land, and the reaping that cleans up after them. It is project-agnostic method
drawn from a working implementation. A project supplies its own values, such as its trunk,
its worktree directory and its bypass signal; the section *What a project supplies* near the
end collects them. What hidwid-tools, one implementation of this method, does for this chapter
is mapped in [`implementations.md`](../implementations.md).

The [backlog system](backlog-system.md) is the companion that owns who is working on what: the
claim, an exclusive-create git ref that a second session fails to create, the index across branches
and the picker. Where this chapter needs the claim, it points there.

## Why this shape

The setup is many worktrees checked out from one repository, each on its own branch, each a
separate session (a person or an agent) doing independent work. They share one git database
and one file system. Each pulls the trunk in from time to time, and each eventually lands its
branch. Three things go wrong once more than one is active.

1. **Divergence compounds.** A branch that never takes the trunk in drifts until its land is a
   field of conflicts. Sync, cheap enough to run at every boundary, keeps the drift small.
2. **Two sessions land at the same moment.** Each was green on its own branch. Together they
   collide on a shared append-only structure, such as a migration index, a changelog or a
   counter, that had no conflict until both landed. The merge-lock lets one land run at a time.
3. **Crashed sessions leave litter.** A dead session's worktree holds a branch, a lock and
   perhaps a running server, and nothing reclaims them. The next session trips over a stale
   lock or is handed work the dead one was holding. Reaping tells a live session from a dead
   one, cleans the dead and spares the live, without discarding unmerged work.

Four operations solve the three: sync, finalize, the merge-lock and reaping. Each is a plain
git step a person can run and read by hand. There is no server, no separate CI run and no merge
queue: the land does the grading. The workflow pays for itself once two or more sessions work
one repository in parallel and land on a shared trunk.

## A branch named from the item's id

A session's branch takes its identity from the work item's id, which never changes, and not
from its title, which can. The title may ride along for readability, but the id is the part
every tool keys on, so a re-titled item still resolves to one branch.

### Why it holds

A branch named from a title forks when the item is re-titled mid-flight: the same item now
has two branches, and no tool sees them as one. With two sessions on the item, that compounds
into duplicated work, a claim taken from under the first session, and a merge that overwrites
its work. So a rename step that would mint a second branch for an id that already has one
refuses, and points at adopting the existing branch instead; a branch checked out in another
worktree cannot be renamed onto in any case. The rest of this chapter is correct only if each
item maps to exactly one branch.

### What it gives up

A branch's name stops matching the item's title once the item is re-titled, so a reader
matches the two by the id.

### When it does not apply

A project whose items are never re-titled, or that names branches by id alone, meets no fork.

## Sync: take the trunk in as a merge commit

Sync merges the trunk into the session's branch, and always makes a merge commit, even when
git could fast-forward (`--no-ff`).

### Why it holds

Each sync is then a discrete commit that can be pointed at or reverted, never a fast-forward
folded silently into history. Serializing lands relies on that: every integration of the trunk
is a node of its own.

Sync runs in two phases, so a conflict has a clean resume point. The merge stops before it
commits. When git resolves everything, sync commits through finalize itself. When a conflict
remains, sync stops inside the merge and names three steps:

```
1. Fix the conflicts in the listed files.
2. git add <resolved-files>
3. run finalize
```

Sync refuses to start while a merge is already in progress, and reports that nothing needs
merging when the branch is current, so a half-finished state is not compounded. Because it is
one cheap step, a long-lived branch runs it at every natural boundary: before reading shared
state, and again before landing. Conflicts then surface a few files at a time.

### Sync re-asserts branch-local state a merge can overwrite

This applies only where work items live in the project tree. On a shared board an item's stage
is one shared fact that no merge carries, so there is nothing to re-assert.

With items in the tree, an item's in-progress stage lives only on its branch; the trunk
deliberately does not carry it (the backlog chapter's trunk-leak caveat). If the item was
edited on the trunk while the session worked, or a sibling's land carried a stale copy there,
then merging the trunk in can overwrite the branch's in-progress stage with the trunk's copy.
The session's active item then reads as none, though its claim is still live, and the stage has
to be restored by hand before the item can close. So sync re-asserts the stage once the merge
commit lands: for any item with a live claim on the branch, it sets the stage back to
in-progress if the merge knocked it off. A trunk-side step that pushes the other way, reverting
a leaked in-progress stage on the trunk to ready, works on the same field in the opposite
direction, and the two stay separate steps.

### What it gives up

History carries a merge commit for every sync, which makes it longer to read than a linear one.

### When it does not apply

A project that does not serialize its lands can drop the merge commit and rebase or
fast-forward instead. In a single linear worktree the habit is still cheap to keep.

## Finalize: the resume point after a conflict

Finalize is the second half of sync, callable on its own once a conflict is resolved by hand.

### Why it holds

It refuses when no merge is in progress, pointing back at sync, and refuses while any
conflicted entry remains, so a half-resolved tree is not committed by accident. It commits the
merge with git's default message and with the bypass signal set (see the last idea below).
Splitting it out of sync lets the clean path and the hand-resolved path end in one commit step,
so the two produce the same kind of commit.

### What it gives up

A conflicted sync ends in a separate step the session has to run, and until it does the merge
stays open and the next sync refuses to start.

### When it does not apply

Where syncs rarely conflict and conflicts are committed with git's own commit, the split adds
a step and saves little; refusing a half-resolved tree is still worth keeping.

## The merge-lock: one land at a time

A land has a window, in which the branch is graded and the trunk moves. The merge-lock lets one
session into that window at a time, across every worktree of the repository.

### Why it holds

Two sessions in the window at once race: the second either fails and retries, or the two
collide on a shared structure, as above.

The window is split in two. Before taking the lock, the session syncs the trunk in and runs the
gate as a pre-check, and, in a project that runs on more than one platform, the tests of the
parts a change touches run on the second platform before each land.
Under the lock, the land grades the exact commit, fast-forwards the trunk or refuses, and
publishes the trunk to the shared remote. Then the session releases the lock, after a refusal
too. If the trunk moved, the session releases the lock, syncs again and lands again.

The lock's reach is one repository's worktrees on one machine. Several hosts each hold their
own lock, and meet at the shared remote: the push of the trunk is fast-forward only, so a remote
another host moved refuses it. The trunk has then landed locally and is not yet published; the
branch merges the remote's trunk in and lands again, and that push fast-forwards.

Three ideas hold the lock together.

- **Keyed on the worktree.** The holder is the worktree that took the lock, and the branch in
  its record is a label for people. Release refuses a lock another worktree holds, so a command
  run from the wrong checkout does not unlock another session's land. Reading and writing the
  lock's record is itself atomic, so of two sessions taking the lock at the same moment, one
  wins.
- **Stale by a timeout, a dead holder or a vanished worktree.** A lock may be taken over only
  when its holder's worktree has vanished, when the liveness check calls its holder dead, or when
  it is older than the stale timeout (60 minutes by default), sized generously over the longest
  land. The timeout is the recovery from a crashed holder the liveness check cannot see. Taking
  over on the timeout prints a warning naming the holder and its age, because if that session is
  still landing, the takeover is a bug and has to be seen. A dead holder gets a plain notice, and
  the case of a vanished worktree is silent.
- **An unreadable time does not age a lock.** A missing or unparseable time on the lock never
  makes a lock stale by age. Taking over on a parse error would bring back the race the lock
  exists to prevent.

The obvious liveness test for a holder, whether its claim ref still points at its branch's
head, was wrong, and was a real bug. In the companion backlog a claim ref points at the commit
before the claim, which stops being the head once the session commits, and the close deletes
the claim during the land. A lock that judged its holder by that test judged every holder stale
for its whole session, which made the lock decorative exactly when it was needed. Keying on the
worktree with a wall-clock timeout replaced it. The claim and the lock stay separate: the claim
says who owns an item across its whole life, and the lock says who is inside the land window
now.

### What it gives up

Lands queue: a slow land holds every other session at the lock. A takeover on a timeout can let
a second holder in while a slow first one still runs, which is why that takeover is loud.

### When it does not apply

The lock does not reach across machines or a network file system, so hosts that share a trunk
meet at the remote's fast-forward push, as above. A repository where one session runs at a
time has no window to serialize.

## The land: fast-forward only, graded from the trunk

Sync takes the trunk in with a merge commit; the land goes the other way, fast-forward only
(`--ff-only`), and the land grades from the trunk, not from the session.

### Why it holds

The asymmetry has one reason, the gate. A gate's verdict describes the tree it ran against. If
the trunk moved while the gate ran, because a parallel session landed, an ordinary merge makes a
merge commit, and the trunk then holds a combination no gate graded: both parents were green,
and their combination was never tested. Measured on one project, 5 of 522 lands were in exactly
that state. Under a fast-forward-only land the trunk either moves to the exact commit the gate
graded, or the land is refused with the trunk unchanged. That is a mechanism: git refuses a
merge that is not a fast-forward. A stale trunk costs a refused land, not an ungated one, and
the recovery is mechanical: release the lock, sync, take the lock again, land again.

The land does not trust the session's run. It checks out the exact commit in a checkout of its
own and runs the checks the trunk declares, at the tools release the trunk pins, so the verdict
comes from neither the session's checkout nor a check list the branch chose; this is
[the gate is the product](../principles/gate-is-the-product.md)'s "a branch never grades
itself". The branch's own check code still runs, so a reviewer reads edits to it. The session's
pre-check is an early run that can pass while the land fails, and it does not replace the land.

The fast-forward rule takes no bypass. Every legitimate case already fast-forwards: a reconcile
that keeps one side (`-s ours`), or a merge resolved by hand out of band, already makes the trunk an
ancestor of the branch. A bypass could admit only the one case the rule exists to refuse.

The claim is scoped as it stands. Fast-forward only guarantees that a land either fast-forwards
or does not happen. It does not guarantee the trunk was fresh when the gate started, and holding
the lock does not freeze the trunk: a lock taken over on a timeout, and any writer that goes
around the land, both remain possible. A cheap ancestry check before the gate saves a long gate
run on a trunk already known to be stale. It saves time and enforces nothing.

### What it gives up

A stale trunk costs a sync and a second land, and on a busy trunk a session can be refused more
than once in a row.

### When it does not apply

A project that lands through a forge, with branch protection that requires the check on a branch
up to date with the trunk, gets the same property another way. The fast-forward rule is for a
land run from the session's own machine.

## Reaping: reclaim dead worktrees without losing work

Crashed and finished sessions leave worktrees, locks and branches behind. Reaping removes them,
behind data-loss guards, and it is the operator's job or a dedicated tool's.

### Why it holds

By default reaping prints what it would do, and it leaves the current worktree and the main
checkout alone. Its passes, by purpose:

- **Drop registry entries** for worktrees that no longer exist.
- **Remove orphan directories** under the worktree directory that git no longer tracks.
- **Unlock locks whose process is dead**, where locks carry each session's own process id (see
  the caveat below).
- **Stop stray processes** a session started, such as a dev server, through a hook a project
  supplies or omits.
- **Flag stranded worktrees**, unmerged work with no live owner. They are flagged and not
  removed: discarding unmerged commits needs a human's intent.
- **Remove finished worktrees**, behind the guards below.
- **Delete merged branches**, those the trunk already contains, skipping the current branch and
  any branch a live worktree holds.

From an agent session, a guard that reads the command's text refuses the bulk sweep: pruning the
worktree registry, a forced removal and an unlock. That guard is a tripwire, as
[promises versus mechanisms](../principles/promises-and-mechanisms.md) grades it, and catches
the literal and accidental case. A plain removal of a clean, unlocked, finished worktree stays
open to a session, because git applies its own two brakes: it refuses to remove a dirty worktree
or a locked one. It still deletes the worktree's ignored files.

### Liveness is supplied by the project

Whether a worktree is alive is the one part of reaping that is not generic. A project supplies a
liveness check that answers live or dead for a branch's owner. A worktree is kept when its owner
is live, or when it was created within a grace window (15 minutes by default) that covers a new
session that has not claimed yet. One implementation maps a branch to its item, the item's claim
to the owning session, and the session to whether its transcript is still being written; another
harness needs its own signal. The check clears a dead owner's stale claim as a side effect,
when reaping is applied and not on a dry run, and clearing the claim does not by itself remove
the worktree, which stays behind the guards.

Some harnesses lock every worktree to one long-lived supervisor process instead of to each
session's own. There a process test cannot tell a dead session from a live one, because the
process is always alive, so the unlock pass is decorative and the liveness check reads a signal
outside the lock: a claim, a session registry or a heartbeat file. Where locks carry each
session's own process id, a process check is enough.

### The data-loss guards

A worktree is removed only when all four hold. Reaping checks each before it removes anything.

- **No commits ahead of the trunk.** Unmerged work is not discarded.
- **A clean tree.** Uncommitted work is not discarded.
- **It does not hold the merge-lock.** A long close lands on the trunk, which empties its
  commits ahead, before it publishes and releases the lock; without this guard reaping could
  take a worktree mid-close. The lock is the authoritative sign that a land is under way.
- **Not live, and past the grace window,** by the liveness check above.

### What it gives up

A session leaves the bulk sweep to the operator or the dedicated tool, so litter waits for them,
and stranded worktrees stay until a human decides.

### When it does not apply

A single session that removes its own finished worktree with a plain removal needs no reaper;
the data-loss guards are still worth checking by hand.

## The stash stack is shared

The data-loss guards protect a worktree's commits and its tree. A third place work hides is out
of their reach: `refs/stash` lives in the repository's common database, so every worktree on
one `.git` pushes onto and pops off the same stack. So in a shared `.git`, a session pops,
applies or drops a stash entry by naming it.

### Why it holds

Work parked with a stash in one worktree is parked where an agent in another finds it at
`stash@{0}`. git adds an asymmetry: a stash on a clean tree saves nothing and exits zero, while
`git stash pop` is unconditional. So the common idiom

```sh
git stash && <do work> ; git stash pop
```

reaches for a stranger's entry exactly when its author assumed there was nothing to restore.
This happened: an agent ran it in a worktree with a clean tree and popped another work item's
parked recovery work, twelve conflicted files. The conflict is the only reason the entry
survived. A clean apply exits zero, prints `Dropped refs/stash@{0}`, and the work is gone, with
no commit and no branch reflog to recover it from.

In order of preference:

1. **Commit to the session's own branch.** A branch ref belongs to one session; the stash stack
   belongs to all of them.
2. **Per-file diffs**, or a capture with git's low-level commit command against a temporary
   index: a real object whose hash the session holds, touching no shared ref.
3. **A stash, if one is unavoidable,** pushed when the status is not empty, and popped or applied
   by an explicitly captured entry, not the bare top of the stack.

No stash variant is a safe substitute: creating a stash without storing it drops untracked
files, and storing one writes the shared ref and races every sibling.

The lesson was first written as prose, and the incident above was its recurrence. A harness that
can intercept tool calls denies the bare form at that boundary, with naming the entry as the way
out, which makes the caller read the stash list.

### What it gives up

Parking work takes a commit or a diff file instead of one command. A deny on the bare form reads
the command's text alone, so it is a tripwire, and the rule stays a promise each session keeps
beyond it.

### When it does not apply

A repository with one worktree and one session has one user of the stack, and the hazard is that
user's own.

## The bypass for automated merges

Automated merge commits skip the local commit hooks, through a bypass signal that the automated
git steps set and a person's commits do not. The land's own grading is out of the signal's reach.

### Why it holds

A repository with local commit hooks (lint, typecheck, message format) meets a conflict: the
merge commits that finalize and the automated close make should not re-run those hooks. The
merged content was checked on the branches being merged, and those flows run beneath the
interactive hooks. So the hooks exit early when the bypass signal is set, and only the automated
steps set it: finalize's commit, the backlog's own lifecycle commits and the close's land. A
person's own commit or push does not set it, so manual work runs the full hooks. The signal is an
environment variable rather than a test for an interactive terminal, because tooling commits are
non-interactive too, and a terminal test would skip their hooks as well.

The land's own grading is the backstop: it runs the checks the trunk declares on the exact commit
being landed, and the signal does not reach it. That holds against a careless agent. A session's
credential can still push the trunk directly, past the land, a gap
[promises versus mechanisms](../principles/promises-and-mechanisms.md#the-worked-example-the-land-review)
states openly. The signal relaxes only the local commit hooks, for merges already checked.

### What it gives up

A merge commit made by the automated steps is not re-checked by the local hooks; whatever they
would catch on the merge result alone waits for the land's grading.

### When it does not apply

A repository with no local commit hooks has nothing to bypass.

## What a project supplies

Every project-specific value in this chapter, in one place. Most are single constants; one is a
check the project supplies and one an optional hook.
[`start/overview.md`](../start/overview.md)'s worked example already supplies a trunk (`main`);
the rest, such as where the lock lives and the liveness check, go to the same agent pass its
prompt describes.

| What a project supplies | What it is, and how to choose it |
|---|---|
| The trunk | The integration branch sessions sync from and land on (e.g. `main`). |
| The four operations | Its names for sync, finalize, the merge-lock and reaping. |
| Where the lock lives | A place every worktree of the repository sees, such as a directory inside the shared git database. |
| The worktree directory | The directory the worktrees live under, which reaping reads. |
| The bypass signal | The environment variable that tells the commit hooks to skip themselves. |
| The stale timeout | The age at which a held merge-lock may be taken over (60 minutes by default); size it over the longest land. |
| The liveness timeout | Separate from the stale timeout: how stale a session's heartbeat may be before the liveness check calls its owner dead. The backlog chapter states its default. |
| The grace window | How long reaping spares a new worktree that has not claimed yet (15 minutes by default). |
| The liveness check | Is this branch's owner live? It answers live or dead. |
| The process-stop hook | Optional: a hook that stops a session's stray processes, such as a dev server. |

The claim model, how a claim is taken as an exclusive-create git ref and how the liveness check
finds an owner, is the [backlog system](backlog-system.md)'s; this chapter consumes it through
the liveness check. Every chapter's decisions, gathered in one place, are in
[`adapting.md`](../adapting.md).

## Related

- [Backlog system](backlog-system.md): the claim, which this chapter's lock and reaping read.
- [Session lifecycle](session-lifecycle.md): the same close told as a sequence, from the
  pre-check to the land.
- [The gate is the product](../principles/gate-is-the-product.md): why a branch never grades
  itself.
- [Promises versus mechanisms](../principles/promises-and-mechanisms.md): the grades this
  chapter gives its guards.
