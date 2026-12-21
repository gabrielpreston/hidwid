# Rule authoring: evidence it, form it, harden it, write it down whole

> **In one line.** A rule earns its place by preventing a named, real failure, by taking the form
> its failure responds to, and, when it is correct and still skipped, by being hardened against the
> excuse the moment produces; it is written so the next reader can check all three.

**TL;DR**
- Evidence: a new rule names the observed failure it prevents, falsifiable by "did that actually
  happen?"; a rule by assertion does not ship.
- Form: the failure is classified as a discipline failure (a prohibition fits) or a shaping
  failure (a positive recipe fits); a prohibition backfires on a shaping failure.
- Hardening: a correct rule that still gets skipped earns a table of its excuses against reality,
  kept for the rules skipped in fact.
- Shape: a rule is written as the rule, why it exists with its dated incident, and when it does
  not apply, each claim with a citation the next reader can check.
- The thread: a standing rule costs a re-read every turn, so each step makes that cost buy
  something real.

**Read this when** a rule is being written, or a rule already written is not changing the behaviour
it was meant to change.
**Big ideas:** [mechanical enforcement over habit](../start/overview.md#5-mechanical-enforcement-over-habit) · [defend the experience in review](../start/overview.md#7-defend-the-experience-in-review)
**Depends on:** [cost hygiene](cost-hygiene.md) (the per-turn tax a rule must earn back) · [prose anti-slop](../domains/prose-anti-slop.md) and [frontend anti-slop](../domains/frontend-anti-slop.md) (the recipe family the form section explains)

---

Terms used here: a **rule** is a standing instruction an agent or a person reads before acting; a
rule is **resident** when the harness loads it into every session; a **mechanism**, a **tripwire**
and a **promise** are the three ways a rule is held, as
[promises versus mechanisms](../principles/promises-and-mechanisms.md) defines them; the **gate**
is the set of checks a change must pass to land.

This chapter is about writing rules: how to write the enforcement so it holds. Most of the method
says what discipline to enforce; this says how a rule for it is built, because a rule is not free.
Every resident rule is re-read every turn, the per-turn context tax
[cost hygiene](cost-hygiene.md) measures, so a rule that does not pull its weight is standing cost,
never neutral. A rule earns that cost back in four ways, one section each: it prevents a real
failure, it is shaped for the kind of failure it targets, it is hardened if it is right and still
skipped, and it is written down in a shape the next reader can check. The form section also
explains the method's own split: the engineering gates are prohibitions and the anti-slop chapters
are recipes, by design.

Where it points at a concrete rubric, the chapter borrows the
[prose anti-slop](../domains/prose-anti-slop.md) chapter's rubric of failure modes; otherwise a
project supplies nothing, since the chapter is judgement, not configuration. What hidwid-tools,
one implementation of this method, does for this chapter is mapped in
[`implementations.md`](../implementations.md).

## Why this shape

A rule constrains what an agent or a person produces, and a bad rule fails in one of three ways,
each the inverse of a section below.

1. **Written by assertion.** The author saw something unwelcome, or imagined it, and wrote "don't
   do that" with no real failure behind it. It reads as sound, costs a tax every turn, and prevents
   nothing. The defence is the evidence gate.
2. **Right intent, wrong form.** The failure is real, and the rule is shaped wrong: a prohibition
   aimed at a failure prohibitions do not fix. It reads as reasonable, and the behaviour does not
   change. The defence is the form match.
3. **Right rule, ignored.** The rule is evidenced and well formed, and still gets skipped under
   pressure, because the moment produces an excuse its calm prose never answers. It is present and
   inert. The defence is hardening.

The order is a rule's lifecycle: decide whether to write it, choose its form, and harden it only if
it later proves skippable. The fourth section, the shape a rule is written in, carries the first
three onto the page.

## Evidence: name the failure, do not assert the rule

A new rule names the observed failure it prevents, and that name is falsifiable by one question:
did the cited failure actually happen? The citation is a real incident: a session that went wrong,
a recorded piece of feedback (a named entry, not a vague memory of annoyance), a tracked work item.
A rule that can offer only "this is good practice", with no failure behind it, fails the gate and
does not ship.

The bar is evidence of a failure, not a quality argument, and the reason is the tax: an unevidenced
resident rule is pure standing cost, charged against every later session. So the question at
authoring time is not "is this a good idea", since everything sounds like one, but "did its absence
cost something?" Without a concrete answer, the author has a preference, not a rule.

**The minimal-rule corollary.** The rule is the smallest one that addresses exactly the observed
failure. Adjacent failures nobody has seen get no speculative coverage; they earn their own
evidence when they occur. A rule padded with clauses added "while at it" is mostly unevidenced rule,
paying tax for failures that never happened.

**The rigorous form, for a high-stakes rule: reproduce the failure.** Where there is no past
incident to point at, or a costly rule is to be shown to change behaviour, the author runs a
red, green, refactor pass.

- **Red.** A fresh subagent, one that never saw the rule, is given the realistic pressure scenario
  the rule is meant to govern, with the rule unloaded. The isolation is the point: an author who
  knows the target behaviour cannot run the test without contaminating it. The subagent gets the
  real task, not a leading prompt, since the pass observes the default rather than coaching the
  failure into existence, and what it does wrong is captured word for word. If it does not fail,
  the honesty clause below applies: with no past incident to fall back on, a scenario that does not
  reproduce means there is no evidence the rule matters. Either it is cargo cult and is not written,
  or the scenario lacked real pressure and is sharpened and run again. A rule already backed by a
  real past incident stands on that evidence; one run that happens not to reproduce does not
  retract it.
- **Green.** The minimal rule is written, aimed at exactly that failure.
- **Refactor.** The same scenario runs again with the rule loaded, the change in behaviour is
  confirmed, and the wording is tightened until it holds.

**The honesty clause.** Agent behaviour is nondeterministic, so a single red run is no
deterministic unit test: a rule can pass by luck, and a real failure can fail to reproduce on one
attempt. The empirical pass is corroborating evidence that a rule matters, and no pass-or-fail gate
to game by re-running until the wanted result appears, since nondeterminism defeats every stopping
rule. That is why the mandatory artifact is the cheaper, falsifiable one, a named real failure, and
the empirical pass stays optional, for the rules worth the effort. It builds confidence; it does
not manufacture a green to point at.

### Why it holds

The tax is paid every turn whether or not the rule prevents anything, so the one question that
separates a rule from a preference is whether its absence cost something.

### What it gives up

A real problem nobody has yet hit waits for its first incident before a rule may name it, and the
empirical pass costs a fresh agent's run.

### When it does not apply

The gate is for standing rules, the ones re-read every turn. A note loaded for one task, or a
preference kept outside the standing set, costs no tax every turn and does not need an incident
behind it.

## Form: match the rule's form to its failure

A rule constrains in one of two ways: it forbids the wrong output ("don't do X") or it specifies the
right one ("produce Y; here is what Y is"). The instinct is the prohibition every time, since it is
shorter and names what just went wrong, and for one class of failure it is correct. For another it
backfires, quietly, while it reads as reasonable.

### Classify the failure first

The fork is the kind of failure the rule targets.

- **A discipline failure** is a known-correct action that was omitted: the gate was not run, a layer
  boundary was crossed, a commit skipped its tests. The actor was not confused about the right move;
  it was skipped. The space of correct behaviour has a single known fill: do the step.
- **A shaping failure** is the wrong kind of output where no single right output exists: generated
  prose that reads as competent and says nothing, an interface that converges on the model's house
  style, a patch note that softens a change into evasion. Nothing discrete was omitted; the output
  landed in the wrong region of a continuum of taste.

| | Discipline failure | Shaping failure |
|---|---|---|
| **Looks like** | a known step omitted | the wrong *kind* of output on a taste continuum |
| **Right form** | **prohibition / gate**, held by a mechanism where one is cheap, else a tripwire or a stated promise | **positive recipe**: *"produce Y; here is what Y is"* |
| **Why** | the correct fill is known, so removing the wrong option suffices | no single correct fill, so a negative relocates the failure and can grow a new tell |
| **Lives in** | [engineering discipline](engineering-discipline.md), the harness gates | the [anti-slop](../domains/prose-anti-slop.md) docs, the persona-reviewer recipes |

A reliable test for the miscast: if a lint check could enforce the rule, it is a discipline failure
and a prohibition is right. If no mechanical check could decide whether the output passed, because
the judgement is one of degree, it is a shaping failure, and a prohibition will quietly fail to move
the behaviour.

### Why a prohibition backfires on a shaping failure

A prohibition removes one option from the space the actor must still fill. That is enough for a
discipline failure, since the space has a known-correct fill and forbidding the wrong move leaves
the right one. It is not enough for a shaping failure, for two reasons that compound.

1. **The negative relocates the failure.** Forbid one default the model reaches for ("don't use the
   obvious palette") and the model moves to the next default, which nobody named. Subtracting one
   wrong fill from a space with no single right fill selects a different wrong one, down the
   distribution without end.
2. **The cure becomes its own tell.** A prohibition against a manner ("don't sound robotic", "don't
   fake humanness") invites the model to perform the opposite: forced casualness, hedges, performed
   imperfection, which reads as generated just as fast.

### Lead with the recipe; demote the negative

The conversion is not to delete the prohibition: a negative still cheaply flags the generic case
the positive spec did not pin. The move is to invert the emphasis, so the recipe leads and the
negative trails as a secondary check for drift. Four shapes the recipe takes, each drawn from a real
conversion of a prohibition that backfired:

- **A substitution map, not a test.** "Don't use reaching verbs" becomes a table of named
  replacements (*surfaces → appears, settles → sits*), with the original test kept as the condition
  for keeping a replacement.
- **A target-state description, not a manner ban.** "Don't fake humanness" becomes a check to read
  for: each sentence is read for whether it is trying to seem a certain way, and the passing sentence
  states its concrete thing and stops.
- **Specify the spec, then propose and pick.** "Avoid the generic look" becomes the exact spec (the
  tokens, the colours, the typefaces), and, where none is fixed, the agent offers three or four
  distinct directions and one is picked.
- **A declarative template, not a register ban.** "Don't write evasive notes" becomes the template
  a good note follows, with the banned phrasings moved into a parenthetical example of what the
  template excludes.

### This is why the method has two rule families

The split shows across the whole method, and it is the strongest evidence that the classification
is real rather than stylistic. The prohibition family (the engineering gates, the layer-boundary
lint, the harness's permission rules) targets discipline failures, and each is held by a mechanism
or could be. The recipe family (the prose and frontend anti-slop chapters, the persona-reviewer
template) targets shaping failures, and none is a list of bans at its core. A new rule joins one
family or the other, and the classification above is how to choose, rather than defaulting to the
prohibition because it was the faster sentence to write.

### Why it holds

A prohibition is enough where the right move is known and the failure is leaving it out; where no
single right output exists, only a description of the right one moves the behaviour.

### What it gives up

A recipe is longer than the prohibition it replaces, and the classification is a judgement of its
own, which can be wrong.

### When it does not apply

A discipline failure, where the correct step is known, keeps its plain prohibition; the recipe is
for the shaping case.

## Hardening: harden the rule the excuse skips

The third failure is the subtlest: a rule that is evidenced and correctly formed and still gets
skipped, not because anyone disagrees with it, but because the moment produces an excuse its calm
declarative prose never answers. The tell is repetition: the same rule keeps being re-asserted, a
second incident, a new note saying what the rule already says, which means the prose is not holding
against the excuse the situation produces. That signal is kept somewhere outside the session (a
note, a record, a named incident) so a re-assertion survives across sessions; a repetition nobody
catches never triggers the hardening.

This is a drift problem, not a problem of a rule that never existed, and it takes a different fix
from the evidence gate. More evidence will not help, since the rule is already evidenced. The fix is
to harden the prose against the specific excuse, with three elements.

- **A table of excuses against reality.** Two columns: the excuse, in the words the moment produces
  ("the suite came back green, so the coverage held"; "the subagent reported success, so it's
  done"), and the reality that counters it ("green is the cheapest path, not proof; refute the
  diff, not the pass count"; "a subagent's report is a claim, not evidence; verify it again"). These
  are representative, not a closed set: each excuse is taken word for word from where the violation
  was recorded, never from imagination, because the excuse that gets used is the one worth
  answering.
- **A list of red flags that mean stop.** The thoughts that come before the skip, written as
  triggers to catch ("reaching for a second agreeing reviewer instead of one refuter").
- **An omission clause.** The blunt statement that a skipped gate is a skipped gate: "a refuter
  that was skipped did not happen, even when the work looks done."

A table and a stop list work where firmer declarative prose does not, because the calm register is
exactly what the excuse of the moment slips past. Naming the excuse in its own words, beside its
refutation, catches a reader in the act of rationalizing; that is itself the form section's move, a
recipe for the reader's behaviour rather than a louder prohibition.

### Why it holds

A rule that is right and still skipped loses to the excuse at the moment of the skip, so the
answer is placed where that excuse is met, in its own words.

### What it gives up

A hardened rule is longer, and its table is paid for every turn the rule is loaded.

### When it does not apply

Hardening is for the rules skipped in fact. Hardening every rule this way is weight without cause,
and it dilutes the signal: the table is meant to say "this one does get skipped". A rule earns its
table by the same discipline that earned its existence, evidence, and here the evidence is
necessarily retrospective: a second real violation, which, unlike the evidence gate's failure,
cannot be simulated ahead of time.

## The shape a rule is written in

A rule is written in a fixed shape: the rule itself, stated so it can be checked; why it exists,
with the incident behind it and that incident's date; and when it does not apply. Each claim the
rule leans on carries a citation the next reader can check, such as a file, a work item or a dated
incident. The four pages in `principles/` follow the same shape, with a section for what the idea
gives up and one for when it does not apply, and so does each idea in this chapter.

### Why it holds

The shape carries the evidence gate's citation with the rule, so the gate's question, whether the
cited failure happened, stays answerable after the author has moved on, and a reader can tell
whether the rule's premise still holds.

### What it gives up

Every rule carries its reasons and citations, so it is longer than the bare rule, and each of its
lines is read every turn it is loaded.

### When it does not apply

A one-off instruction for a single task, never kept as a standing rule, needs no shape.

## What a project supplies

Almost nothing, by design: the chapter is a set of judgements, not configuration. Its one borrowed
value, the rubric of failure modes, comes from the prose chapter below, and an agent can trace that
link during the adapt pass [`start/overview.md`](../start/overview.md) describes.

| What a project supplies | What it is, and how to choose it |
|---|---|
| The failure-mode rubric | The shaping-failure recipe, defined in the [prose anti-slop chapter](../domains/prose-anti-slop.md): the recipe family the form section sends shaping failures to (e.g. an anti-slop structural rubric). |

Every chapter's decisions, gathered in one place, are in [`adapting.md`](../adapting.md).

## When to adopt this

- **Evidence** the moment a rule set is big enough to feel like overhead: the unevidenced rules are
  why it does, and the gate is what stops the next one from landing.
- **Form** the first time a "don't do X" rule reads as sound and changes nothing: the sign that X is
  a shaping failure that needed a recipe.
- **Hardening** the first time the same rule is being written a second time because the first was
  ignored: that repetition is the signal to harden, not to restate.
- **The shape** from the first rule written, since it is what lets a later reader check the other
  three.

The thread under all four is the tax: a rule is a standing cost every turn, so each step makes sure
that cost buys something, a real failure prevented, in a form that works, hardened only where
hardening is owed, and written so its reasons survive.

## Related

- [Promises versus mechanisms](../principles/promises-and-mechanisms.md): the three grades a rule is
  held by.
- [Cost hygiene](cost-hygiene.md): the per-turn tax a resident rule pays.
- [Prose anti-slop](../domains/prose-anti-slop.md): the recipe family in practice.
- [Size the ceremony to the change](../principles/size-the-ceremony.md): a rule set that is itself
  written in this shape.
