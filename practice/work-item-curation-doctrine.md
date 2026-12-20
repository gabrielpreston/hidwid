# Refining a work item: the procedure that earns the gate, and why abstaining is a success

> **In one line.** The mark-ready step checks a spec mechanically; this is the repeatable
> procedure that produces one worth checking — nine steps, every judgement step carrying
> an explicit exit, ending by submitting itself to the gate rather than declaring victory.

**TL;DR — the mechanisms**
- **Mark ready through the gate verb, never around it.** The verb re-derives readiness and refuses anything short — *that refusal is the gate*, so a hand-edited stage or a forced move past the check destroys the only control in the system.
- **Derive, don't store.** The procedure adds no new marker or stage; every output is ordinary committed state a status command reads back mechanically.
- **Abstain toward the human.** Every judgement step has an explicit abstain exit, and abstain is the **default on doubt** — a refiner who proceeds past doubt to a confident wrong spec has failed the unit even when the output looks complete.
- The two review passes sit **inside** the procedure, at steps 5 and 6, in opposite stances.
- Attack four claim types by name — **set-membership, capability, baseline, relational** — because those are the shapes a constructed spec gets wrong.
- Run the census **before** you write the mechanism: a deferred census can refute the mechanism, not merely resize the work.

**Read this when** you have a one-line idea in a backlog and need a defensible decision
about whether it is ready to be worked, by whom, and at what size.
**Big ideas:** [one front door in, one gate out](../start/overview.md#3-one-front-door-in-one-gate-out) · [mechanical enforcement over habit](../start/overview.md#5-mechanical-enforcement-over-habit)
**Depends on:** [backlog system](backlog-system-doctrine.md) (the stage machine and the decomposition gate this procedure feeds) · [review stances](review-stances-doctrine.md) (steps 5 and 6 are the convergent and divergent passes)

---

A backlog item arrives as an intent — a sentence, written fast, by someone who understood
the problem at the time. Between that and a claimable unit of work sits a set of decisions
nobody writes down: is this actually one thing? does it duplicate something already filed?
what does it touch? who decides the parts I cannot? is it even ready to be decided?

Left implicit, those decisions get made anyway, badly and inconsistently, usually by
whoever claims the item three weeks later and discovers mid-session that it was two items
wearing one title. The cost lands at the worst moment — after a branch exists.

This chapter is that decision set, made explicit and repeatable: **refinement** (also
called curation), the work that turns an intent into a claimable item. It complements the
[decomposition gate](backlog-system-doctrine.md#decomposition-the-designing--ready-gate):
the gate is a **mechanical check** on the output; this is the **procedure** that produces
an output worth checking. A project can run the gate without the procedure — and most do,
at first — which is how a board fills with specs that pass every structural check and
still cannot be worked.

You supply four things here: the **spec section** and **intent section**, which carry
over from the backlog chapter; the **mark-ready** verb, which is your gate verb; and the
**mutex**, whatever prevents two refiners working the same item at once.

---

## Why this shape

Three properties make the difference between a procedure that holds and a checklist that
gets skipped.

**It ends by submitting to a machine.** The last step is not "the refiner declares the
item ready" — it is invoking a verb that re-derives readiness from committed state and
**refuses** if any conjunct fails. The refiner cannot talk their way past it, and neither
can a tired human at the end of a long session. Crucially: if your tooling also has a
*force* verb, the discipline is never to reach for it here. The bar did not move when you
put the refiner's hand on the handle; only the hand moved.

**It stores nothing new.** Every artifact the procedure produces — the spec, the two
review stanzas, the declared scope, the priority bucket — is ordinary committed state that
already had a reader. No new stage, no new marker, no parallel bookkeeping to drift out of
sync with the board. This is what makes the procedure auditable months later by a command
rather than by reading prose.

**It is allowed to stop.** Which is the part that takes real discipline, and the next
section.

---

## Abstain is a success state

Three terminal outcomes per judgement step: **proceed** (intent adequate, scope
resolvable, verdict at or above medium confidence), **abstain — thin intent**, and
**abstain — uncertain scope**.

Abstaining routes the item back to a human groom. It produces no spec, closes nothing, and
looks from the outside exactly like not having done the work. It is nonetheless the
**correct** output whenever the alternative is manufacturing a design, and treating it as a
failure is the single fastest way to destroy the procedure's value.

The asymmetry is worth stating plainly, because it is not intuitive:

> A refiner who abstains costs one groom session. A refiner who proceeds past doubt costs
> a design that looks finished, passes every structural check, and is discovered to be
> wrong only after someone has built on it.

An agent asked to refine will, absent an explicit exit, always produce *something* — that
is what a fluency engine does under a task framing. The exit has to be named, legitimate,
and visibly non-punitive, or it will never be taken.

---

## The nine steps

1. **Read the intent; check it is adequate.** Is there a decision here, or a wish? Then
   screen for duplicates. Be aware of what your duplicate-detection actually matches — a
   title-similarity search has near-zero recall on semantic duplicates, so a clean result
   is weak evidence, not a clearance. Mandatory abstain if the intent is thin or the
   underlying question is undecided.

2. **Research, holding the mutex.** Scale the depth to the stakes. The output is
   context for the spec, not a document.

3. **Draft the spec section within the gate's budget.** Over budget is not a drafting
   problem to be compressed — it is the gate telling you this is more than one item.
   **Decomposition is the default exit**, not the exception. Split it into a parent plus
   children, each independently claimable.

4. **Triage the open questions** into three bins: ones you can resolve yourself, ones
   needing a domain specialist, and ones reserved to the human owner. Record the latter two
   **structurally** — a field the board reads — not as prose. A question buried in a
   paragraph blocks nothing and gets lost; a recorded fork blocks readiness until someone
   answers it, which is the entire point.

5. **Run the convergent pass** — a cross-context reviewer told to disprove the spec.
   Record its verdict. Trace that the declared scope can actually deliver the spec: both
   halves of a split can read buildable while the consumer still cannot reach the producer.

6. **Run the divergent pass** — coverage-stanced, once per item — and record its findings
   separately from what you adopted. Then **append** a closing verdict to the last review
   stanza; never edit the opening verdict in place, which destroys the audit trail.

7. **Declare what it touches** — the write scope, the affected surfaces, the kind of goal.
   Per-path confidence: if you cannot name a path, or your confidence is below medium,
   **abstain rather than guess**. A scope declaration is a blast-radius estimate for
   concurrency safety, not a promise about the design.

8. **Set the priority bucket.** A wrong bucket is cheap and gets re-ranked. An
   **absent** one is cheap too: the item ranks at the default bucket. Choosing is still
   better than defaulting, but do not build a readiness gate on the field's presence: a
   gate that refuses an unchosen item pressures a fake value picked only to clear it.

9. **Verify readiness, then mark it ready.** Emit the checklist, invoke the verb, release
   the mutex. **If the mark-ready verb refuses, that is the answer** — abstain. Do not
   force it.

---

## The four claim types a constructed spec gets wrong

When attacking a spec — your own or a reviewer's — these four shapes carry most of the
defects, and naming them beats a general instruction to be critical:

| Claim type | The shape | What to check |
|---|---|---|
| **Set-membership** | "the affected files are X, Y, Z" | Re-derive the set from the tool, not the prose. Does the pattern you used *structurally* match the real call sites? |
| **Capability** | "the harness can / the gate will" | Probe it, with a known-positive control. An affirmative from a wrongly-built probe looks identical to a real one. |
| **Baseline** | "currently this costs N / covers M%" | Was N measured, or inherited? A number with no command behind it is a tell. |
| **Relational** | "A depends on B", "A supersedes B" | Execute the dependency reader. Edge semantics are routinely asserted in the direction that feels right and recorded in the opposite one. |

One honest caveat, measured: a directed fresh look found set-membership errors in every
probed cell *without* being handed this list. Treat the table as a cross-reference that
makes an attack cheaper to start, not as a guarantee that working it is sufficient.

---

## Run the census before you write the mechanism

The most expensive failure this procedure prevents, and the one that most reliably slips
through a rigorous review.

When a spec proposes a mechanism to relieve some population — an exemption for a
false-positive class, a migration for a set of legacy cases, a carve-out for a hard
class — the population count feels like a **sizing** input. So deferring it to
implementation reads as safe: we will find out how many when we get there.

It is not safe. If the census was never run at refinement time, **the mechanism was chosen
without ever being measured against the population it exists to serve**, and no amount of
internal rigour detects that. Observed: a spec marked ready, carrying a cross-context disprove
verdict *and* a divergent coverage pass, specified an inline exemption for a gate's
false-positive class. Both passes graded the mechanism's *internal* rigour — edge cases,
ordering, blank-versus-delete — and neither asked whether it relieved a single real case.
It relieved **none of the five**, and silently opened the gate on the corpus's one true
carrier. The rejected alternative cleared all five. Implemented literally, it would have
merged fully gated: lint, typecheck and the whole suite green.

So: **the census is the first command you run, and its result is allowed to refute the
spec.** If the mechanism relieves none of its own population, stop and re-spec rather than
proceeding because the spec is marked ready.

And prefer an acceptance criterion of **set containment** — the new hit set is a subset of
the old — over a hit *count*, which cannot distinguish "five cleared" from "six cleared
plus one newly broken."

---

## When to adopt this

Not on day one. This procedure costs a real fraction of a session per item, and it earns
that back only under two conditions: **someone other than the author eventually works the
item**, and **the board is large enough that a badly-shaped item can hide in it**. A
five-item list you hold entirely in your head needs none of this.

Adopt it when you first notice the symptom it treats — claiming an item and discovering in
the first twenty minutes that it was two items, or that its premise went stale, or that
the one question blocking it was never asked of the person who could answer it. That
discovery is the cost the procedure moves earlier, to a moment when it is cheap.
