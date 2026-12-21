# Prose anti-slop: name the failure modes, read before writing

> **From a game project.** This chapter came out of one game's work. The method carries
> to any product with this kind of surface; read the examples as one case, not the rule.

> **In one line.** Keep agent-produced prose from converging on the model's competent,
> profound-sounding default, by naming the structural ways generated text fails and making
> every authored surface a read-aloud one.

**TL;DR**
- A rubric of structural failure modes, which outlasts model generations.
- A dated appendix of overused words and tics, quarantined and re-audited each model tier.
- A read-aloud pass that names the empty clause before the edit, not after.
- A per-voice calibration, so the rubric does not flatten registers that differ on purpose.
- A reader and a critic for a substantive batch, as two stances.

**Read this when** an agent is producing user-facing prose that should not read as
generated.
**Big ideas:** [defend the experience in review](../start/overview.md#7-defend-the-experience-in-review)

---

Terms used here: the **merge gate** is the set of checks a change must pass to land, as
[the gate is the product](../principles/gate-is-the-product.md) defines it; a **voice** is
one register a product ships, such as a terse status line or an expansive narrative; a
**seat** is a role in a review, held by a person or an agent.

This is the prose companion to the [frontend anti-slop chapter](./frontend-anti-slop.md).
That chapter keeps agent-produced UI off the model's house style; this one keeps
agent-produced text off it. The premise is the same: a capable model, left to its own
judgement, writes prose that is competent, plausible and on-distribution, and that is the
problem. It reads as intentional while being the average of everything the model has seen,
and its most recognizable tell is the clause that sounds profound and says nothing concrete.

The merge gate cannot catch this. Lint, types and tests check behavior, and none of them can
tell that a sentence performs insight without carrying any. Prose quality has no green
check; it has a disciplined reading loop instead, the way visual quality has a looking loop.
No tool in [`implementations.md`](../implementations.md) implements this chapter, so each
rule here is a promise the author of a change and its reviewer keep, as
[promises versus mechanisms](../principles/promises-and-mechanisms.md) grades it.

A project supplies its own values, such as its voice names and its banned words;
[What a project supplies](#what-a-project-supplies) collects them, and
[What to strip](#what-to-strip) lists the source project's expression, so that it is not
inherited by accident.

## Why this shape

Three observations drive the ideas below.

1. **The tell is structural, and the reflex is a wordlist.** The instinct is to ban `delve`,
   ban the em dash, ban `tapestry`. Those lists are real, but they go stale fast (a model
   generation later the words have moved), and they create false confidence: text with none
   of the banned words can still be pure slop. The durable contract is the shape of the
   failure, such as an empty aphorism or a manufactured triad. It survives across model
   versions because it is how the model reasons about good writing, rather than which tokens
   it happened to pick.
2. **A failure mode on one surface is the correct register on another.** A flat, uniform
   cadence is a tell in literary prose and exactly right in a terse status line. A rubric
   applied uniformly "fixes" the surfaces that were already correct, so it is calibrated per
   voice, naming where each failure mode is in force and where it is the intended register.
3. **The cure can become its own tell.** Faked humanness, such as forced typos, false
   uncertainty or performed casualness, reads as generated as fast as the profundity it
   replaced. Over-correction is slop in another form. The fix is concreteness and honest
   cadence, never manufactured imperfection.

## The structural failure modes are the durable rubric

The failure modes are named once and applied everywhere prose is authored. Each gets a
one-line definition and the lever that cures it. Each is scored pass or fail; severity tiers
would over-engineer a rubric whose first mode nearly always ends in a cut.

The set that has proven durable:

- **Empty aphorism, or false profundity.** A clause that performs insight with no concrete
  referent, and the signature tell. Lever: swap the abstraction for the event, and if the
  referent has no name, cut the clause. The test is `what does that even mean?`; if the
  writer has no concrete answer, neither does the reader.
- **Strained impact diction.** Reaching verbs (`surfaces`, `settles`, `curates`, `weaves`)
  where a plain one (`appears`, `lands`, `picks`, `lists`) is honest. Lever: a verb that
  would sound odd said about an ordinary morning is downgraded.
- **False antithesis, or a manufactured triad.** A `not X but Y` where there was never an X,
  or a rule of three built for rhythm rather than content. Lever: collapse it, and state the
  fact once. A real list of requirements is not a triad.
- **Decorative metaphor.** Imagery the reader must decode back to a literal that was shorter.
  Lever: if translating the image into plain words takes more words, cut it.
- **Machine-flat cadence.** Uniform sentence length, every clause the same weight, no short
  sentences. Lever: a short sentence after a long one. Read aloud, a passage with no pause
  for breath needs its lengths varied.
- **An abstract category for a concrete scene.** A category noun, such as
  `resilience in the face of adversity`, standing in for the event that earned it. Lever:
  replace the category noun with the specific event.

The last mode pulls the same way as a project's own rule against borrowed names, where it has
one: where a concrete place or thing is needed, it is invented rather than replaced by a
generic abstraction. Both push toward a specific noun the project owns.

### Why it holds

A wordlist names the tokens one model happened to pick, and the shapes above are how a model
reasons about good writing, so they hold when the tokens move.

### What it gives up

A structural mode takes judgement to spot, where a wordlist can be matched by a search, so
the rubric costs a reader's attention on every surface it covers.

### When it does not apply

Text no reader of the product sees, such as a log line or an internal note, has no register
to defend, and the rubric is not run on it.

## Quarantine the lexical tells in a dated appendix

A wordlist still earns a place, as an appendix marked to be re-audited each model tier and
never as the contract. It holds the current model's actual lexical tells: overused words
(the banned words), punctuation habits (the banned tics, such as one model's em dash or
triple-colon reflex), and formulas for openings and closings. The list is dated. When the
model tier changes, it is re-audited the same way a visual anti-slop block is.

The structural core is permanent and the lexical appendix is perishable. Both are carried,
and the perishable half never stands in for the durable one.

### Why it holds

A stale list is worse than no list, because text that passes it feels checked.

### What it gives up

The list costs a date and a re-audit at every change of model tier, and between audits it
lags whatever the current model has moved to.

### When it does not apply

Where the prose comes from people rather than from a model, a list of one model's tells has
nothing to track.

## Read the draft aloud before editing it

Prose has no screenshot, so the look is a read. Before a prose surface is authored or
committed, it is read through and any empty clause is named before the edit. For each
sentence: does it name a real thing that happened, or is it an empty aphorism or an abstract
category? Is every verb one a writer would use unselfconsciously? Do the lengths vary? This
is the prose version of capturing the before-state of a UI: a required look that precedes the
edit, not a review added after it.

The pass is embedded where the authoring happens, about one paragraph of obligation, and is
not spun into a separate document of its own: a dedicated file would be ritual with no
mechanism behind it.

### Why it holds

It costs a minute and catches most failure modes on sight.

### What it gives up

That minute is spent on every surface before its edit, and the pass depends on the
reader's ear on that read.

### When it does not apply

Text that is not authored prose, such as generated data or a quoted source, is read for
accuracy rather than for voice.

## Calibrate the rubric per voice

One rubric is applied through a per-voice lens. For each voice the product ships (a terse
status register, an expansive narrative register, an instructional register), the
calibration states which failure modes are in force and which are the correct register. A
reviewer then never "fixes" a flat status line into florid prose, and never lets a florid
paragraph hide behind "that is just the voice".

### Why it holds

A failure mode on one surface is the correct register on another, so a rubric applied
uniformly breaks the surfaces that were already right.

### What it gives up

Each voice the product ships needs its own line in the calibration, and a reviewer has to
know which voice a surface is in before scoring it.

### When it does not apply

A product that ships one voice has nothing to calibrate, and the rubric applies as written.

## A reader and a critic for a substantive batch

Review weight scales with stakes. A trivial single-line tweak leans on the rubric the
authoring agent already carries. A substantive batch, such as a new pool of prose, a template
addition or a corpus page, earns a dedicated review pass with two distinct stances: a reader
(did it land, does the voice hold) and a critic (find the empty clauses, against the rubric).

### Why it holds

The two are different jobs, and one seat cannot do both, because the reader's immersion is
exactly what the critic must suspend.

### What it gives up

A substantive batch costs two review passes instead of one.

### When it does not apply

The trivial tweak above gets no dedicated pass; the rubric alone covers it.

## What a project supplies

Naming the voices and the agent that authors the prose is the kind of work the agent pass in
[`start/overview.md`](../start/overview.md) handles.

| What a project supplies | What it is, and how to choose it |
|---|---|
| The failure modes | The durable structural rubric: the shapes generated text fails in, independent of model version (the six above are a starting set). |
| The banned words and tics | The perishable lexical appendix of the current model's overused words and punctuation reflexes, dated and re-audited each model tier. |
| The voices | The registers the product ships (for example terse status, narrative, instructional), each with its own in-force and relaxed failure modes. |
| The reader and critic seats | The two review stances, a check of immersion and an adversarial hunt for slop, such as a persona reader beside a critic in the review. |
| The authoring agent | Whichever agent owns user-facing prose and inherits the rubric as part of that ownership, citing it by path. |
| The generation and critic tiers | The split of model tiers: a cheap tier for routine generation, one step up for the pass that checks against the rubric. |

Every chapter's decisions, gathered in one place, are in [`adapting.md`](../adapting.md).

## What to strip

This chapter is the method. The source project's expression does not carry over:

- **The specific examples.** Examples written in a source project's nouns and voices stay
  behind. The failure mode carries; the examples are rewritten in the project's own
  surfaces, because an example teaches only in a register the project's authors actually
  write.
- **The voice roster.** A project's particular set of registers, and which failure mode each
  relaxes, is its own taxonomy. The per-voice calibration carries; the table is built anew.
- **The lexical appendix contents.** Today's banned words are model-current and carry the
  source project's flavor. The discipline (quarantine, date, re-audit) carries; the wordlist
  does not.
- **A rule against borrowed names.** A project that has one keeps its own reserved-name
  table. The concrete-over-abstract lever points at that table and does not contain it.

## Where to start

A project that adopts one idea first takes the structural rubric, the moment a model writes
any user-facing prose for it: it is the cheapest defence, and the one most likely to be
skipped, because the default reads fine. The lexical appendix comes beside it and never
instead of it. The read-aloud pass follows as soon as prose ships to readers who would notice
it feeling generated, which for a text-forward product is nearly always. The per-voice
calibration and the reader and critic come in when prose is authored in more than one
register, or in batches large enough that a silent regression would matter.

## Related

- [Frontend anti-slop](frontend-anti-slop.md): the same defence for agent-produced UI.
- [Review stances](../practice/review-stances.md): what to ask each reviewer.
- [The gate is the product](../principles/gate-is-the-product.md): what the merge gate is,
  and what it does not see.
