# The session lifecycle: one front door in, one gate out

> **In one line.** Bound each unit of agent work so it is classified at entry and graded at
> exit, and attach the heavy ceremony only to the work that needs it.

**TL;DR**
- A front door classifies a session's intent before any ceremony runs; it can be a tool or a
  habit of the lead.
- An ordered ready-check passes before any code is written, and a claim refuses an item that
  is not ready.
- The gate is defined once. The session runs it at open and before the close as a pre-check;
  the land's run is the verdict that counts.
- A close is a ship or a pause; a pause drops the claim and keeps the branch.
- The land criterion is the gate alone: the trunk is staging, so a half-state that merely looks
  unfinished is no reason to hold a branch back.
- Every land gets a land review by an agent that did not write the change.
- The close order: the item is closed on the branch, then the session takes the lock, lands and
  releases it.

**Read this when** a session's start, handoff and end are being designed.
**Big ideas:** [front door in / gate out](../start/overview.md#3-one-front-door-in-one-gate-out) · [durable handoff](../start/overview.md#4-durable-re-derivable-handoff)
**Depends on:** [backlog system](backlog-system.md) · [worktree workflow](worktree-git-workflow.md)

---

Terms used here: a **session** is one person or agent doing one piece of work, from entry to
close; the **trunk** is the shared branch sessions sync from and land on; the **gate** is the
set of checks a change must pass to land, declared once and read from the trunk; to **land** a
change is to bring it onto the trunk under the **merge-lock**, the single-holder lock that lets
one land run at a time; a **pre-check** is a session's own early run of the gate, which can pass
while the land fails and does not replace the land; the **lead** is the agent session that
dispatches other agents and runs the lands; the **operator** is the one human who owns the
project and its design decisions.

This chapter covers a session in time: how it opens, what it proves before touching code, and
how it closes. It is project-agnostic method drawn from a working implementation. A project
supplies its own values, such as its gate, its branch-naming rule and its verbs; the section
*What a project supplies* near the end collects them. What hidwid-tools, one implementation of
this method, does for this chapter is mapped in [`implementations.md`](../implementations.md).

It assumes many sessions run against one repository at once, each in its own worktree, and it
leans on three companions. The [backlog system](backlog-system.md) owns who is working on what:
the claim and the picker. The [parallel-worktree git workflow](worktree-git-workflow.md) owns
how branches converge: sync, the merge-lock, reaping and the mechanics of the land.
[Coordinating a team of subagents](multi-agent-coordination.md) owns how a session that fans out
delegates its work.

## Why this shape

Left unstructured, a session has two failure modes, and both compound across a team.

1. **Ceremony taxes the wrong work.** The open ceremony a new feature needs (pick an item, claim
   it, branch, sync, run the baseline) is pure overhead for a one-off question or a grooming
   pass. When every session pays it, the cheap intents are taxed and people route around the
   ceremony, which is worse. A front door classifies the intent first and sends the heavy
   ceremony to the one intent that needs it.
2. **Sessions leave the trunk in an unknown state.** With no close, a session lands whatever it
   produced: half-checked, with a failing test it "didn't cause", with no record of what landed.
   The next session inherits the mess and cannot tell good state from bad. A single close, which
   checks first and lands as an explicit commitment, fixes it.

The two halves share one gate. At open the session runs it as a baseline, proving it inherited a
clean tree, so any failure it meets later is its own. Before the close it runs it again, as a
pre-check. The verdict that counts comes from the land, which grades the branch with the checks
the trunk declares. The workflow pays off once more than one session runs against one repository,
solo or in a team; for a throwaway script in a scratch repository it is overhead.

## The front door: classify, then route

A session's entry point is a router that reads its first intent and sends it to one of a few
flows, before any ceremony runs, so a question never waits behind claim and branch. The router
can be a tool or a habit of the lead. What matters is that the kind of work is decided before
any ceremony is charged.

A representative set of flows (a project's may differ in number, not in kind):

| First intent looks like… | Flow | Route to |
|---|---|---|
| silent / "next" / "continue", **and** held work exists | **resume** | re-attach to the in-flight item (below) |
| silent / "pick something up", no held work | **start** | the open ceremony |
| "groom / triage / research the backlog" | **meta-work** | the backlog's own ceremony, not the open ceremony |
| a question with no work intent | **one-off** | answer directly, with no ceremony |
| names a concrete change ("fix Z", "add W") | **ad-hoc** | branch now, file the work item once it proves real |
| spans flows or is vague | | **ask** the operator which, then route |

### Why it holds

Three rules make the router pay.

- **Infer when clear; ask only when ambiguous.** The router is a classifier, not an
  interrogation. A vague or spanning first message is the one case that earns a question.
- **The open ceremony is one leaf, not the entry point.** The full claim, branch and baseline
  ceremony serves the start of new work alone. Resume, meta-work, one-off and ad-hoc each have
  their own, lighter or different, entry. Making the heavy ceremony universal is the failure this
  part exists to retire.
- **A misroute escalates in place.** A message answered as a one-off that turns out to be the
  front of real work escalates to the ad-hoc or start ceremony at that moment. The
  no-code-before-ready law below is the backstop: a late escalation has leaked no unbranched
  code, because no code was written.

Two entries besides start still touch code.

- **Resume** re-attaches to multi-session work that was paused, not finished (see *Ship or
  pause*). Its read is read-only: it reports the item, its branch, the branch's worktree, its
  commits ahead of the trunk, and the durable handoff note, read from the branch, which is
  authoritative; the trunk's copy is stale by design. That holds where items live in the project
  tree; on a shared board the item has one copy, and the read takes the note from there. From a
  fresh context the session adopts the branch: frees it from its old worktree, checks it out
  here and takes the claim again, rather than returning to the old local state. The claim and the
  adopt step belong to the [backlog](backlog-system.md) and [worktree](worktree-git-workflow.md)
  companions.
- **Ad-hoc** is unplanned work named on the spot. It does not pull from the refined queue, and it
  is no excuse to skip the work item: the session branches first, and before the first commit,
  once the change clearly warrants landing, files its work item and runs the open ceremony's
  tail (claim, rename the branch, sync, baseline). Every landed change stays traceable to an
  item, and work that might evaporate is not filed too early.

### What it gives up

Every session pays a classification step, and a misrouted question pays the open ceremony late,
when it turns into work.

### When it does not apply

A project whose sessions all start the same kind of work has nothing to route.

## The open ceremony: no code before the ready-check

When the router lands on the start of new work, the session runs an ordered ceremony under one
law.

> **No code before the ready-check is stated.** The steps run in order, each completing before
> the next begins. A session writing implementation code before its ready-check is printed
> stops.

### Why it holds

The ready-check is where the session proves it is working on the right item, on a clean baseline,
without colliding with a parallel session. Code written before that proof is written blind.

The steps, abstracted:

1. **Get into an isolated workspace.** A session in the shared main checkout mints a worktree and
   continues there ([worktree companion](worktree-git-workflow.md)).
2. **Sync from the trunk** before picking work, so the picker reads current state and does not
   hand out an item already claimed.
3. **Orient, then pick and claim at once.** Read what parallel sessions are doing (context for the
   conflict risk in step 7), then pick the highest-priority eligible item and claim it in one
   step. A separate pick and claim leaves a race window. The session states the choice and does
   not ask for confirmation: priority order is almost never overridden. The claim refuses an item
   that is not at ready, so no build starts on an unrefined item; what ready requires is
   [work-item refinement](work-item-curation.md)'s to say.
4. **Name the branch by rule** from the claimed item, by a fixed item-to-branch rule, never
   spelled by hand and never left as the trunk's name. A branch's item is then recoverable from
   its name.
5. **Run the baseline:** the gate plus any cheap static checks. Whatever fails here is
   pre-existing, and seeing it transfers ownership (see the gate below): each failure is fixed
   inline, captured as a tracked item, or escalated. Carrying it forward unaddressed is not a
   response.
6. **Classify and declare the team.** Name the layers the work touches. If the work clears the
   bar for fanning out, name the subagents and their write scopes
   ([coordination companion](multi-agent-coordination.md)); otherwise declare "inline, single
   scope". The declaration is part of the ready-check.
7. **Confirm ready.** State, as one block: the branch and item title; the primary deliverable; the
   baseline status (clean, or each pre-existing failure with its response); the active parallel
   sessions; the conflict risk (files this session will touch, flagged against parallel
   sessions); the team declaration; and any unresolved design decision. An unresolved decision
   stops the session for a question. Otherwise it announces readiness and proceeds, and does not
   frame readiness as a question.

The ceremony is front-loaded on purpose: every expensive mistake (the wrong item, a dirty
baseline, colliding scope, an unresolved design) is cheaper to catch here than after code exists.

### What it gives up

A small change waits for the whole ready-check before its first line of code.

### When it does not apply

The ceremony serves the start of new work. Resume, meta-work, a one-off and ad-hoc work enter by
their own routes (above), and ad-hoc work runs the ceremony's tail before its first commit.

## The gate at both ends, and failure ownership

The gate is defined once and run at both ends of a session: as the baseline at open, and as the
pre-check, the first step of the close. A failure the session sees is the session's to resolve.

### Why it holds

- **One definition, two roles.** The suite is defined once, ordered fastest feedback first so a
  cheap failure stops the run before an expensive check starts. It is the baseline at open and the
  pre-check before the close. A standalone "run the gate" step is useful mid-session, but the
  authority is the same suite each time. The [engineering-discipline companion](engineering-discipline.md)
  defines what the gate checks and the standing invariants it defends.
- **The pre-check runs first at the close.** Every later step (the review, the record of what
  landed, the land) assumes a green tree, so the session checks before anything else.
- **The land's run is the verdict.** The session's pre-check is an early run that can pass while
  the land fails, and it does not replace the land: the land grades the exact commit with the
  checks the trunk declares, as the [worktree companion](worktree-git-workflow.md) sets out.
- **Ownership is transitive.** A failing check met anywhere (at the baseline, mid-session or at the
  close) is this session's to resolve, whoever caused it. There are three responses, one per
  failure: fix it; capture it as a tracked work item, with the failing assertion, the actual and
  expected values, and the commit where it was first seen; or escalate it to a human. The
  forbidden fourth is noting it in passing and moving on, which is how a red baseline reaches the
  trunk. What belongs in a unit test and what in an end-to-end check is the engineering
  companion's; this chapter fixes only that a seen failure is owned.

### What it gives up

The session runs the suite at open and again before the close, beside the land's own run, and it
inherits failures it did not cause.

### When it does not apply

A project whose full suite is too slow to run at open runs its cheap checks there and leaves the
full run to the pre-check and the land. The baseline then proves less, and a failure seen later is
harder to attribute.

## Ship or pause

A close is one of two shapes, chosen before the rest. Here *ship* means finish and land, as
opposed to pause.

- **Ship.** The item's work is done. The session runs the whole close (below). This is the default.
- **Pause.** Multi-session work that ended a sub-session and is not done: more phases are coming,
  or its commits must not reach the trunk yet. The pause is **release-on-pause**: refresh the
  durable handoff note, then drop the claim and keep the branch at its in-progress stage. The
  branch carries the work across sessions, and a pause leaves the trunk alone. It runs none of the
  ship's steps.

### Why it holds

The pause makes long work safe to interrupt. The absence of a claim, not a lock's liveness, is the
signal that nobody holds the item, so a fresh session can adopt it cleanly (resume, above). The
durable note is the contract, and anything uncommitted is lost on adopt, so the session commits
before it pauses.

### What it gives up

A paused branch's trunk keeps moving while nobody holds it, so the session that adopts it syncs
first and may meet conflicts.

### When it does not apply

Work that finishes inside one session does not pause.

## The land criterion is the gate

The question "is this finished enough to land?" has one answer, narrower than instinct suggests:
the gate passed. That is the whole criterion.

### Why it holds

The trunk is staging, not release: users see a separate branch, which a deliberate release step
advances. A half-state on the trunk that merely looks unfinished costs nothing, and holding a
branch back for it costs a great deal: the branch ages, its trunk drifts, and each day raises the
chance of a land heavy with conflicts. A change with no user-visible surface does not need one
bundled in; the surface is sliced as its own item, and the first half lands green. Coherence is
read at the release boundary, not at every land, so that every session does not pay for a property
only the release needs.

The one exception is a commit that is destructive on its own, not one that is merely incomplete.
That branch is held, and the durable handoff note says so, so the next session knows the hold is
deliberate rather than forgotten.

### What it gives up

Coherence waits for the release boundary, so the project needs a release step that reads it;
without one, nothing does.

### When it does not apply

Where users see the trunk itself, the trunk is the release, and coherence is read at every land.

## Follow-ups and findings

A follow-up becomes its own work item before the parent closes, or it is lost. A review finding
gets one disposition on its item, as [review stances](review-stances.md) sets out.

### Why it holds

The unit of tracked work is a work item, never a section in a body. A follow-ups heading is
provenance: it records what was noticed and why. Nothing scans it once the parent closes, because
the archive's collapse of the body removes exactly that kind of scaffolding. So a real follow-up
is filed as its own item, linked back and named by id in the bullet, before the parent closes;
after the close it is prose in an archive nobody queries.

The rule is cheap to back mechanically: the validator prints a non-blocking nudge on any
follow-up bullet that names no filed id. Non-blocking is right, because the bullet is often real
provenance for something already filed, and a hard refusal would teach people to stop writing the
section, which loses the provenance too.

### What it gives up

Each follow-up costs an item filed before the parent closes, including ones that turn out not to
matter.

### When it does not apply

A bullet that records provenance for an item already filed needs no new item; the nudge stays
silent once it names that item's id.

## The land review on every land

Every land passes the declared checks and then a review by an agent that did not write the change,
run in a fresh context and told to disprove the change against its spec. The verdict is recorded
on the work item, and the land message names the review that ran. The review is a promise, not a
mechanism: nothing records or checks that it happened, as
[promises versus mechanisms](../principles/promises-and-mechanisms.md) sets out. A change to the
gate, a guard or the land path gets the adversarial stance; any other change gets a pass sized to
what it is, as [size the ceremony to the change](../principles/size-the-ceremony.md) sets out.

### Why it holds

The declared checks see what they were written to see. A reader that did not write the change,
told to break it, can catch the rest: in one release, two defects passed the author's own checks
and the fresh reviewer caught them. A separate pass on how the code is
factored, sized to the diff, stays optional and advisory; if it changes the tree, the checks run
again.

### What it gives up

Each land costs one more agent run, a docs edit included, and a skipped review leaves no trace
beyond the land message's own word.

### When it does not apply

Where a human reads every diff before it merges, that read is the review; and the review never
stands in for the declared checks, which run whatever its verdict.

## The close order

On a ship, the close runs in one order, and the land is its last step.

1. **The pre-check.** Everything is committed, the trunk is synced in, and the gate runs (above).
   In a project that runs on more than one platform, the tests of the parts a change touches run
   on the second platform before each land.
2. **The land review** (above).
3. **Record what landed:** release notes for users if anything is user-visible (the project's
   rubric decides), and a one-line changelog entry regardless.
4. **Write down a lasting rule.** If the session learned a lasting rule, it is written down now,
   and a stale one is deleted when a new one is added, so the set of rules stays bounded. The
   instrumentation side of the close, such as cost capture and compaction checkpoints, is the
   [cost-hygiene companion](cost-hygiene.md)'s; this chapter notes only that those steps live
   here.
5. **Close the item on the branch.** The move to its terminal record, the collapse of its body
   and the deletion of its claim (the [backlog companion](backlog-system.md)) are committed on
   the branch first, so the trunk does not receive an item still in progress.
6. **Take the lock, land, release.** The land grades the branch with the checks the trunk
   declares, moves the trunk or refuses, and publishes the trunk itself. The session releases the
   lock after a refusal too. If the trunk moved, it releases the lock, syncs and lands again. The
   lock and the land's mechanics are the [worktree companion](worktree-git-workflow.md)'s.

### Why it holds

Closing the item before the lock keeps the trunk from ever holding an item in progress, and the
lock is held across the whole land, since a lock dropped mid-land brings back the race it exists
to prevent. The land publishes the trunk, and no session pushes it by hand, except to finish a
land that moved the trunk and failed to publish, with the operator's approval. A guard that reads
the command's text holds that rule, so it is a tripwire: a push that names no branch passes the
guard, and a session's credential can still push the trunk directly.

The land is the commitment. Before it, a failure is the previous session's problem; after it, the
failure is the trunk's, and every later session inherits it. That asymmetry is why the gate guards
the land in particular.

### What it gives up

The lock is held for the whole land, so a slow land makes every other session wait.

### When it does not apply

A repository where one session runs at a time needs no lock, but the order still holds: the item
is closed on the branch before the land.

## Auto-chaining, no longer practised

Auto-chaining is no longer practised; it served sessions started with no human attached, a
retired kind. This section records what it was.

A session at a phase boundary of a reviewed multi-phase plan paused itself, then fired a trigger
that started its successor in a fresh session. The successor cold-started from the committed work
and the handoff note, and never saw its predecessor's context. Four guardrails held the chain: the
gate had to pass before the trigger fired, since the successor built on a baseline it could not
inspect; a depth counter in the handoff note, decremented on each adopt, stopped the chain at zero;
a diff that crossed the plan's reviewed envelope (its shared type contract or top-level wiring)
stopped it for human review; and the successor adopted on the absence of a claim, the same signal
a manual resume uses. The phase identity lived in the handoff note, not in the trigger's prompt.
It applied only to a committed phase plan reviewed adversarially before execution began.

## What a project supplies

The first five rows, from the router flows to the branch-name rule, are ones a coding agent can
work out from a project's own front door, with the prompt in
[`start/overview.md`](../start/overview.md).

| What a project supplies | What it is, and how to choose it |
|---|---|
| The router flows | The set of entry intents and their routes (start / resume / meta-work / one-off / ad-hoc); at least the start and close pair. A tool or a habit of the lead. |
| The gate | The validation suite, fastest feedback first (e.g. lint → typecheck → test → backlog check); one definition at open, at the close and at the land. |
| Sync | How a worktree takes the trunk in before picking work and before the land (the worktree companion). |
| The next-and-claim verb | The operation that picks the highest eligible item and claims it in one step (the backlog companion). |
| The branch-name rule | The fixed rule that turns an item into a branch name. |
| The ready-check | The printed proof that comes before the first code: item, deliverable, baseline, conflict risk, team, open decisions (step 7 of the open ceremony). |
| The pause shape | How unfinished multi-session work is held; here, release-on-pause (drop the claim, keep the branch). |
| The handoff note | The durable, in-repository done / next / in-flight note for a paused item, such as the backlog companion's resume block. |
| The merge-lock | The mechanism for one land at a time onto the trunk (the worktree companion). |
| The quality-review module | Opt-in: an advisory factoring review after the gate, sized to the diff. |
| The instrumentation module | Opt-in: the close's instrumentation steps (cost capture, compaction checkpoints), owned by the [cost-hygiene companion](cost-hygiene.md). |

The two opt-in modules are separable: the lifecycle works without them, and a project with no cost
instrumentation or no factoring pass drops them cleanly. Every chapter's decisions, gathered in one
place, are in [`adapting.md`](../adapting.md).

## Related

- [Parallel-worktree git workflow](worktree-git-workflow.md): the same close told as mechanism,
  the lock and the fast-forward-only land.
- [Backlog system](backlog-system.md): the claim, the picker and the item's close.
- [Work-item refinement](work-item-curation.md): what ready requires.
- [Review stances](review-stances.md): what to ask the land reviewer, and one disposition per
  finding.
- [Promises versus mechanisms](../principles/promises-and-mechanisms.md): the grade of the land
  review and of the no-hand-push rule.
- [Size the ceremony to the change](../principles/size-the-ceremony.md): how big a review a change
  gets, and when to stop.
