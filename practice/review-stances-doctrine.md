# Review stances: the two ends of the funnel, and why the prompt decides which you get

> **In one line.** A reviewer told to *disprove* and a reviewer told to *cover* find
> disjoint defects — so name the stance before you spawn, run the divergent one at the
> front of the funnel and the convergent one at the back, and never let concurring
> opinions stand in for either.

**TL;DR — the mechanisms**
- Two stances, deliberately different: **divergent/coverage** at design time (*what did we not consider?*) and **convergent/disprove** at verdict time (*show me this is wrong*).
- Prompting a coverage pass for "only the serious findings" makes a capable model report **less**, not less noise — recall falls. Ask for everything with confidence + severity; rank in a **separate** pass.
- **N concurring opinions is not a refuter.** One critic told to disprove beats averaging agreement, and averaging is what a panel does by default.
- The divergent pass is **fresh, read-only, and fires once** per work item — a resident reviewer stops being able to see the thing it lives inside.
- Depth is not breadth: several independent passes routinely share one unexamined axis, and each confirms the others on it.
- A ceremony's own effectiveness metric is worthless if the pass **author** is also the **adopter** who grades it — the negative verdict is structurally unreachable.

**Read this when** you are about to put a design, plan or diff in front of a reviewer —
human or agent — and have not yet decided what you are asking them to do.
**Big ideas:** [judgement stays human](../start/overview.md#1-judgement-stays-human-typing-goes-to-agents) · [defend the experience in review](../start/overview.md#7-defend-the-experience-in-review)
**Depends on:** [multi-agent coordination](multi-agent-coordination-doctrine.md) (who can nest a reviewer, and the depth-one norm) · [measurement discipline](measurement-discipline-doctrine.md) (a reviewer's own claims are measurements, and inherit every trap there)

---

Most review advice collapses into a single instruction — *"look for problems"* — which
reads as complete and is not. There are two jobs, they want opposite prompts, and a
reviewer given the wrong one produces confident, well-formed output that misses the class
of defect you actually needed.

**Divergent review asks: what is not here?** It runs early, at design time, against a
proposal that is still cheap to change. Its output is a list, ranked later.

**Convergent review asks: is this wrong?** It runs late, against a specific claim or
plan that is about to be locked. Its output is a verdict.

The failure this chapter prevents is subtle enough to survive several rounds of process
improvement: a project builds a serious review practice, stances it entirely as
*disprove* because that is what "critical review" connotes, and never notices that
nothing in the pipeline has ever been asked *what did we fail to consider?* — a question
a disprove-stanced reviewer will not volunteer, because it has been handed a thing to
attack and attacking it is a full job.

What you supply is the divergent model and the convergent model (the model tier you
reach for at each end — they need not be the same, and there is a case below for making
them different), and the mark-ready step (the point in the work-item lifecycle where a
proposal stops being cheap to change).

---

## Why this shape

### Recall falls when you ask for less

The counter-intuitive mechanism, and the one worth internalizing first.

A natural instinct when a reviewer returns noise is to tighten the ask: *"only surface
high-severity findings."* Measured against a capable model, this makes it report **less
overall** — including fewer of the high-severity findings you asked for. The filter does
not run after generation; it runs *during* it, and it suppresses the exploratory
behaviour that surfaced the serious finding in the first place.

So for any **coverage** pass, prompt for coverage: *report every issue you see, each with
a confidence and a severity.* Then rank in a **separate** pass, where ranking is the whole
job and nothing is being generated. Never rank at finding time.

This is the single highest-leverage line in the chapter, and it is invisible without
measuring, because a tightened prompt returns a shorter, cleaner-looking list that reads
like an improvement.

### Concurrence is not refutation

Spawn three reviewers on one proposal and they will substantially agree. This feels like
strong evidence and is close to none: they share a prompt, a proposal, and — if they are
the same model — a prior. Agreement between them measures the proposal's *legibility*,
not its correctness.

**One critic explicitly prompted to disprove beats averaging N concurring opinions.**
If you are going to spend the tokens, spend them adversarially.

### Several deep passes can share one blind axis

Worse than concurrence, because it survives genuine independence: multiple reviewers, run
in separate contexts, with different briefs, will still explore *depth* along the axes the
proposal itself makes salient — and none will explore the axis the proposal never names.
Observed repeatedly: a design reviewed by several independent passes, each producing real
findings, all of them on the same two dimensions, with a third dimension untouched by
anyone because the document never raised it.

Independence buys you independent errors. It does not buy you breadth. Breadth comes from
a pass whose *brief* is breadth — which is the divergent stance, and is why it is a
distinct step rather than "one more reviewer."

---

## The divergent pass, as a procedure

Four properties, all needed at spawn time. Getting any one wrong quietly degrades the pass
into an ordinary review.

**Trigger.** The mark-ready step, the moment a proposal has a concrete shape but is not
yet locked. Earlier and there is nothing to be blind about; later and the findings are
expensive. It fires **once per work item**; record that it fired, so a second session does
not re-run it and read the duplicate agreement as confirmation.

**Stance.** Coverage-prompted, **not** disprove. If every other reviewer in your process
is disprove-stanced — and in a mature process they will be — this is the one exception,
and inheriting the house prompt silently converts it into a redundant critic.

**Model.** Reach for a tier you would not use for routine work. The front of the funnel is
where a wrong call costs the most sessions, and it is a *different* skill from adjudication
— there is a real case for a divergent model that differs from the convergent one,
chosen for exploratory range rather than judgement.

**Hygiene.** Read-only. Fresh spawn per work item, **never resident** — a reviewer carried
across items accumulates the project's assumptions, which are the exact thing it exists to
see around. Pre-allowlist any external tools it needs, or it stalls silently behind a
permission prompt nobody is watching.

### Disposition is a separate act, by a different party

The pass produces findings. Someone then decides which become real — a spec line, a filed
work item, a design change. Keep these separate in your records: *found* and *adopted* are
different numbers, and their ratio is the only honest read on whether the gate earns its
cost.

---

## The convergent pass, and its one loophole

At the other end: a reviewer handed a plan or a diff and told to **disprove** it. Its
output is a verdict, and the verdict must be readable by something other than a human
skimming — a single banded line, appended rather than edited in place, so the audit trail
survives a later amendment.

Three rules that get violated despite being written down:

1. **Cross-context, or it does not count.** A reviewer that inherits the author's context
   is doing self-review through a second voice. It will pass every structural check you
   put on it — the block is present, the verdict is banded, the format validates — while
   providing none of the property those checks exist to certify. If your tooling offers a
   "fork" or "inherit context" spawn mode, it **never** satisfies a refuter mandate.
2. **Verify the seat can actually do it.** Not every reviewer type in a given harness has
   the ability to spawn a sub-reviewer. Handing a nested-review obligation to a seat that
   cannot perform it produces silence, not a refusal. Check before you write the
   obligation into the brief; if it cannot, run it yourself.
3. **Depth is one.** One nested reviewer, read-only, no further nesting. This is a norm
   rather than a gate in most harnesses, because concurrency caps are per-process and
   cannot be made depth-selective without throttling your own fan-out.

**The loophole is deliberate, and it is not an escape hatch — it is a disclosure.** When
you genuinely cannot run the named form (the tooling is absent, the cost is not
justifiable, the question was already settled with the human owner, or a mechanical
refutation is simply stronger than any reviewer), **say so on the record**: name the form
you actually used and close it with a verdict line anyway. A disclosed downgrade is
compliant and needs no apology. A **silent** skip means the step did not happen, even when
the work looks finished.

Reaching for the downgrade before trying the default is its own failure. The disclosure is
the price of the discretion, and it is what keeps the rate honest.

---

## Instrumenting the gate — and the trap that voided the first attempt

If you are going to spend real tokens on review ceremony, you will eventually want to know
which ceremonies earn it. That instinct is right, and the obvious implementation is wrong
in a way worth transplanting directly.

The obvious implementation: after each pass, have the session record a verdict on whether
the pass produced real signal or noise. Cheap, honest-seeming, one line.

Measured over **112 consecutive emissions, the verdict came back "real" 112 times.** Zero
variance. The field carried no prune signal at all, while still *reading* as evidence that
the gate worked — the worst possible combination, because it made a useless instrument
look like a validated one.

**The cause was structural, not dishonesty.** The party grading the pass was the same party
who had just adopted its findings. Having adopted them, "noise" was not a verdict they
could coherently reach. The negative was unreachable by construction.

Two lessons, both transferable:

- **Test every self-emitted metric against this shape.** If the emitter is also the actor
  whose work the metric grades, ask what the negative value would *feel* like to emit. If
  the answer is "incoherent," the field is decorative — delete it rather than let it
  accumulate a record of unanimous success.
- **Counts survive where verdicts do not.** *Findings produced* and *findings adopted* are
  both observable facts with real variance, and their ratio carries the signal the verdict
  was supposed to. Reviving a graded verdict needs an emitter who is neither the pass
  author nor its adopter — which is a different person, not a better prompt.

---

## The rationalizations these stances die to

Every rule above has been violated *despite being written down*. Stop if you catch
yourself thinking:

| The rationalization | The reality |
|---|---|
| "The reviewers concur — that's consensus." | Concurrence measures legibility, not correctness. One critic told to disprove beats averaging agreement. |
| "I'll tighten the prompt to cut the noise." | Asking a coverage pass for only serious findings lowers total recall, serious findings included. Rank in a second pass. |
| "I'll run the discovery pass after the design settles." | After the lock, its findings are expensive and get deferred. The gate fires while the proposal is still cheap, or it is theatre. |
| "The plan is sound; I'll review at the end." | A solo plan is a draft. End-only review lets an early wrong assumption compound through everything built on it. |
| "This is the existing approach, so it's probably fine." | The baseline is a starting point, not a verdict. Question the design, the plan, and the process artifact — including this table. |
| "It came back green, so the coverage held." | Green is the cheapest path, not proof. Reviewers reach it by weakening assertions and hollowing coverage. Refute the diff, not the pass count. |

A clean self-report, a concurring panel, and a green suite are each **no substitute for a
reviewer told to disprove**. And if you skipped that reviewer silently, the step did not
happen.
