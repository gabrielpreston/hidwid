# Frontend anti-slop: look before changing, and know the model's default

> **From a game project.** This chapter came out of one game's work. The method carries
> to any product with this kind of surface; read the examples as one case, not the rule.

> **In one line.** Keep agent-produced UI from converging on the model's competent,
> on-distribution default, by breaking that default and making every visible change a
> looked-at one.

**TL;DR**
- Name the model's house default, and give exact values rather than adjectives, so the
  default does not take the look back.
- Split the font policy by surface: a distinctive display face, a legible body chain.
- Capture a UI before its first edit, and again before the work is reported done.
- Polish in a loop with a fixed rubric and a hard cap on cycles.
- A throwaway agent reads the pixels and returns a one-line verdict, so the lead never holds
  the images.

**Read this when** an agent is producing user-facing UI that should not look generated.
**Big ideas:** [defend the experience in review](../start/overview.md#7-defend-the-experience-in-review)

---

Terms used here: the **merge gate** is the set of checks a change must pass to land, as
[the gate is the product](../principles/gate-is-the-product.md) defines it; the **lead** is
the agent session that drives the work and dispatches the others; a **subagent** is an agent
the lead dispatches for one task, whose context is discarded when it returns; the **house
default** is the look a model converges on when nothing tells it otherwise.

This chapter covers how agent-produced UI is kept off a generic, designed-by-committee look,
and how every user-visible change is made a looked-at one rather than a blind one. A capable
model, left to its own judgement, produces interface work that is competent, plausible and
on-distribution, and that is the problem: the work looks intentional while being the average
of everything the model has seen. The defences below break the default and force
observation, so that the pixels that ship are ones someone, or some process, evaluated.

The method is project-agnostic, drawn from a working implementation. A project supplies its
own values, such as its palette direction, its font names and the viewports it captures;
[What a project supplies](#what-a-project-supplies) collects them near the end, and
[What to strip](#what-to-strip) lists what to leave behind from any source project, so that
its look is not inherited by accident. No tool in [`implementations.md`](../implementations.md)
implements this chapter, so each rule here is a promise the author of a change and its
reviewer keep, as [promises versus mechanisms](../principles/promises-and-mechanisms.md)
grades it.

It is the user-facing companion to the
[engineering-discipline chapter](../practice/engineering-discipline.md), which turns
correctness norms into checks the merge gate runs, such as lint, types, tests and layer
boundaries. This chapter covers the one class of change those checks cannot catch: a UI that
compiles, passes every test, and still looks generic or has quietly regressed. Visual quality
has no green check; it has a disciplined looking loop instead. The engineering chapter says
what must hold for a change to land, and this one says what must be looked at before a UI
change ships.

## Why this shape

Four observations drive the ideas below.

1. **A model's weak point is its own house style.** Anti-slop guidance written against an
   older model forbids that model's tells, such as a named sans-serif or a particular
   gradient. The model in use now has a different default, and a checklist of yesterday's
   tells gives no protection against it. The current default also tends to look deliberate,
   so it passes a casual review. Anti-slop has to be relative to the model, and the levers
   that work are concrete, not prohibitive.
2. **The merge gate is blind to appearance.** Lint, types and tests check behavior and
   structure. None of them can tell that a layout got denser, a hierarchy inverted, or a
   high-impact moment was flattened. The instrument for visual regression is a person or an
   agent reading the before and the after, so the looking has to be a required step, not a
   hoped-for habit.
3. **Iteration without a stop condition burns budget for less and less return.** A capture,
   edit and recapture loop is the right shape for visual polish, but it has no natural end:
   there is always one more nitpick. It needs a hard cap on cycles, so that it ends and hands
   the unresolved calls back to a human.
4. **Verification is expensive in the wrong context.** Reading full-page images into the
   lead's context to answer "does this look right?" is among the most wasteful things a UI
   session does. The answer is one word, but the image costs thousands of tokens and stays in
   the lead's working set. The verdict belongs in a throwaway context that returns a string.

Each idea below applies one move: the model observes rather than assumes, and each
observation is made where it is cheapest.

## Name the model's default, and specify against it

Generic anti-slop guidance is usually a blocklist: avoid these overused fonts, this clichéd
gradient, these predictable layouts. The list was written against one model's distribution.
The model in use has its own distribution, and so its own tells: a preferred background
warmth, a default display face, a signature accent color, a habitual layout rhythm. A
blocklist of the previous model's tells does not constrain the current model at all. The
model avoids the banned items and lands on its own default, which the list never named. That
default also tends to look intentionally designed: a coherent, tasteful, generic style with
nothing broken or cheap about it. It survives a casual "looks fine" review, which is the
moment slop ships.

So the house default is discovered and named, and the look is specified against it in
concrete terms.

- **Specify the values.** Background and accent as literal color tokens, display and body
  faces by name, spacing and density targets in real units. A capable model follows a
  concrete spec closely, and every degree of freedom left to judgement is one the default
  reclaims.
- **Propose, then pick.** For a new surface with no settled direction, the agent proposes
  three or four distinct directions, each a one-line rationale with its concrete tokens
  (background, accent, type pairing). A human picks one, and the agent builds only that.
  Generating candidates that really differ breaks the pull toward one default, and the
  human's pick supplies the taste the model lacks.
- **Specify a direction that resembles the default.** When a project's own direction happens
  to resemble the model's default, it is specified, never implied. A direction left to
  judgement is rebuilt as the generic default and read as deliberate. The live token source
  is cited as ground truth, so the model does not re-derive the look from an adjective.
- **Carry a short, model-current anti-slop block.** It bans the current model's actual tells,
  asks for a committed palette of one dominant color and an accent over a timid, evenly
  spread one, keeps motion for a few high-impact moments, and builds atmosphere rather than
  defaulting to flat fills. Carried in any UI-producing agent's brief, it sets a floor. The
  warning about the house default is the higher-signal half: when the block and the warning
  compete for space, the warning stays.

### Why it holds

An instruction to avoid the default palette, or to make the work less generic, does not
produce variety; it produces a different fixed default. A negative, directional instruction
pushes the model from one attractor to another and never off attractors entirely. A concrete
value leaves the default nothing to fill, and a set of candidates that differ leaves it no
single answer to fall into. The block is re-audited whenever the model tier changes, because
a stale block is worse than none: it creates false confidence.

### What it gives up

Every exact value is a decision someone makes before the build starts, and each new surface
costs a human pick among the proposals. The block and the warning go stale with the model
tier, so each tier change costs a re-audit and a fresh look at what the new default is.

### When it does not apply

Where no model produces user-facing UI, there is no house default to break. A direction
already pinned to exact tokens leaves the default little to reclaim, so the warning matters
less there, though the block still sets a floor.

## Split the font policy by surface

Anti-slop guidance that says to avoid system fonts is right for display surfaces and wrong
for body surfaces. So the ban is split by surface class.

| Surface class | Examples | Font policy |
|---|---|---|
| **Display** | titles, headings, modal and section headers, narrative prose blocks, high-impact lines | The anti-slop ban applies in full: a distinctive, chosen face, no generic default sans. |
| **Body and data** | paragraphs, table cells, numeric data, tooltips, form inputs, dense rows | Relaxed to a reading-optimized fallback chain for legibility: the platform's serif or reading stack is preferred over a generic `system-ui` or `sans-serif` keyword, and nothing is overridden into something less legible for the sake of distinctiveness. |

The split is applied at design time; no linter checks it. The tie-breaker for an ambiguous
surface is what a reader looks at for more than a few seconds at a time. If that is the text
itself, the surface is body or data, and legibility wins.

### Why it holds

System fonts are the operating system's reading-optimized choice for long-form and dense
text. Overriding them everywhere trades legibility for distinctiveness on surfaces that gain
nothing from it, an accessibility regression dressed as a design choice.

### What it gives up

A product carries two type policies instead of one, and its body text looks like any other
product's text on the same platform.

### When it does not apply

A product with no long-form or dense text has only display surfaces, and the split reduces to
the full ban.

## Look at the pixels before changing them

Before the first edit to a user-facing UI file in a session or task, the before-state is
captured and analyzed. The looking is a required step that precedes the first edit, not a
review done afterward.

A change is user-facing when someone returning to the product would notice the difference
within about 30 seconds of use: component swaps, layout shifts (a list to a grid, a route to a
modal), color, hierarchy and token changes, copy rewrites that change density or hierarchy,
new panels or affordances.

The protocol has five steps.

1. **Run the app** against a seeded state that surfaces the affected screens, with whatever
   test or development bridge injects fixture state deterministically.
2. **Capture the before-state.** A structural snapshot, such as an accessibility-tree
   snapshot, answers any functional question (is the element present, is its role right, does
   keyboard navigation work) far more cheaply than an image. A screenshot is spent only on a
   question that needs visual judgement: layout, color, hierarchy. A design comparison
   captures the relevant set of viewports, and both themes when a color, contrast or
   hierarchy decision is in scope.
3. **Read each capture and write a sentence or two of notes**: what works now that the change
   must preserve, what is weak that the change is meant to fix, and anything the pixels show
   that the spec did not mention.
4. **Keep the evidence out of the repository**, in a scratch or temporary path. Before and
   after captures are session evidence, not committed assets.
5. **Then edit.** After the change, recapture at the same viewports and themes and compare,
   before the work is reported complete.

One check carries to any stack. When a capture after a change looks identical to the one
before it and the hot reload may never have fired, the served asset is checked against disk
before the pixels are trusted: the transformed source is fetched from the development server
and the edit confirmed in it. A stale transform or a caching layer can make a real change
invisible and send a session chasing a phantom. Restarting the development server is the
instant stopgap; confirming that the served bytes changed is the definitive check.

### Why it holds

UI is a first-class concern. Editing it blind destroys the honest before-and-after
comparison and quietly flattens informed choices into "looks fine". The capture after the
change catches the regressions the test suite cannot measure, such as a hierarchy inversion,
a lost high-impact moment or an accidental density spike, and it does so before the work is
reported done rather than after.

### What it gives up

Each UI task pays for running the app and capturing it before the first edit, and a
refactor that might move pixels pays a capture, a change, a recapture and a diff to prove it
did not.

### When it does not apply

A change is not user-facing when its rendered output is pixel-identical (a pure refactor, a
file move, a type-only edit), when it touches only tests or fixtures, or when it is data that
flows through an existing, unchanged render path. When it is unclear whether a refactor is
pixel-identical, the capture settles it.

## Iterate in a bounded loop

When a surface needs polish rather than a single specified change, the work runs as a closed
loop: capture, evaluate against a rubric, edit, recapture, evaluate again, ending with a
verification pass over several viewports and themes.

- **Evaluate against an explicit rubric.** Each pass is scored on the same named dimensions
  (hierarchy, semantic color, density and scannability, touch ergonomics, text quality,
  aesthetic alignment, motion and feedback), and each finding is tagged by severity.
- **Use the cheap instrument first.** Structure is re-checked with an accessibility-tree
  snapshot every cycle, and a screenshot is spent only when a visual finding, such as color
  or aesthetics, needs the pixels. Most cycles resolve on the structural check alone.
- **Cap the cycles hard.** The loop has a maximum number of edit cycles, a small number;
  three is a sound default. Responsive fixes found during the final verification pass are
  scoped repairs, not new cycles, and get a small bound of their own.

The loop ends in a structured report: what was evaluated, the finding counts per cycle, what
was resolved and by which change, what remains (with severity and reason), and a table of
viewports by themes verified. The report lets a human ratify or override the result without
re-running the loop.

### Why it holds

A fixed rubric makes "better" falsifiable and keeps successive passes comparable, where a
judgement by feel does neither. The cap turns an open-ended polish loop into a process that
ends.

### What it gives up

The loop can stop with high-severity findings still open. When it does, it stops, reports
them and lets a human decide, rather than entering another cycle, so those findings wait on
the human.

### When it does not apply

A single specified change needs no loop: it gets the before and after captures of the
previous idea and nothing more.

## Keep verification out of the lead's context

The lead is the most expensive place to answer a visual yes-or-no question, and the most
harmful to fill. Reading a full-page image into it to confirm that a border renders at mobile
width costs thousands of tokens for a one-word answer, and the image stays in the lead's
working set for the rest of the session.

So a verification verdict is produced in a throwaway context and returned as a string. A
disposable subagent, in its own isolated workspace if it needs to run the app, captures,
reads, judges and returns one line: "contrast passes", "border missing at mobile" or
"looks correct". The lead receives the verdict, never the pixels, and the subagent's context
is discarded. The structural snapshot comes first here too: if an accessibility-tree assertion
answers the question, no screenshot is taken at all.

### Why it holds

It is the visual case of a general rule for agent work: large intermediate results stay out
of the lead, and only conclusions flow up to it.

### What it gives up

Each verdict costs a subagent run, and the lead acts on a one-line verdict about pixels it
did not see.

### When it does not apply

A regression that is truly ambiguous, where a human must make a design call, is the
exception. A single targeted crop, not a full-page image, may then be read into the lead's
context, because the cost buys a judgement nothing else can make. A spot-check that a
one-word verdict would settle never qualifies.

## What a project supplies

The token source and the house default come from the project's design tokens and from what
its model produces unprompted; an agent can read the first straight from the project, per
[`start/overview.md`](../start/overview.md).

| What a project supplies | What it is, and how to choose it |
|---|---|
| The anti-slop block | A short, model-current instruction banning today's actual tells, re-audited each time the model tier changes. |
| The house default | Whatever the current model converges on unprompted: discovered, then warned against by name. One model tier's, undated here, was a warm cream background, a serif display face and a terracotta accent; like the anti-slop block, it is re-audited whenever the model tier changes. |
| The token source | The authoritative, concrete source of palette and type tokens, such as a live CSS variable ramp, which the model cites rather than reconstructs. |
| The display font and body font chain | The two-surface type policy: a distinctive display face, and a reading-optimized fallback chain for body and data. |
| The user-facing threshold | The project's own test for what counts as a user-visible change (this chapter's default: someone returning to the product would notice within about 30 seconds). |
| How the app is run | However the project launches a seeded instance of the running product. |
| The fixture bridge | A deterministic way to inject state, such as an in-page test bridge or seed parameters in the URL. |
| The viewport set | The viewports the audience actually uses (for example desktop 1920×1080 and mobile 390×844 for design comparison, plus a mid-size one such as 768×1024 for visual-regression baselines, which are a separate artifact). |
| The theme set | The themes the product ships (for example light and dark). |
| The snapshot and screenshot tools | A cheap structural capture (an accessibility-tree snapshot) and an expensive visual one (an image capture). |
| The scratch path | Any location outside the repository for the before and after evidence. |
| The rubric | Named, severity-tagged evaluation dimensions (the bounded loop lists seven). |
| The cycle cap | A hard ceiling on iterations before the loop hands back to a human (default 3 edit cycles). |
| The verdict subagent | A disposable verification context that returns a string, not pixels. |
| The stale-transform check | A way to confirm the served bytes reflect disk when a change looks invisible (fetch the development server's transformed source; restart it as the stopgap). |

Every chapter's decisions, gathered in one place, are in [`adapting.md`](../adapting.md).

## What to strip

This chapter is the method. A source project's expression does not carry over: from whatever
project a mechanism is lifted, these stay behind, replaced by the project's own where this
chapter asks for one.

- **A specific palette direction.** A source project's look is its expression. If it happens
  to coincide with its model's generic default, that is why the source had to specify it
  rather than imply it. A project supplies its own house-default warning and token source.
- **Genre or IP visual-vocabulary clauses**, such as a ban on one recognizable system's
  iconography and pastiche. The discipline carries: a project invents its own visual grammar
  rather than borrowing a recognizable one. A specific banned vocabulary belongs to its
  source's domain.
- **Named token systems and design-artifact references**, such as specific CSS variable names
  or redesign handoff documents. The token source points at the project's own authoritative
  tokens.
- **Concrete tooling nouns**, such as port scripts, particular screenshot tools or exact
  temporary paths. These are how the app is run, the screenshot tool and the scratch path,
  each filled with the project's own equivalent.

## Where to start

A project that adopts one idea first takes the first: naming the house default is the
cheapest defence, and the one most likely to be skipped because the default looks fine.
Looking before a change follows as soon as a silent visual regression would matter, which for
a product with users is nearly always. The bounded loop comes in when polish is delegated to
an agent that has to converge, and the verdict subagent the first time a session's cost is
dominated by reading images to answer questions a string could answer.

## Related

- [Prose anti-slop](prose-anti-slop.md): the same defence for agent-produced text.
- [Engineering discipline](../practice/engineering-discipline.md): the checks the merge gate
  runs, and in what order.
- [The gate is the product](../principles/gate-is-the-product.md): what the merge gate is,
  and what it cannot see.
