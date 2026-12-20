# A day in the life: one slice, three depths

> **What this is.** [The overview](overview.md) names the parts one at a time; this page
> shows them working at once: several concurrent sessions on one disk, across a single
> slice of one afternoon on the setup the method came from. It follows the sessions as
> they catch each other, not any one person. Read the overview first for the names, and
> this page to watch them run.

> **How to read it.** One work item, start to finish, told three times. The first telling
> looks effortless. The second replays the same slice with the other worktrees visible,
> and shows why it only looked that way. The third runs the loop on a worse day, when the
> easy saves are not enough, and shows what failing safely costs. The first two change
> what is visible. The third changes what goes wrong.

This slice only happens inside the setup the method assumes. A setup not yet checked
against [When this fits, and when it doesn't](fit.md#when-this-fits-and-when-it-doesnt)
is worth checking first: the mechanisms below are tied to that shape.

## The cast

One afternoon. Four sessions, each in its own worktree under one `.git`, each nudged along
by the human in passing: a question here, a decision there. Short-lived agents come and go
beside them, each with one job, such as refining a work item or reviewing a change. One
work item threads through the whole slice: `T-7`, a small feature nobody has filed yet
when the afternoon starts.

- **Session A** is midway through `T-3`.
- **Session B** and **Session C** are each wrapping up, about to reach for the next ready
  item on the board.
- **Session D** does not exist yet. It starts cold the next morning.

That is the cast. Watch `T-7`.

## First telling: the happy path

Session A is deep in `T-3`. It notices something next to the work, clearly a job of its
own, files it as a one-line item, `T-7`, and keeps going. Within the hour a refining pass
turns that line into an item ready to build: an intent, a spec, a reviewer's attempt to
disprove the spec, and the step that marks it ready. Session B needs its next thing and
takes `T-7`. It builds it in its own worktree, running the checks when it starts and again
before it finishes. Before the branch lands, an agent that did not write it reads the diff
and tries to break it. Then the land grades the branch with the checks the trunk declares,
and the trunk moves: green, logged. The whole thing took one afternoon. No agent and no
human had to think about the other sessions working alongside.

That is the afternoon from the outside. Nothing snags. Five plain moments in that
paragraph each hide something: A files it and keeps going, the item is made ready, B takes
it, nobody thinks about the other sessions, and the branch lands clean. The next telling
reopens each one.

## Second telling: the near-disaster underneath

The same afternoon, with the other worktrees visible. Every place the first telling said
"just worked", something was holding it up.

A filed it and kept going. When A filed `T-7`, it went onto the shared board at once, on a
commit of its own: not bundled into A's feature work, and not waiting for `T-3` to finish.
(Where the items live in the project tree instead, the new item lands on the trunk right
away, on its own small commit.) That is why it could be refined and picked up while A was
still busy. Had the item ridden A's branch to the end, no other session would have seen it
all afternoon, and the work would have lived only in A's context, gone if that window
died. The discovery survived because it was written down, not left in the conversation.

The item was made ready before anyone built it. What A filed was a stub: a title and a
line. No session could claim it in that state, because a claim refuses an item that has
not been marked ready. A refiner, an agent with that one job, gave it an intent and a
spec. A second agent, one that had not written the spec, tried to disprove it and found
one gap, which the refiner closed. Questions only the human could answer would have gone
to the human; this time there were none. Then the step that marks an item ready re-checked
every condition from the item as committed, and moved it to ready. B started from a spec,
not a guess.

B took it, but it won a race to do that. B and C reached for the next ready item at almost
the same instant, and both eyed `T-7`. Only one can own a thing. Claiming it is an
exclusive create: one session's claim ref is written, and the other's create fails. The
pick and the claim are one step, so the operation that gave B `T-7` gave C the next
eligible item, `T-8`. C had no conflict to handle and no retry to run; the losing create
was resolved inside the verb and never surfaced. Neither agent, nor the human, saw a
collision. The filesystem decided it. Before either began, each synced from the trunk and
ran its checks once, so both started from a green baseline.

Nobody thought about the other sessions, because the worktrees kept them apart. B's
edits, B's index and B's half-finished commits sat in a directory no other session could
touch, though all four shared one `.git`. C, working on `T-8` next door, could not corrupt
B's tree, and B could not corrupt C's. B committed as often as the work needed. Its checks
ran when it started and again before it finished, so a failure showed up early; what kept
a half-broken commit off the trunk was the land, not a check at every commit.

The branch landed clean, but it was reviewed first, and the landing was serialized. Before
B's branch landed, an agent that had not written it read the diff against the spec and
tried to break it. That review is a promise, not a mechanism; nothing records that it ran
except the land's own message. B closed `T-7` on its branch, so the trunk would not
receive an item still in progress, and went to land. So, within the same minute, did C.
Two sessions arrived at the one step that cannot run in parallel. A single lock ordered
them: B took it, landed and released it. C, arriving second, found that the trunk had
moved, synced onto B's work and landed on top. Each land graded its branch with the checks
the trunk declares, not the ones the session ran, and moved the trunk only if they passed.
Their near-simultaneous writes to the shared records did not collide either, for two
reasons: the backlog is one file per item, so two new items are two new files, and the
shared ledgers are append-only, so concurrent appends merge instead of fighting. The human
saw two features land cleanly, and never learned how close they came.

The effortlessness was real. It was also earned. A claim only one session can win, a
ready step every claim checks, an isolation boundary, a review by an agent that did not write
the change, and a lock on the one step that cannot be concurrent: each holds up one of the
five plain moments in the first telling.

## Third telling: the day a save is not enough

Those mechanisms catch the ordinary falls: the race, the collision, the half-broken
commit. The third telling is two harder cases: one the machinery still catches, but not
for free, and one it cannot catch at all.

The window dies, and the save is not free. Partway through `T-7`, Session B's machine
sleeps, and when it wakes the session is gone, mid-task, with no clean exit. The durable
record reaches only as far as B's last commit, and as far as the last time B committed its
handoff note. The note has to be committed, not just typed, or it dies with the window
like everything else. So there is a real loss: whatever B did since its last commit is
gone, and a fresh session pays to rebuild B's half-formed intent from a static note
instead of inheriting a live train of thought. What survives is the branch, every
committed step, and the committed note: what is done, what is next, what is in flight. The
next morning Session D starts cold, inherits nothing from B's dead context, reads those
records, pays the rebuild cost once, and adopts the work. It does not resume B's machine
state; there is nothing to resume.

Adoption has one thing to get right: telling a dead claim from a held one. A clean stop
drops its claim on the way out, so an absent claim means the work is free, and no probe is
needed. B got no such chance; it crashed with its claim still held. Treated as live, that
orphaned claim would freeze `T-7` for good, owned by a session that no longer exists. So
for a crash, adoption runs a liveness probe: it reclaims a claim with no live session
behind it, and refuses one that is still held. Either way a signal decides it, not a
guess. The branch carried the work across the gap, but only as far as the last commit
reached.

The plan turns out to be wrong. As D works, it hits something the plan did not foresee:
an assumption the spec rests on cannot hold. This failure has no tidy catch. No lock or
probe repairs a wrong plan. The land review would read the diff against the same spec,
and the land would grade the branch with the checks the trunk declares, which test what
was built, not whether it was the right thing to build; pushing through would bury the
problem in landed code. So D stops. It does not push through or quietly invent a
workaround; it tells the human what is wrong and lets the one holder of judgement decide.
That has a cost: the session may end with nothing landed, the item sent back to be refined
again, and the spend on the attempt written off. The same posture holds when a test D did
not write fails, which D owns rather than steps over, and when a partial migration cannot
be made safe, where the branch is paused and left unlanded rather than forced onto the
trunk to keep the afternoon looking clean. Failing safely buys a green trunk and a true
account for the next session, and pays for them with the work that did not land.

The first two tellings skip this layer. The method cannot. It does not claim that nothing
fails. It claims that when something fails, the failure is visible, the work is
recoverable, and the trunk stays trustworthy, and that a zero on the cost ledger or a
surfaced failing test is a signal to read, not something to round away.

## What each beat was holding up

The seven beats, in order, with the idea and chapter each realizes. Read top to bottom, the
table is a story-shaped index into the method: the same material the chapters define on
their own, in the order a real afternoon meets it.

| Beat | What runs | Idea it realizes | Chapter |
|---|---|---|---|
| **Discovery** | A new item goes onto the shared board at once (or, where items live in the project tree, onto the trunk on its own commit), so live sessions see it and it survives the session that found it | [durable handoff](overview.md#4-durable-re-derivable-handoff) · [concurrency](overview.md#2-concurrency-without-collision) | [backlog-system](../practice/backlog-system-doctrine.md) · [session-lifecycle](../practice/session-lifecycle-doctrine.md) |
| **Refinement** | The stub gets an intent and a spec, an agent that did not write the spec tries to disprove it, and the item is marked ready; a claim refuses any item that is not at ready | [front door in](overview.md#3-one-front-door-in-one-gate-out) · [mechanical enforcement](overview.md#5-mechanical-enforcement-over-habit) | [work-item-curation](../practice/work-item-curation-doctrine.md) · [review-stances](../practice/review-stances-doctrine.md) |
| **Entry** | The session takes a ready item, syncs from the trunk and runs its baseline checks; an exclusive-create claim settles a two-session race | [front door in](overview.md#3-one-front-door-in-one-gate-out) · [concurrency](overview.md#2-concurrency-without-collision) | [session-lifecycle](../practice/session-lifecycle-doctrine.md) · [backlog-system](../practice/backlog-system-doctrine.md) |
| **Work** | An isolated worktree on one shared `.git`; commits as often as the work needs, with the checks run at the start and before the finish | [concurrency](overview.md#2-concurrency-without-collision) · [mechanical enforcement](overview.md#5-mechanical-enforcement-over-habit) | [worktree-git-workflow](../practice/worktree-git-workflow-doctrine.md) · [engineering-discipline](../practice/engineering-discipline-doctrine.md) |
| **Window death** | A session vanishes mid-task; its branch and committed handoff note survive; a fresh session adopts, on claim-absence, or after a liveness probe when a crash left the claim held | [durable handoff](overview.md#4-durable-re-derivable-handoff) | [session-lifecycle](../practice/session-lifecycle-doctrine.md) · [backlog-system](../practice/backlog-system-doctrine.md) · [worktree-git-workflow](../practice/worktree-git-workflow-doctrine.md) |
| **Review** | Before the land, an agent that did not write the change reads the diff and tries to disprove it; the item is closed on the branch | [gate out](overview.md#3-one-front-door-in-one-gate-out) | [review-stances](../practice/review-stances-doctrine.md) · [session-lifecycle](../practice/session-lifecycle-doctrine.md) |
| **Land** | Two sessions reach the land together; one lock serializes them; each land grades its branch with the checks the trunk declares and moves the trunk only if they pass; the cost is logged and attributed | [concurrency](overview.md#2-concurrency-without-collision) · [gate out](overview.md#3-one-front-door-in-one-gate-out) · [measured cost](overview.md#6-measured-attributed-cost) | [worktree-git-workflow](../practice/worktree-git-workflow-doctrine.md) · [cost-hygiene](../practice/cost-hygiene-doctrine.md) |

Two ideas never appear as a beat: [judgement stays
human](overview.md#1-judgement-stays-human-typing-goes-to-agents) and [defend the
experience in review](overview.md#7-defend-the-experience-in-review). The human carries
those, not the loop. They surface in the third telling, the moment D stops and flags the
wrong plan, where the machinery hands the decision back. What the human decides there is a
ruling, written onto the item, so the session that rethinks the plan, and every session
after it, works from that decision instead of arguing it again.

---

That is one slice at three depths. The first telling is the day-to-day. The second and
third are what has to hold underneath for the first to stay effortless. A chapter reached
from [the map](overview.md#the-map) gives the static definition of something this page has
just shown running.
