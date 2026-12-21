# Refining a work item: the procedure behind the mark-ready step, and why abstaining is a success

> **In one line.** The mark-ready step checks an item mechanically; refinement is the
> repeatable procedure that produces an item worth checking, in nine steps, each judgement step
> with an explicit exit, ending by submitting the item to that step instead of declaring it
> ready.

**TL;DR**
- **Mark ready through the mark-ready step.** It re-derives every condition and refuses anything short, and its refusal is the answer.
- **Derive, do not store.** The procedure adds no stage or marker of its own; everything it produces is ordinary committed state that a status command reads back.
- **Abstain toward the human.** Every judgement step has an exit, and on doubt the exit is the default.
- **Reviews in order.** A hazard-class item gets a coverage pass first, then a disprove pass that sees how each coverage finding was settled; a light item gets the disprove pass alone.
- **Attack four claim types by name**: set membership, capability, baseline and relational.
- **Run the census before writing the mechanism**, since the census can refute the mechanism, not merely resize the work.
- **A failure-case floor, where a project keeps one**, names a test for each property that has to refuse, and proves each test by reverting the fix.

**Read this when** a backlog holds a one-line idea, and the question is whether it is ready to
be worked, by whom and at what size.
**Big ideas:** [one front door in, one gate out](../start/overview.md#3-one-front-door-in-one-gate-out) · [mechanical enforcement over habit](../start/overview.md#5-mechanical-enforcement-over-habit)
**Depends on:** [backlog system](backlog-system.md) (the stage machine and the decomposition check this procedure feeds) · [review stances](review-stances.md) (the coverage and disprove passes of step 8)

Terms used here: **refinement**, also called curation, turns a one-line work item into one
ready to build; to **mark ready** is its last step, done by the **mark-ready step**, which
re-derives every readiness condition from the item as committed and then moves it to ready or
refuses; a **hold** is a claim on one item for the length of its refinement; a **coverage
pass** asks what a spec fails to consider, and a **disprove pass** tries to show it wrong, as
[review stances](review-stances.md) defines them; a **finding** is one issue a review reports;
the **operator** is the one human who owns the project.

A work item arrives as an intent: a sentence, written fast, by someone who understood the
problem at the time. Between that and a claimable unit of work sits a set of decisions nobody
writes down. Is it one thing? Does it duplicate an item already filed? What does it touch? Who
decides the parts the refiner cannot? Is it ready to be decided at all?

Left implicit, those decisions get made anyway, badly and inconsistently, usually by whoever
claims the item three weeks later and finds mid-session that it was two items wearing one
title. The cost lands at the worst moment, after a branch exists.

Refinement makes that set of decisions explicit and repeatable. It complements the
[decomposition check](backlog-system.md#decomposition-before-ready): the check is mechanical
and reads the output, and refinement is the procedure that produces an output worth reading.
A project can run the check without the procedure, and most do at first, which is how a board
fills with specs that pass every structural check and still cannot be worked.

A project supplies four things here: the spec section and the intent section, carried over
from the backlog chapter; the mark-ready step; and the hold that keeps two refiners off one
item.

## The procedure: nine steps, each judgement step with an exit

Three properties make the procedure hold where a checklist gets skipped.

- **It ends by submitting to a machine.** The last step is not the refiner declaring the item
  ready. It runs the mark-ready step, which re-derives readiness from committed state and
  refuses when any condition fails, so neither a refiner nor a tired person at the end of a
  long session can talk past it. The exits that skip checks, such as a forced move or the
  single-session override, are the human's; a refiner never uses them.
- **It stores nothing new.** Everything it produces (the spec, the review stanzas, the
  declared scope, the priority bucket) is ordinary committed state that already had a reader.
  No new stage, no new marker and no parallel bookkeeping can drift out of step with the
  board, so a command can audit the procedure months later without anyone reading prose.
- **It is allowed to stop.** Every judgement step has an exit to the human, and the next part
  of this chapter says why that exit is a success.

The steps:

1. **Hold the item and read its intent.** Take a hold on the one item, so that no second
   refiner works it at the same time. Is there a decision here, or a wish? Screen for
   duplicates, knowing what the screen matches: a search on title similarity has near-zero
   recall on duplicates that share a meaning but not the words, so a clean result is weak
   evidence, not a clearance. Exit: abstain if the intent is thin or its question is
   undecided.
2. **Research, scaled to the stakes.** The output is context for the spec, not a document.
3. **Draft the spec within the decomposition check's limit.** Name the smallest design that
   meets the ask beside its strongest alternative, as
   [size the ceremony to the change](../principles/size-the-ceremony.md) asks. A spec over the
   limit is not a drafting problem to compress: it is more than one item. Split it into a
   parent and children, each claimable on its own and each refined from its stub in turn.
   Decomposition is the normal exit, not the exception.
4. **Sort the open questions** into three bins: those the refiner can resolve, those that
   need a specialist, and those reserved to the operator. Record the last two structurally,
   in a field the board reads, not in prose. A question buried in a paragraph blocks nothing
   and gets lost; a recorded question blocks readiness until someone answers it.
5. **Declare what it touches**: the write scope, the affected surfaces and the kind of goal.
   The scope is an estimate of blast radius for concurrency safety, not a promise about the
   design. Exit: when a path cannot be named, or confidence in it is below medium, abstain
   rather than guess.
6. **Set the priority bucket.** A wrong bucket is cheap and gets re-ranked. An absent one is
   cheap too, since the item ranks at the default bucket. Choosing still beats defaulting, but
   no readiness check rests on the field being present: a check that refuses an unchosen item
   invites a value picked just to clear it.
7. **Write the failure-case floor**, in a project that keeps one (below).
8. **Review, by class.** A hazard-class item, one whose change touches a gate, a guard, a
   land path, a refusal, or anything that destroys data, gets a coverage pass first. Each of
   its findings is settled before the disprove pass runs, so the disprove pass sees how each
   one was settled; the two never run at the same time. A light item gets the disprove pass
   alone. The disprove pass runs in a fresh context, told to disprove the spec, and it also
   traces that the declared scope can deliver the spec: both halves of a split can read as
   buildable while the consumer still cannot reach the producer. Each finding gets one
   disposition on the item, as [review stances](review-stances.md) sets out. The closing
   verdict is appended to the last review stanza; the opening verdict is never edited in
   place, which would destroy the record. After a second review callback on the item, stop
   and take the question to the operator, as
   [size the ceremony to the change](../principles/size-the-ceremony.md) sets out.
9. **Mark it ready, then release the hold.** Run the mark-ready step. If it refuses, that is
   the answer: fix what it names, or abstain, rather than force it.

### Why it holds

Ending on a mechanical step means the procedure's last word is a check, not a claim. Storing
nothing new leaves no state that can disagree with the board. Running the two reviews in order
lets the disprove pass judge the spec as the coverage findings left it, not a version the
first pass has since changed.

### What it gives up

Each item costs a real fraction of a session before anyone builds it, and a hazard-class item
costs two review passes in sequence, one waiting on the other. The hold keeps a second refiner
off an item even when the first has stalled, until the hold is released.

### When it does not apply

Not on day one. The procedure earns its cost only when someone other than the author
eventually works the item, and when the board is large enough for a badly shaped item to hide
in. A five-item list that one person holds in mind needs none of it. The time to adopt it is
the first time its symptom shows: an item claimed and found, in its first twenty minutes, to be
two items, or to rest on a stale premise, or to wait on a question not yet put to the one person
who could answer it. That discovery is the cost the procedure moves earlier, to a moment when
it is cheap.

## Abstaining is a success

Each judgement step has three outcomes: proceed (the intent is adequate, the scope can be
resolved, and the verdict is at medium confidence or above), abstain on a thin intent, and
abstain on an uncertain scope.

Abstaining routes the item back to a person. It produces no spec, closes nothing, and from
outside looks exactly like not having done the work. It is still the correct output whenever
the alternative is to manufacture a design, and treating it as a failure is how the procedure
loses its value. An agent given a task always produces something, so the exit has to be named,
legitimate and plainly free of penalty, or it is never taken.

### Why it holds

The two costs are unequal. A refiner who abstains costs one grooming session with a person. A
refiner who proceeds past doubt costs a design that looks finished, passes every structural
check, and is found wrong only after someone has built on it.

### What it gives up

Abstaining hands work back to the operator, and an item can sit unrefined while it waits. A
refiner that abstains too readily turns refinement into a queue for the operator.

### When it does not apply

Where the intent is adequate and the scope resolves, abstaining is a missed step: the exit is
for doubt, not for difficulty.

## The four claim types a constructed spec gets wrong

When a spec is attacked, the refiner's own or another's, four shapes carry most of the
defects, and naming them gives an attack a faster start than a general instruction to be
critical.

| Claim type | The shape | What to check |
|---|---|---|
| **Set membership** | "the affected files are X, Y, Z" | Re-derive the set from the tool, not the prose. Does the pattern used match the real call sites by their structure? |
| **Capability** | "the harness can", "the gate will" | Probe it, with a known-positive control. An affirmative from a wrongly built probe looks the same as a real one. |
| **Baseline** | "this costs N now", "this covers M%" | Was N measured, or inherited? A number with no command behind it is a tell. |
| **Relational** | "A depends on B", "A supersedes B" | Run the dependency reader. Edge meanings are routinely asserted in the direction that feels right and recorded in the opposite one. |

### Why it holds

A general instruction to be critical leaves the reviewer to find the shape of the error as well
as the error. Each of the four types has a check that can be run, so naming the type turns a
judgement into a step.

### What it gives up

A named list draws attention to what it names. One honest caveat, measured: a directed fresh
look found set-membership errors in every cell it probed without being handed this list. So the
table is a cross-reference that makes an attack cheaper to start, not a guarantee that working
it is enough.

### When it does not apply

A spec that makes no factual claim about the code, such as a pure wording change, has little
for the four types to catch.

## Run the census before writing the mechanism

This is the costliest failure the procedure prevents, and the one most likely to slip through
a rigorous review.

When a spec proposes a mechanism to relieve some population (an exemption for a class of false
positives, a migration for a set of legacy cases, a carve-out for a hard class), the count of
that population feels like a sizing input, so deferring it to the build reads as safe.

It is not safe. If the census was never run during refinement, the mechanism was chosen without
ever being measured against the population it exists to serve, and no amount of internal rigor
detects that. In one observed case, a spec marked ready, carrying a disprove verdict from a
fresh context and a coverage pass as well, specified an inline exemption for a gate's class of
false positives. Both passes graded the mechanism's internal rigor (edge cases, ordering, blank
against delete), and neither asked whether it relieved a single real case. It relieved none of
the five, and silently opened the gate on the one real case it existed to catch. The rejected
alternative cleared all five. Built as written, it would have merged with every check green:
lint, typecheck and the whole test suite.

So the census is the first command run, and its result is allowed to refute the spec. If the
mechanism relieves none of its own population, the spec is rewritten rather than built because
it was marked ready. An acceptance criterion of set containment, the new set of hits a subset
of the old, beats a count of hits, which cannot tell "five cleared" from "six cleared and one
newly broken".

### Why it holds

Review grades a mechanism against itself, and the census grades it against the cases it is
for. Run first, the census costs one command and can save the build; run last, it finds the
mismatch after the work is done.

### What it gives up

The census is run before the spec is settled, so a refiner pays for a measurement on every
mechanism proposed, the ones later dropped included. A population that cannot be counted
cheaply delays the spec.

### When it does not apply

A spec that proposes no mechanism for a population, such as a new feature with no existing
cases, has no census to run.

## The failure-case floor, for projects that keep one

A project whose changes have properties that have to refuse or hold, such as a guard or a check
on what may land, can keep a failure-case floor on each item. The floor lists each such
property as one row, and names the test that proves it. During refinement each row names its
property and leaves its test and its proof pending. When the work lands, each row gets its real
test, and a probe that records that the fix was reverted on a scratch copy and the test failed.
A complete floor is part of what lets the item close, and an item with no such property says so
in one line, with a reason, in place of rows.

In a project that keeps one, the floor is among the conditions for ready below.

### Why it holds

A test that still passes with its fix reverted was not testing the fix, as
[measurement discipline](measurement-discipline.md) puts it. Reverting the fix and watching the
test fail is the cheap proof that the test reaches the property, and writing the rows during
refinement names the properties before the build can choose which ones it tests.

### What it gives up

Each row costs a test and a revert at close, and an item can be built and then wait at its close
for a probe. The floor proves the tests it names, not that its list of properties is complete.

### When it does not apply

Most projects need no floor: a change with no property that has to refuse, such as a docs edit
or a new screen, has nothing to revert against. It is an idea for gate-like projects, where a
property that silently stops refusing is the failure that matters.

## The conditions for ready

An item is ready only when every condition holds on the item as committed: an intent and a spec
within the spec's size limit, or a split into children; a review verdict recorded on the spec;
the coverage pass run, or declined where the item's class allows; a declared write scope and
goal kind; no open question reserved for the human; and, in a project that keeps one, a
failure-case floor naming a test for each property that must refuse. The mark-ready step
re-derives every condition and either moves the item to ready or refuses, naming what is
missing, and its refusal is the answer, never a cue to force the step. A claim refuses any item
that is not at ready, so no build starts on an unrefined item; both refusals are mechanisms.
Neither reads whether the verdict refuted the spec or how the item reached ready, so stopping
on a refuting verdict, and reaching ready through the mark-ready step and no other way, are
promises the refiner keeps.

### Why it holds

Each condition guards a failure this procedure exists to stop: an item too large for one
session, a spec no one tried to disprove, a scope no one declared, a question for the operator
still open. Checked by a machine on the committed item, they hold however tired the
refiner is.

### What it gives up

A small, obvious fix waits for a full refinement before anyone may build it, unless the human
takes the single-session override.

### When it does not apply

A project with no stages on its work items, or one person refining and building their own item
in one sitting, has no claim to refuse and no handoff to protect; the floor condition applies
only where a change has properties that must refuse.

## Related

- [Backlog system](backlog-system.md): the stages, the claim and the decomposition check.
- [Review stances](review-stances.md): the coverage and disprove passes, and one disposition
  per finding.
- [Size the ceremony to the change](../principles/size-the-ceremony.md): the smallest design,
  and the stop after a second callback.
- [Promises versus mechanisms](../principles/promises-and-mechanisms.md): why the two refusals
  are mechanisms and the rest of the procedure is promises.
- [Measurement discipline](measurement-discipline.md): the known-positive control behind the
  capability row and the floor's revert.
