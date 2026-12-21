# Review stances: the two ends of the funnel, and why the prompt decides which one runs

> **In one line.** A reviewer told to disprove and a reviewer told to cover find disjoint defects,
> so the stance is named before the reviewer is dispatched, the divergent one runs at the front of
> the funnel and the convergent one at the back, and concurring opinions stand in for neither.

**TL;DR**
- **Two stances, deliberately different:** divergent, or coverage, at design time (*what was not considered?*) and convergent, or disprove, at verdict time (*show that this is wrong*).
- **Asking a coverage pass for only the serious findings makes a capable model report less**, not less noise: recall falls. The pass asks for everything with a confidence and a severity, and a separate pass ranks.
- **Concurring opinions are not a refuter.** One critic told to disprove beats averaging agreement, and averaging is what a panel does by default.
- **The divergent pass is fresh, read-only and sized to the item**: a light item records that it declined it. A resident reviewer stops being able to see the thing it lives inside.
- **Every finding gets one disposition**, recorded on its work item.
- **Depth is not breadth**: several independent passes routinely share one unexamined axis, and each confirms the others on it.
- **A ceremony's own effectiveness metric is worthless when the pass's author is also the adopter who grades it**: the negative verdict is unreachable by construction.

**Read this when** a design, plan or diff is about to go in front of a reviewer, human or agent,
and what the reviewer is being asked to do is not yet decided.
**Big ideas:** [judgement stays human](../start/overview.md#1-judgement-stays-human-typing-goes-to-agents) · [defend the experience in review](../start/overview.md#7-defend-the-experience-in-review)
**Depends on:** [multi-agent coordination](multi-agent-coordination.md) (the lead that dispatches each reviewer) · [measurement discipline](measurement-discipline.md) (a reviewer's own claims are measurements, and inherit every trap there)

---

Terms used here: a **finding** is one issue a review reports; a **disposition** is what is done
about a finding, recorded on its work item; a **refuter** is a reviewer told to disprove a claim,
a plan or a diff; the **lead** is the seat, the agent session that dispatches the other agents,
reviewers included, and runs the lands; **mark ready** is the last step of refinement, which
moves a work item to the stage at which it may be built; a **callback** is a review round after
the first, on the fixes the first prompted.

Most review advice collapses into one instruction, *"look for problems"*, which reads as complete
and is not. There are two jobs, they want opposite prompts, and a reviewer given the wrong one
produces confident, well-formed output that misses the class of defect that was needed.

## Two stances, named before the reviewer is dispatched

Divergent review asks what is not here. It runs early, at design time, against a proposal that is
still cheap to change, and its output is a list, ranked later.

Convergent review asks whether this is wrong. It runs late, against a specific claim or plan that
is about to be locked, and its output is a verdict.

### Why it holds

The failure this prevents is subtle enough to survive several rounds of process improvement. A
project builds a serious review practice, stances all of it as disprove because that is what
"critical review" suggests, and never notices that nothing in the pipeline has been asked what was
not considered. A reviewer with a disprove stance will not volunteer that question, because it has
been handed a thing to attack, and attacking it is a full job.

### What it gives up

Two stances are two passes, each with its own prompt and its own agent run, where one generic
review would have cost one.

### When it does not apply

A change with no design left to explore, such as a rename, has nothing for a divergent pass to
find; the convergent pass alone covers it.

## Recall falls when the ask narrows

A natural instinct when a reviewer returns noise is to tighten the ask: *"only surface
high-severity findings"*. Measured against a capable model, this makes it report less overall,
including fewer of the high-severity findings it was asked for. The filter does not run after
generation; it runs during it, and it suppresses the exploratory behaviour that surfaced the
serious finding in the first place.

So a coverage pass is prompted for coverage: every issue seen, each with a confidence and a
severity. A separate pass then ranks, where ranking is the whole job and nothing is being
generated. Ranking does not happen at finding time.

### Why it holds

The effect is invisible without measuring it, because a tightened prompt returns a shorter,
cleaner-looking list that reads like an improvement.

### What it gives up

The finding pass returns a long list, and someone spends a second pass ranking it.

### When it does not apply

A convergent pass that returns a verdict, not a list, is not a coverage pass; its stance is
disprove, and the rule is about the finding stage of a coverage pass.

## Concurrence is not refutation

Three reviewers dispatched on one proposal will substantially agree. This feels like strong
evidence and is close to none: they share a prompt, a proposal and, if they are the same model, a
prior. Agreement between them measures the proposal's legibility, not its correctness.

One critic prompted to disprove beats averaging several concurring opinions: tokens spent on
review are better spent adversarially.

### Why it holds

Reviewers that share a prompt and a prior share their blind spots, so their agreement adds little
that one of them did not already say.

### What it gives up

An adversarial critic produces findings that are sometimes wrong, and each has to be answered
rather than averaged away.

### When it does not apply

Where the question has a mechanical answer, such as a test that fails or a check that refuses, the
mechanism is stronger than any reviewer, concurring or not.

## Several deep passes can share one blind axis

This is worse than concurrence, because it survives real independence. Several reviewers, run in
separate contexts with different briefs, still explore depth along the axes the proposal itself
makes salient, and none explores the axis the proposal never names. Observed repeatedly: a design
reviewed by several independent passes, each producing real findings, all of them on the same two
dimensions, with a third dimension untouched by anyone because the document never raised it.

### Why it holds

Independence buys independent errors, not breadth. Breadth comes from a pass whose brief is
breadth, which is the divergent stance, and is why it is a distinct step rather than one more
reviewer.

### What it gives up

A breadth pass is one more dispatch on top of the deep ones, and its findings are often less
concrete than theirs.

### When it does not apply

A proposal small enough that its axes can all be listed in the brief needs no separate breadth
pass: the brief names them.

## The divergent pass, as a procedure

Four properties, all needed at dispatch time. Getting any one wrong quietly turns the pass into an
ordinary review.

- **Trigger.** The mark-ready step, the moment a proposal has a concrete shape but is not yet
  locked. Earlier there is nothing to be blind about; later the findings are expensive. The pass
  is sized to the item: an item whose class carries risk gets it before it is marked ready, and a
  light item records on the item that the pass was declined by its class. Where it runs, it runs
  once per work item, and the record that it ran keeps a second session from running it again and
  reading the duplicate agreement as confirmation.
- **Stance.** Prompted for coverage, not disprove. Where every other reviewer in the process has a
  disprove stance, as in a mature process they will, this is the one exception, and inheriting the
  house prompt silently turns it into a redundant critic.
- **Model.** A tier not used for routine work. The front of the funnel is where a wrong call costs
  the most sessions, and it is a different skill from adjudication: there is a real case for a
  divergent model that differs from the convergent one, chosen for exploratory range rather than
  judgement.
- **Hygiene.** Read-only. A fresh dispatch per work item, never resident: a reviewer carried across
  items accumulates the project's assumptions, which are the exact thing it exists to see around.
  Any external tool it needs is allowed in advance, or it stalls silently behind a permission
  prompt nobody is watching.

### Why it holds

The divergent pass is the one step whose brief is breadth, and each property keeps it from
collapsing back into the convergent review the rest of the process already runs.

### What it gives up

A light item that declines the pass gets no breadth review at all, so an axis its brief never
named stays unexamined until something downstream trips on it.

### When it does not apply

A process with no mark-ready step has no moment between shaped and locked; the pass then runs
whenever a proposal first has a concrete shape.

## One disposition per finding

Every finding a review reports gets exactly one disposition, recorded on the work item where it
was found: absorbed (fixed by adding or changing text), cut (fixed by removing the text it hits),
accepted with a reason, or moved to an item of its own. A finding is absorbed only when it traces
to the item's brief or a human decision, and of two fixes the one that removes text is preferred.
It moves to an item of its own only when it blocks this item's intent and falls outside its
declared scope; how many rounds a finding earns is the question
[size the ceremony to the change](../principles/size-the-ceremony.md) answers. An item does not
land with a finding left open, a promise the lead keeps, and the per-finding record is what lets
findings produced and findings adopted be counted apart.

### Why it holds

Findings found and findings adopted are different numbers, and their ratio is the honest read on
whether a review earns its cost; a record per finding is what keeps the two apart.

### What it gives up

Every finding costs a line of bookkeeping, a trivial one included, and "accepted" can fill with
findings nobody wanted to fix.

### When it does not apply

A review outside any work item, such as a one-off research pass, has no item to record a
disposition on, and its findings stay in its own report.

## The convergent pass, and its one loophole

At the other end, a reviewer is handed a plan or a diff and told to disprove it. Its output is a
verdict, and the verdict is readable by something other than a human skimming: a single banded
line, appended rather than edited in place, so the audit trail survives a later amendment.

Two rules are violated despite being written down:

1. **Cross-context, or it does not count.** A reviewer that inherits the author's context is doing
   self-review through a second voice. It passes every structural check put on it (the block is
   present, the verdict is banded, the format validates) while providing none of the property those
   checks exist to certify. A "fork" or "inherit context" mode of dispatch, where a harness offers
   one, never satisfies a refuter mandate.
2. **The lead dispatches each reviewer.** No reviewer dispatches a sub-reviewer: a reviewer's
   definition gives it no tool to dispatch agents, and a nested-review obligation handed to a seat
   that cannot perform it produces silence, not a refusal.

After a second callback on one work item the rounds stop, and the shared premise goes to the
operator, as [size the ceremony to the change](../principles/size-the-ceremony.md) sets out.

The loophole is deliberate, and it is a disclosure, not an escape hatch. When the named form
cannot run (the tooling is absent, the cost is not justifiable, the question was already settled
with the human owner, or a mechanical refutation is simply stronger than any reviewer), the review
says so on the record: it names the form actually used and closes with a verdict line anyway. A
disclosed downgrade is compliant and needs no apology. A silent skip means the step did not
happen, even when the work looks finished.

Reaching for the downgrade before trying the default is its own failure. The disclosure is the
price of the discretion, and it is what keeps the rate honest.

### Why it holds

A verdict from a reviewer that shared the author's context certifies nothing the author did not
already believe, and a skip nobody recorded is indistinguishable from a review that passed.

### What it gives up

A fresh reviewer has to rebuild the context the author already had, which costs a full read of the
change and its brief on every pass.

### When it does not apply

A change whose correctness is settled by a mechanical refutation, such as a test that reverts the
fix and goes red, can close on that refutation, disclosed as the form used.

## A self-graded verdict cannot say no

Real tokens spent on review ceremony raise the question of which ceremonies earn them. That
instinct is right, and the obvious way to answer it is wrong in a way that transfers directly.

The obvious way: after each pass, the session records a verdict on whether the pass produced real
signal or noise. Cheap, honest-seeming, one line.

Measured over 112 consecutive emissions, the verdict came back "real" 112 times. Zero variance. The
field carried no prune signal at all, while still reading as evidence that the gate worked, the
worst combination, because it made a useless instrument look like a validated one.

The cause was structural, not dishonesty. The party grading the pass was the same party that had
just adopted its findings. Having adopted them, "noise" was not a verdict it could coherently
reach. The negative was unreachable by construction.

Two lessons transfer:

- **Every self-emitted metric is tested against this shape.** Where the emitter is also the actor
  whose work the metric grades, the question is what the negative value would feel like to emit. If
  the answer is "incoherent", the field is decorative, and it is deleted rather than left to
  accumulate a record of unanimous success.
- **Counts survive where verdicts do not.** Findings produced and findings adopted are both
  observable facts with real variance, and their ratio carries the signal the verdict was supposed
  to. Reviving a graded verdict needs an emitter who is neither the pass's author nor its adopter,
  which is a different party, not a better prompt.

### Why it holds

A grader that has already acted on the findings cannot call them noise without contradicting its
own act, so its verdict carries a single value.

### What it gives up

Counting findings instead of grading them says how much a pass produced and how much was adopted,
not whether what was adopted was right.

### When it does not apply

A verdict emitted by a party that neither ran the pass nor adopted its findings can carry a
negative, and the shape does not void it.

## The rationalizations these stances die to

Every rule above has been violated despite being written down. Each of these thoughts is a reason
to stop:

| The rationalization | The reality |
|---|---|
| "The reviewers concur, so that is consensus." | Concurrence measures legibility, not correctness. One critic told to disprove beats averaging agreement. |
| "Tightening the prompt will cut the noise." | Asking a coverage pass for only serious findings lowers total recall, serious findings included. A second pass ranks. |
| "The discovery pass can run after the design settles." | After the lock, its findings are expensive and get deferred. The pass fires while the proposal is still cheap, or it is theatre. |
| "The plan is sound; review can wait for the end." | A solo plan is a draft. Review only at the end lets an early wrong assumption compound through everything built on it. |
| "This is the existing approach, so it is probably fine." | The baseline is a starting point, not a verdict. The design, the plan and the process artifact are questioned, this table included. |
| "It came back green, so the coverage held." | Green is the cheapest path, not proof. Reviewers reach it by weakening assertions and hollowing coverage. The diff is refuted, not the pass count. |

A clean self-report, a concurring panel and a green suite are each no substitute for a reviewer
told to disprove. And a reviewer skipped silently means the step did not happen.

## What a project supplies

- **The divergent model and the convergent model**: the model tier reached for at each end. They
  need not be the same, and the divergent pass above makes the case for making them different.
- **The mark-ready step**: the point in the work-item lifecycle where a proposal stops being cheap
  to change.
- **The classes of item that get the divergent pass**, and the record a light item carries when it
  declines it.

Every chapter's decisions, gathered in one place, are in [`adapting.md`](../adapting.md).

## Related

- [Size the ceremony to the change](../principles/size-the-ceremony.md): how many rounds a review
  gets, and when they stop.
- [Promises versus mechanisms](../principles/promises-and-mechanisms.md): the land review as a
  promise.
- [Coordinating the agents a lead dispatches](multi-agent-coordination.md): the lead that
  dispatches each reviewer.
