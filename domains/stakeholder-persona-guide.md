# How to instantiate and dispatch a stakeholder-persona reviewer

> **From a game project.** This chapter came out of one game's work. The method carries
> to any product with this kind of surface; read the examples as one case, not the rule.

> **In one line.** Build a roster of read-only persona reviewers and deploy them in a
> review: when to spawn them, what they may see, how to keep them honest, and what to run
> them on.

**TL;DR**
- A roster of archetypes, each a narrow read-only reviewer, kept apart by concern.
- Three spawn modes: a design review, a sweep before a release, a targeted check.
- A persona sees only the surface its user sees, and not the code.
- An honesty clause, a refuter and a calibration against real feedback keep personas from
  inventing friction.
- A cheap model tier, and one or two persona seats beside the review a change already earns.
- A clear boundary with craft reviewers: a persona asks `would I care?` rather
  than `is it well-built?`.

**Read this when** engagement and UX should be defended in review, beside correctness.
**Big ideas:** [defend the experience in review](../start/overview.md#7-defend-the-experience-in-review)
**Depends on:** [persona template](stakeholder-persona-template.md) (the form each persona fills)

---

Terms used here: a **persona reviewer** is an agent with no write scope that reacts to an artifact as a
specific user archetype would; a **craft reviewer** asks whether the work is well-built; a
**seat** is a role in a review, held by a person or an agent; a **refuter** is a reviewer
told to disprove what it is given; the **synthesizer** is whoever dispatched the reviewers
and reconciles what they report.

This guide is the companion to `stakeholder-persona-template.md`. The template covers how to
author one persona; this guide covers building a roster of them and deploying them in a
review: when to spawn them, what they may see, how to keep them honest, and what to run them
on. The method is project-agnostic, and a project puts its own domain's surfaces wherever the
guide names one. [`implementations.md`](../implementations.md) records that one
implementation runs three persona reviewers with no write scope on its own documents and gate, with no
roster guide for a project's own users; nothing there enforces the rules below, so each is a
promise the synthesizer keeps, as
[promises versus mechanisms](../principles/promises-and-mechanisms.md) grades it.

## The shape of the pattern

A stakeholder-persona reviewer is a read-only agent that reviews an artifact in the
first-person voice of one archetypal user. Two or three run beside the craft reviewers. Craft
reviewers protect quality, and personas protect engagement. The deployment has five moving
parts:

1. **A roster**: one persona per archetype that matters to the product.
2. **A selection rule**: which personas to spawn for a given artifact.
3. **A read scope**: each persona sees only what its user sees.
4. **A refuter pairing**: a check that the persona found real friction, not invented
   friction.
5. **A model and cost tier**: personas are cheap, stable lenses, and are sized so.

## A roster of archetypes, kept apart by concern

One persona is authored, through the template, for each distinct user archetype whose failure
the craft reviewers structurally cannot see. A good roster is a menu, not a committee: all of
it never runs at once.

Archetypes are kept mutually exclusive by concern. Each persona's `What you ignore` section
hands off, by name, to another persona's lane. Some archetypes earn a seat in most products:

| Archetype | Hunts for | Quits when |
|---|---|---|
| **Impatient newcomer** | `What do I do right now?` | Opacity in the first minutes |
| **Power user or optimizer** | Hidden levers, dominant strategies, edge cases | Outcomes feel arbitrary or capped |
| **Returning or lapsed user** | `Where was I?` cues for re-entry | Has to relearn after time away |
| **Completion-driven user** | Legible `have I done everything?` surfaces | Progress is opaque or hidden |
| **Voice- or quality-sensitive user** | Tone, coherence, authenticity | Filler, inconsistency, generic phrasing |
| **Accessibility-dependent user** | Keyboard path, contrast, screen-reader order | A surface is reachable only one way |

The archetypes chosen match the product's actual risk surface. A checkout flow needs the
impatient newcomer and the returning user; a developer API needs the power user and the
voice or quality reviewer; a clinical form needs the accessibility-dependent and
completion-driven users. The roster is the project's to define; the generator is what is
reusable.

### Why it holds

Overlap is where drift breeds. If two personas both review the first-run experience, they
collapse into one generic voice.

### What it gives up

Each archetype on the roster is one more brief to write and keep current.

### When it does not apply

A product whose users share one archetype needs one persona, and no roster.

## Three ways to spawn a persona

- **A design review, the default seat.** Before a design is committed, one or two persona
  seats are added beside the review the change already earns, as
  [size the ceremony to the change](../principles/size-the-ceremony.md) sizes it, each matched
  to what the artifact risks. Both lenses feed the synthesizer.
- **A sweep before a release, recurring and cheap.** Before a release is sealed, two or three
  personas cycle across the surfaces that changed, each matched to its lens. The sweep yields
  a list of friction, triaged into the backlog. It needs no infrastructure and repeats every
  release.
- **A targeted spawn, asymmetric.** When one piece of real user feedback flags a gap in
  perspective, the one matching persona is spawned on the implicated surface. A report that
  something felt arbitrary goes to the power user; a report of bouncing off at once goes to
  the impatient newcomer.

Personas are matched to the artifact under review:

| Artifact under review | Persona seats to add |
|---|---|
| First run or onboarding | Impatient newcomer |
| Mechanics, pricing, levers | Power user or optimizer |
| Content, copy, narrative | Voice- or quality-sensitive user |
| Persistence, accounts, re-entry | Returning user, completion-driven user |
| Identity or personalization | The archetype whose identity is on the line |

### Why it holds

Each mode puts a persona where its lens matches the risk: a design before it is committed, the
changed surfaces before a release, and the one surface a real report points at.

### What it gives up

Each persona seat is one more agent run on the review, and a targeted spawn waits for real
feedback to point at a gap.

### When it does not apply

A change with no user-facing surface, such as an internal refactor, gives a persona nothing
to react to.

## A persona sees only what its user sees

A persona sees only what its real user would see. Every dispatch gives a persona:

- the artifact or surface under review;
- a rendering of it, such as a screenshot, a transcript or a sample output. A visual artifact
  with no rendering cannot be reviewed by a persona, so one is produced first: a persona
  reacting to a description of a screen instead of the screen is guessing;
- at most one design-context document, read once, to calibrate its lens.

And every dispatch withholds the source, the internals, the issue tracker and sibling specs.

### Why it holds

The read scope is what keeps the output valid. The moment a persona reads the source code,
the internals or the other specs, it stops reacting like a user and starts reasoning like a
builder, and its feedback collapses into craft critique.

### What it gives up

A persona has no way to explain the friction it reports, since the internals behind it stay
out of its view, and every visual review waits on a rendering.

### When it does not apply

Where the real user reads the source, as the user of a developer library may, the source is
part of the surface that user sees, and the persona gets what that user would read.

## The honesty clause

Every brief's output format ends with what worked for the persona, and a line against
manufacturing friction. The clause is enforced in reading: a persona that never credits
anything is miscalibrated.

### Why it holds

A persona that always finds friction is noise. The signal is a persona with a strong,
specific perspective that lands on a surface and reports that it is fine for that audience.

### What it gives up

Each review spends part of its output on what worked.

### When it does not apply

The clause guards a review that hunts for friction. The refuter's pass hunts for the opposite,
whether a friction is real, and needs no such clause.

## The refuter pairing

Concurring opinions are not averaged; a refuter is paired with the finding. After a persona
reports friction, a second pass tests whether the friction survives: a skeptic, or the
persona re-run and told to prove that the friction is not real for its archetype.

### Why it holds

Friction that survives a refutation is real, and friction that evaporates was invented. That
test matters more than a second concurring persona.

### What it gives up

Every reported friction costs a second pass before it is trusted.

### When it does not apply

A friction real users have already reported needs no refuter: the report is the ground truth.

## Calibration against ground truth

Before a persona is trusted as a standing review seat, it is calibrated. It runs against a
surface where real user feedback is already in hand, and is scored on two axes:

- **Hit rate**: did it surface at least one friction real users actually reported?
- **Noise rate**: did it invent friction no real user reported and the team had not already
  flagged?

A persona that fails calibration twice gets its brief rewritten or retired. The roster is not
sacred.

### Why it holds

Persona output is unfalsifiable inside a single review, so the check has to come from
outside it, from what real users did report.

### What it gives up

Calibration needs a surface with real user feedback already in hand. A new product has none,
so its personas run uncalibrated until it does.

### When it does not apply

A persona run once, on one surface, and given no standing seat, is not calibrated first.

## A cheap tier, sized to the review

Personas take a mid or economy model tier by default, and the top tiers are kept for the
synthesis and for the craft reviewers who reason across the whole change. A specific
persona's tier is raised only if its output is visibly weak. Each role's tier is set as
[multi-agent coordination](../practice/multi-agent-coordination.md) describes.

A persona has no write scope, so it produces findings, not edits, and running several at once
carries no shared-state hazard. Cost is then the only limit, and the number of personas
follows the review: one or two persona seats beside the review the change already earns, more
where the artifact's risk calls for them.

### Why it holds

Personas are stable, narrow lenses, not deep reasoners. Holding a fixed archetype and reacting
to a surface is a mid-tier task, and does not need the most capable, most expensive model.

### What it gives up

A persona on a cheap tier can return weaker output, which shows when someone reads it,
and its upgrade waits until then.

### When it does not apply

A project with one model tier has no tier to choose, and the number of personas is set by cost
alone.

## The boundary with craft reviewers

When a persona and a craft reviewer review the same artifact:

- **The craft reviewer owns quality questions**: is this layout right, is the voice
  consistent, do the numbers add up?
- **The persona owns engagement questions**: `would I read this?`, `would I push this lever?`,
  `would I quit here?`
- **The synthesizer reconciles the two.** The persona is never overruled as a user, since it
  reported a real reaction.

A persona has no write scope. If its reaction implies a change, the synthesizer routes that
change to whoever owns the surface. The persona's job ends at the honest reaction.

### Why it holds

Disagreement is signal. A persona finding friction the craft reviewer judged acceptable is
exactly the gap the persona exists to catch.

### What it gives up

The synthesizer carries the work of reconciling two kinds of verdict, and of routing each
change a reaction implies to the surface's owner.

### When it does not apply

A review with no craft reviewer beside the persona has no boundary to draw, though the persona
still proposes no fixes.

## Checklist: instantiating a persona from scratch

1. Identify an archetype whose failure the craft reviewers miss.
2. Confirm it does not overlap an existing persona's lane, by checking `What you ignore`
   across the roster.
3. Fill every placeholder in `stakeholder-persona-template.md`: a specific axiology, a vivid
   backstory, concrete quit triggers.
4. Decide between one pass and two (does this archetype meet the artifact at more than one
   moment of its journey?).
5. Set the model tier (mid or economy by default) and read-only tooling, as the harness
   allows.
6. Validate by re-deriving a persona already trusted (see the template's appendix): if the
   template fails to reproduce it, a placeholder is missing.
7. Calibrate against a surface with known real-user feedback before granting it a standing
   review seat.

## Related

- [Persona template](stakeholder-persona-template.md): the form each persona fills.
- [Size the ceremony to the change](../principles/size-the-ceremony.md): how large the review
  is that the persona seats join.
- [Review stances](../practice/review-stances.md): the craft and adversarial stances beside
  the personas.
