# A day in the life: one slice, three depths

> **What this is.** [The overview](overview.md) names the parts one at a time; this page
> shows them working at once: a lead session and the lanes it dispatches on one disk, across
> a single slice of one afternoon on the setup the method came from. It follows the lanes as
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

One afternoon. A lead session, the agent that dispatches the others and runs the lands. The
operator, the one human, who owns the design decisions and is brought in for them, a
question here, a decision there. And the lanes the lead dispatches: each one agent on one
piece of work, in its own worktree under one `.git` and on its own branch, which hands its
work back to the lead when it is done. Shorter jobs, such as refining a work item or
reviewing a change, go to lanes of their own. One work item threads through the whole
slice: `T-7`, a small feature nobody has filed yet when the afternoon starts.

- **Lane A** is midway through `T-3`.
- **Lane B** and **Lane C** have just been dispatched, one agent to one item, each told to
  take the next ready item on the board as its own.
- **Lane D** does not exist yet. The lead dispatches it the next morning.

That is the cast. Watch `T-7`.

## First telling: the happy path

Lane A is deep in `T-3`. It notices something next to the work, clearly a job of its
own, files it as a one-line item, `T-7`, and keeps going. Within the hour the lead sends a
refining lane, which turns that line into an item ready to build: an intent, a spec, a
reviewer's attempt to disprove the spec, and the step that marks it ready. Lane B takes
`T-7`. It builds it in its own worktree, running the checks when it starts and again before
it finishes, then pushes its branch and hands it back. Before the branch lands, the lead
sends an agent that did not write it to read the diff and try to break it. Then the lead
lands it: the land grades the branch with the checks the trunk declares, and the trunk
moves: green, logged. The whole thing took one afternoon. No lane, and not the operator, had
to think about the other lanes working alongside.

That is the afternoon from the outside. Nothing snags. Five plain moments in that
paragraph each hide something: A files it and keeps going, the item is made ready, B takes
it, nobody thinks about the other lanes, and the branch lands clean. The next telling
reopens each one.

## Second telling: the near-disaster underneath

The same afternoon, with the other worktrees visible. Every place the first telling said
"just worked", something was holding it up.

A filed it and kept going. When A filed `T-7`, it went onto the shared board at once, on a
commit of its own: not bundled into A's feature work, and not waiting for `T-3` to finish.
(Where the items live in the project tree instead, the new item reaches the trunk on its own
small commit under the merge-lock, when the lock can be had within the session; otherwise it
rides the branch to its land.) That is why it could be refined and picked
up while A was still busy. Had the item ridden A's branch to the end, no other lane would
have seen it all afternoon, and the work would have lived only in A's context, gone if that
window died. The discovery survived because it was written down, not left in the
conversation.

The item was made ready before anyone built it. What A filed was a stub: a title and a
line. No lane could claim it in that state, because a claim refuses an item that has
not been marked ready. A refiner, a lane with that one job, gave it an intent and a
spec. A second agent, one that had not written the spec, tried to disprove it and found
one gap, which the refiner closed. Questions only the operator could answer would have gone
to the operator; this time there were none. Then the step that marks an item ready
re-checked every condition from the item as committed, and moved it to ready. B started
from a spec, not a guess.

B took it, but it won a race to do that. B and C reached for the next ready item at almost
the same instant, and both eyed `T-7`. Only one can own a thing. Claiming it is an
exclusive create: one lane's claim ref is written, and the other's create fails and it is
told the item is taken. The pick and the claim are one step, so B's pick of `T-7` was its
claim. C took the next eligible item, `T-8`, and had no conflict to handle. Neither lane,
nor the lead, saw a collision. The filesystem decided it. Before either began, each synced from the trunk and
ran its checks once, so both started from a green baseline.

Nobody thought about the other lanes, because the worktrees kept them apart. B's
edits, B's index and B's half-finished commits sat in a directory of its own, though all
of them shared one `.git`. C, working on `T-8` next door, kept to its own worktree, and B
to its. B committed as often as the work needed. Its checks ran when it started and again
before it finished, so a failure showed up early; what kept a half-broken commit off the
trunk was the land, not a check at every commit. When B was done it pushed its branch and
handed the land back to the lead, as a lane does: its work ended at its branch. The lead
learned how B had gone from the hand-back, not by watching B work.

The branch landed clean, but it was reviewed first, and the landing was serialized. Before
B's branch landed, an agent that had not written it read the diff against the spec and
tried to break it. That review is a promise, not a mechanism. `T-7` was closed on B's
branch, so the trunk would not receive an item still in progress. Within the same minute C
handed back `T-8`, its branch synced from the trunk and pre-checked before the lock. The lead landed one branch at a time: it
took the single lock, landed B's branch and released it. C's land came next and was
refused: the trunk had moved since C synced, and a land only fast-forwards. So the lock was
released, C's branch synced onto B's work, the lock was taken again, and C landed on top.
Each land graded its branch with the checks the trunk declares, not the ones the lane ran,
and moved the trunk only if they passed. Their writes to the shared records did not collide
either, for two reasons: the backlog is one file per item, so two new items are two new
files, and the lock let one land run at a time, so two appends to a shared log never landed
together. The operator saw two features land cleanly, and never learned how close they came.

The effortlessness was real. It was also earned. A claim only one lane can win, a
ready step every claim checks, an isolation boundary, a review by an agent that did not write
the change, and a lock on the one step that cannot be concurrent: each holds up one of the
five plain moments in the first telling.

## Third telling: the day a save is not enough

Those five, three mechanisms and two promises (the review, and each lane keeping to its own
worktree), catch the ordinary falls: the race, the collision, the half-broken commit. The third telling is two harder cases: one the machinery still catches, but not
for free, and one it cannot catch at all.

The window dies, and the save is not free. Partway through `T-7`, Lane B's session dies,
its context gone mid-task, with no clean exit and no hand-back.
The durable record reaches only as far as B's last commit, and as far as the last time B
committed its handoff note. The note has to be committed, not just typed, or it dies with
the window like everything else. So there is a real loss: whatever B did since its last
commit is gone, and a fresh lane pays to rebuild B's half-formed intent from a static note
instead of inheriting a live train of thought. What survives is the branch, every
committed step, and the committed note: what is done, what is next, what is in flight. The
next morning the lead dispatches Lane D on `T-7`. D starts cold, inherits nothing from B's
dead context, reads those records, pays the rebuild cost once, and adopts the work. It does
not resume B's machine state; there is nothing to resume.

Adoption has one thing to get right: telling a dead claim from a held one. A clean stop
drops its claim on the way out, so an absent claim means the work is free, and no probe is
needed. B got no such chance; it crashed with its claim still held. Treated as live, that
orphaned claim would freeze `T-7` for good, owned by a lane that no longer exists. So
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
workaround; it hands back what is wrong, and the lead takes it to the operator, the one
holder of the design decision. That has a cost: the lane may end with nothing landed, the
item sent back to be refined again, and the spend on the attempt written off. The same
posture holds when a test D did not write fails, which D owns rather than steps over, and
when a partial migration cannot be made safe, where the branch is paused and left unlanded
rather than forced onto the trunk to keep the afternoon looking clean. Failing safely buys a
green trunk and a true account for the next lane, and pays for them with the work that did
not land.

The first two tellings skip this layer. The method cannot. It does not claim that nothing
fails. It claims that when something fails, the failure is visible, the work is
recoverable, and the trunk stays trustworthy, and that a zero on the cost ledger or a
surfaced failing test is a signal to read, not something to round away.

## What each beat was holding up

The eight beats, in order, with the idea and chapter each realizes. Read top to bottom, the
table is a story-shaped index into the method: the same material the chapters define on
their own, in the order a real afternoon meets it.

| Beat | What runs | Idea it realizes | Chapter |
|---|---|---|---|
| Discovery | A new item goes onto the shared board at once (or, where items live in the project tree, onto the trunk on its own commit when the merge-lock can be had within the session, else with the branch), so live lanes see it and it survives the lane that found it | [durable handoff](overview.md#4-durable-re-derivable-handoff) · [concurrency](overview.md#2-concurrency-without-collision) | [backlog-system](../practice/backlog-system.md) · [session-lifecycle](../practice/session-lifecycle.md) |
| Refinement | A refining lane gives the stub an intent and a spec, an agent that did not write the spec tries to disprove it, and the item is marked ready; a claim refuses any item that is not at ready | [front door in](overview.md#3-one-front-door-in-one-gate-out) · [mechanical enforcement](overview.md#5-mechanical-enforcement-over-habit) | [work-item-curation](../practice/work-item-curation.md) · [review-stances](../practice/review-stances.md) |
| Entry | A lane takes a ready item, syncs from the trunk and runs its baseline checks; an exclusive-create claim settles a two-lane race | [front door in](overview.md#3-one-front-door-in-one-gate-out) · [concurrency](overview.md#2-concurrency-without-collision) | [session-lifecycle](../practice/session-lifecycle.md) · [backlog-system](../practice/backlog-system.md) |
| Work | An isolated worktree on one shared `.git`; commits as often as the work needs, with the checks run at the start and before the finish | [concurrency](overview.md#2-concurrency-without-collision) · [mechanical enforcement](overview.md#5-mechanical-enforcement-over-habit) | [worktree-git-workflow](../practice/worktree-git-workflow.md) · [engineering-discipline](../practice/engineering-discipline.md) |
| Window death | A lane vanishes mid-task; its branch and committed handoff note survive; a fresh lane adopts, on claim-absence, or after a liveness probe when a crash left the claim held | [durable handoff](overview.md#4-durable-re-derivable-handoff) | [session-lifecycle](../practice/session-lifecycle.md) · [backlog-system](../practice/backlog-system.md) · [worktree-git-workflow](../practice/worktree-git-workflow.md) |
| Hand-back | The lane pushes its branch and hands the land back; the lead learns how it went from the hand-back, not by watching | [observe, interrupt on signal](overview.md#9-observe-the-fleet-interrupt-on-signal) | [bounded-autonomy](../practice/bounded-autonomy.md) · [multi-agent-coordination](../practice/multi-agent-coordination.md) |
| Review | Before the land, an agent that did not write the change reads the diff and tries to disprove it; the item is closed on the branch | [gate out](overview.md#3-one-front-door-in-one-gate-out) | [review-stances](../practice/review-stances.md) · [session-lifecycle](../practice/session-lifecycle.md) |
| Land | The lead lands one branch at a time; one lock serializes the lands; each land grades its branch with the checks the trunk declares and moves the trunk only if they pass; the cost is logged and attributed | [concurrency](overview.md#2-concurrency-without-collision) · [gate out](overview.md#3-one-front-door-in-one-gate-out) · [bounded autonomy](overview.md#8-bounded-autonomy-under-a-constitutional-floor) · [measured cost](overview.md#6-measured-attributed-cost) | [worktree-git-workflow](../practice/worktree-git-workflow.md) · [bounded-autonomy](../practice/bounded-autonomy.md) · [cost-hygiene](../practice/cost-hygiene.md) |

Two ideas never appear as a beat: [judgement stays
human](overview.md#1-judgement-stays-human-typing-goes-to-agents) and [defend the
experience in review](overview.md#7-defend-the-experience-in-review). The operator carries
those, not the loop. They surface in the third telling, the moment D stops and hands back
the wrong plan, where the machinery hands the decision to the operator. What the operator
decides there is a ruling, written onto the item, so the lane that rethinks the plan, and
every lane after it, works from that decision instead of arguing it again.

---

That is one slice at three depths. The first telling is the day-to-day. The second and
third are what has to hold underneath for the first to stay effortless. A chapter reached
from [the map](overview.md#the-map) gives the static definition of something this page has
just shown running.
