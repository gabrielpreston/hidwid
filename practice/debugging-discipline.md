# Debugging discipline: find the cause before changing anything

> **In one line.** Replace the reflex to "try a change and see" with a four-phase procedure
> that finds a bug's root cause before touching code, and a hard stop that reads three failed
> fixes as a wrong structure rather than a run of bad luck.

**TL;DR**
- An iron law: no fix before a root-cause investigation. A fix proposed before the cause is
  named is a guess.
- Four phases, each finished before the next: root cause → pattern → hypothesis → fix.
- Instrument the boundaries of a multi-layer failure to find where it breaks before asking
  why.
- A three-fix rule: three failed fixes mean the structure is wrong, not the hypotheses; stop
  and surface it.

**Read this when** an agent, or a person, is about to change code to chase a bug whose cause
is not yet named with certainty.
**Big ideas:** [judgement stays human](../start/overview.md#1-judgement-stays-human-typing-goes-to-agents) · [mechanical enforcement over habit](../start/overview.md#5-mechanical-enforcement-over-habit)
**Depends on:** [engineering discipline](engineering-discipline.md) (failure ownership, the regression-test-on-fix rule) · [working with the harness](claude-code-harness.md) (the run-until-verifiable loop is the mechanical cousin of phase 4)

---

Terms used here: the **gate**, or merge gate, is the set of checks a change has to pass to
land, declared once and read from the trunk, with lint, type check and test among them; to
**land** a change is to bring it onto the **trunk**, the shared branch sessions sync from and
land on; the **operator** is the one human who owns the project and its design decisions.

This chapter is about debugging under an agent without the debugging itself becoming a source
of damage. It turns the habit of "change something and re-run" into a procedure that locates
the cause before it changes anything, and it names the point at which further patching is
itself the bug. A capable model handed a failing test or a stack trace reaches for a plausible
edit at once, and a plausible edit aimed at a symptom masks the real defect, often while
breeding a second one. The cost of a wrong fix is more than the wasted turn: the codebase now
has two problems, and they look like one.

The procedure is adapted from a published debugging skill. It asks a project for one value,
its gate, which the [engineering chapter](./engineering-discipline.md) describes. Where a
project has a debugging checklist for one runtime, such as a browser or end-to-end harness with
its own steps for interrogating state, this chapter is the general discipline behind it: the
runtime checklist comes first for its class of failure, and the four phases here cover the
rest (logic bugs, build failures, data-shape mismatches).

## Why this shape

The reflex this counters is specific and near-universal under an agent: read the error, guess
a cause, edit, re-run. It feels efficient because each cycle is fast. It is not, for three
compounding reasons.

1. **A symptom patch masks the defect.** The edit makes the visible failure go away without
   addressing why the bad value existed, so the defect resurfaces later, further from its
   origin and harder to trace. The fast cycle bought a slower one.
2. **Stacked guesses entangle.** When the first guess fails and a second is laid on top
   without reverting the first, the system carries two speculative changes whose interaction
   nobody reasoned about. Three deep, the failure is no longer the original bug.
3. **The agent declares victory on green.** A model under pressure to pass accepts the first
   green it sees, including a green reached by weakening the check rather than fixing the code
   (the engineering chapter's gates that pass while enforcing nothing).

The defence is to make the investigation mandatory and ordered, so that the fix is the last
step, taken once, against a cause that has been named and confirmed, and to add a
circuit-breaker that fires when the procedure itself stops converging.

## The four phases, each finished before the next

The iron law: no fix without a root-cause investigation first. A fix proposed before the cause
is found is a guess, and a guess that lands looks like a fix and is trusted like one. The
investigation finds why it breaks before anything changes what breaks.

The procedure is four phases run in order. Each phase produces the input the next one needs,
and skipping ahead is how the reflex returns.

1. **Root cause.** Read the error and the stack trace completely: line numbers and error codes
   often name the fix outright, and the reflex skips them. Reproduce the failure reliably; a
   failure that will not reproduce is a data-gathering problem, not a licence to guess at a
   fix. Check what changed: the recent diff, new dependencies, the last commits to the
   failing path. For a failure that crosses layers (UI → application → domain, or
   CI → build → deploy), instrument each boundary, logging what enters and leaves each layer,
   and run once to see where the value goes bad before investigating why. Then trace the bad
   value back to its origin and fix it at the source, not where it surfaced.
2. **Pattern.** Find working code in the same codebase that does the similar but correct
   thing, and list every difference between the working path and the broken one, however
   small. "That can't matter" is where the cause hides: if it truly did not matter, the two
   paths would not differ on it. A reference being followed (a doc, an example, another
   module's approach) is read completely rather than skimmed for the part that looks
   relevant; the relevant part is often the one that looked like boilerplate.
3. **Hypothesis.** State one cause, in one sentence, with its evidence: X, because Y. Test it
   with the smallest change possible, one variable at a time. Confirmed, meaning the symptom
   moves as the hypothesis predicts, it goes to phase 4. Not confirmed, it is discarded and a
   new hypothesis formed, with no second change stacked on an unconfirmed first. What is not
   understood is said plainly, not papered over with a confident-sounding edit.
4. **Fix.** Write a failing test that reproduces the bug first: every bug fix earns a
   regression test that proves the fix holds and fails without it, as the engineering chapter's
   rule on when a test is owed requires. Make one change that addresses the root cause: no
   refactor done in passing, no bundled cleanup, nothing the cause did not demand. Then verify
   with fresh evidence before calling it fixed: run the covering checks, read the output, and
   confirm the symptom is gone and nothing adjacent broke. A green remembered from two edits
   ago is not evidence, and confidence is not evidence. This is the debugging-time face of the
   rule that a completion claim needs proof; the engineering chapter states the general
   posture, and the harness chapter its mechanical enforcement.

### Signs the reflex is back

Each of these is the reflex reasserting itself partway through. Catching the thought is the
intervention, and the response is to return to phase 1.

- "Quick fix now, investigate later." The investigation is the fix, and later does not come.
- "Just try changing X and see if it works." An edit whose result nobody can predict is a
  guess, not a fix; the cause is named first.
- Several things changed at once, then a re-run. The one-variable test that says which change
  mattered is gone.
- "It's probably X." A cause asserted before the data flow was traced.
- "One more attempt" after two have failed. The on-ramp to the three-fix rule; the attempts
  are counted honestly.
- Each fix surfaces a new problem in a different place. The structural signal; the three-fix
  rule applies.

### Why it holds

Each phase narrows what the next has to consider. Reproducing first gives the later phases a
test to run; the difference list turns "why" into a short set of candidates; one variable at a
time makes each experiment say one thing. The order keeps the fix from arriving before the
cause.

### What it gives up

The four phases cost a few minutes of investigation that the reflex would skip.

### When it does not apply

The procedure is for a bug whose cause is not yet named with certainty. A failure in a runtime
that has its own debugging checklist goes to that checklist first.

## The three-fix rule

The circuit-breaker: when three fixes have failed, stop, and do not attempt a fourth.

Three failures of a specific kind are the signal: each fix resolved its target and surfaced a
new problem somewhere else, or each one demanded "just a bit of refactoring" that grew. That
pattern is not a run of unlucky hypotheses. It is the shape a wrong structure makes when
correct local reasoning is pushed through it: each fix is right about its local cause and wrong
about the structure that keeps generating local causes.

So the question changes from "what is the fix" to "is this structure sound, or is the work
continuing through inertia?", and that is a judgement for the operator, not one for the agent
to settle by attempting a fourth fix. It is the same escalation as a failing test nobody can
explain, the engineering chapter's surface-it response: stop, state what the three attempts
were and what each one broke, and let the operator decide whether to keep patching or rethink
the structure. Review has a stop of the same shape, the second-callback stop in
[size the ceremony to the change](../principles/size-the-ceremony.md): when one work item comes
back from review a second time, or sibling items draw the same class of finding, the shared
premise and the cheapest design that removes it go to the operator as a design decision.

### Why it holds

More fixes through a wrong structure find more of the same, because the structure keeps
producing new local causes. Stopping at three moves the question to the structure, where the
fix belongs, and keeps a debugging session from turning into an unplanned, unreviewed rewrite.

## What a project supplies

The discipline is a way of working, not a configuration, so the chapter asks for one value.
That value, the gate, is one the adapt prompt in [`start/overview.md`](../start/overview.md)
can work out.

| What a project supplies | What it is, and how to choose it |
|---|---|
| The gate | The checks phase 4 runs to confirm the fix with fresh evidence (lint, type check and test among them; the engineering chapter describes it). |

Two companions, rather than values to supply: a debugging checklist for one runtime (a browser
or end-to-end harness's steps for interrogating state), used first for its class of failure
with the four phases behind it; and the failure-ownership posture from the engineering chapter,
which decides what to do with a failing test that is not the one being fixed (fix, capture or
surface; the three-fix rule routes to surface).

Every chapter's decisions, gathered in one place, are in [`adapting.md`](../adapting.md).

## Related

- [Engineering discipline](./engineering-discipline.md): failure ownership and the regression
  test every fix earns.
- [Size the ceremony to the change](../principles/size-the-ceremony.md): the second-callback
  stop, the three-fix rule's counterpart in review.
- [Measurement discipline](measurement-discipline.md): the same refusal to act on a claim
  before its evidence is in.
