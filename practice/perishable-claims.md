# Perishable claims: dating what was measured, so a scan can say what went stale

> **In one line.** Claims about a harness and a model are measurements that go stale: tag each
> one with what was measured, when, and against which version, and let a scan report which
> standing claims are now pinned behind a version nobody re-checked.

**TL;DR**
- A claim about tool or model behaviour is a measurement, not a fact. It is stored with its
  provenance: family, version, date.
- A scan reads those markers, compares them with the version running now, and reports the
  standing claims pinned behind it. That report is the obligation.
- Two honest discharges, and no third: re-measure, or append an explicit not-re-run
  disclosure. A disclosure is a true record, not a silencer.
- Re-dating is not re-verifying. A version bump that moves a claim's date without probing it
  again manufactures false confidence, and is the failure this mechanism exists to make
  visible.
- Dated records are tagged as records when they are written: history is not an obligation,
  but it looks like one once it ages.
- An agent's own notes carry claims too: what a note names is checked before anyone acts on it.
- Unparseable markers should be reported and never gated on: a malformed comment must not
  block unrelated work.

**Read this when** documentation asserts something about a tool's behaviour, a model's
characteristics or a platform's limits, and is expected to outlive the version it was measured
at.
**Big ideas:** [mechanical enforcement over habit](../start/overview.md#5-mechanical-enforcement-over-habit) · [judgement stays human](../start/overview.md#1-judgement-stays-human-typing-goes-to-agents)
**Depends on:** [measurement discipline](measurement-discipline.md) (how to make the measurement trustworthy in the first place) · [rule-authoring](rule-authoring.md) (a rule built on a stale claim enforces the wrong thing, confidently)

---

Terms used here: the **harness** is the agent runtime a project's sessions run in, with its
hooks and settings; the **gate**, or merge gate, is the set of checks a change has to pass to
land on the trunk; a **family** is the thing whose version a claim depends on, such as the
harness, the model tier or the platform.

Documentation about a system ages well. Documentation about a tool's behaviour does not: it is
a snapshot of an experiment, and the experiment's conditions move underneath it without any
edit to the file.

Two kinds of claim go stale fastest.

- **Harness behaviour.** Which hook events fire, what a spawn type receives, whether a flag is
  honoured, what a concurrency cap actually bounds. Each was true when someone probed it, and
  each is a plausible casualty of the next release.
- **Model behaviour.** How a model responds to an effort setting, whether asking for "only
  serious findings" raises or lowers recall, how literally it reads a scope instruction. These
  claims steer prompts and budgets, and a change of model tier that nothing in the repository
  announces invalidates them silently.

The damage is not that a claim goes stale. It is that a stale claim reads the same as a fresh
one. Both are confident declarative prose in a trusted file, and a reader has no way to tell
that one was measured against a version three releases back.

A project supplies the family and the version probe, however it reads the version running now.
What hidwid-tools, one implementation of this method, does for this chapter is mapped in
[`implementations.md`](../implementations.md).

## Why this shape

The two obvious fixes both fail.

"Re-check the docs periodically" fails because nothing triggers it. Nothing surfaces when a
claim ages, so the review happens when someone remembers, which is after the claim has misled a
decision.

"Delete claims that might be stale" fails harder. These claims are expensive, each one a probe
someone designed and ran, and most of them are still true. A policy that discards them on
suspicion throws away the most useful content in the documentation to avoid a risk it could
have measured instead.

The approach that works keeps the claim, attaches its provenance, and makes staleness a
property a scan can query. The claim stays where it does its job, and a scan answers "which of
these were measured against something older than what is running?" That question has a
mechanical answer, and a mechanical answer can be put in front of someone at session start,
the one trigger that reliably fires.

## The marker beside the claim

Next to the claim, in a comment the renderer ignores, a marker records what was measured, when,
against which version, and how:

```
<!-- <family>-calibration: <tool/model> <version>, measured <date> via <how> — <what the probe showed>; re-verify on a version bump -->
```

Four properties earn their place.

- **Beside the claim, not in a central registry.** A registry drifts from the prose it
  describes; a comment on the same line does not, and it survives a file move.
- **It names the probe, not just the result.** "Measured via binary string extraction" or
  "measured by reading the live tool surface" tells the next reader how to repeat it, which is
  the difference between an hour of re-verification and a fresh research task.
- **It carries a version, not a date alone.** A date says the claim is old. A version says
  whether old matters, which is the real question.
- **It is machine-readable enough to scan and prose enough to read.** One regular expression
  finds them all, and a person reading the file learns something from it.

A useful scan reads the running version through the version probe, compares each marker with
it, and sorts the results rather than reporting "N markers, M stale":

| Class | Meaning | Obligation |
|---|---|---|
| **standing, pinned behind** | A live claim measured against an older version | **Yes**: this is the report's payload |
| **disclosed-stale** | Pinned behind, but explicitly marked not-re-run | No: already honest |
| **fresh** | Measured at the current version | No |
| **historical record** | Dated findings from a past round; history, not a standing claim | No |
| **exempt** | Not version-perishable | No |
| **unparseable** | Malformed marker | Report only, as below |

### Why it holds

The version on the marker turns "is this still true?" into a comparison a program can make. A
comparison can run every session; a person's memory of what was measured cannot be relied on
to.

### When it does not apply

Documentation about the project's own system ages well, as above. A claim that is not
version-perishable is exempt.

## A standing claim, or a record

The distinction that does the work is standing claim versus record. A sentence saying "the cap
is per-process with no depth parameter" is a standing claim: something depends on it being
true now. A section headed "Round 7 findings, measured 2026-03-02" is a record: it was accurate
on its date and makes no present-tense assertion. Both age. The first alone creates an
obligation.

Records are tagged as records the day they are written. A round record is history from the
moment it is committed, but it looks like a standing claim once it is a few versions old, so
the classification is applied at authoring time, by the person who knows which it is, and not
inferred later by someone reading it cold.

The notes an agent keeps between sessions carry claims too. A note that names a file, a
function, a flag, a command or a verb is checked against the thing it names before anyone acts
on it, and a note that claims the state of a work item or a commit counts as well. If the thing
moved, the note is corrected in the same turn; if it is gone, the note is removed, or cut down
to the lesson that survives without it. A note cites what it relies on, so the next reader can
check it. All of this is a promise the agent keeps, as
[promises versus mechanisms](../principles/promises-and-mechanisms.md) grades it.

### Why it holds

History is not an obligation, but it looks like one once it ages, and the person writing a
section is the one who knows which of the two it is.

## The two honest discharges

When the scan puts a pinned claim in front of someone, there are two legitimate responses.

- **Re-measure.** Re-run the probe the marker names, and update the version and the date. If
  the behaviour changed, a real defect has been caught, likely one that has been steering
  decisions for a while.
- **Disclose.** Append an explicit not-re-run clause to the marker. This is a true record ("this
  was measured at version X, the tier moved to Y, and nobody probed it again"), and it says more
  than the silent alternative, where a reader cannot tell "still true" from "nobody looked".

Disclosure works as an incentive rather than a loophole because it is visible. A
disclosed-stale marker reads, to the next reader, as an open question with a name on it. A
silently re-dated one reads as verified.

A re-measure of live harness behaviour runs in a scratch sandbox, so the probe touches no live
work: a throwaway repository the harness trusts, every server the probe starts wrapped in a
timeout, a cheap model under a spend cap, test sessions only against a test environment, and
never a live session's id. This is a promise the agent running the probe keeps, as
[promises versus mechanisms](../principles/promises-and-mechanisms.md) grades it.

### Re-dating is not re-verifying

This is the failure the mechanism exists to catch, and it is easy to commit with good
intentions. A version bump lands. Someone sweeps the documentation and updates the affected
markers so they name the new version. The claims now look current. Nothing was probed.

It happened to a set of model-behaviour claims that steered real decisions: an effort-ladder
characterisation, a critic-recall finding and a scope-adherence observation were carried
across a change of model tier this way. The repair was neither to delete them nor to re-date
them silently. It was to re-date them with an explicit unverified marker: the claim's substance
kept, its evidential status downgraded on the record, and a disclosure clause naming exactly
what had not been re-run.

A date is a claim about when someone looked. Moving it without looking is the one edit that
actively destroys information.

### Why it holds

Both discharges leave the marker true. Re-measuring makes the date true again; disclosing makes
the marker say what is known. Re-dating without probing is the one edit that makes a marker
false while making it look more trustworthy.

## Report, don't gate

The scan belongs at session start, as a report. It should not block a commit.

The reasoning is narrow. If a malformed marker failed the gate, comment prose would become a
dependency that blocks commits for work that has nothing to do with it: someone fixing an
unrelated bug would be stopped by a stray character in a documentation comment. That trade is
bad, and it teaches people to route around the gate, which costs more than the malformed
marker ever would.

So the scan reports unparseable markers by path and line, reports the pinned-behind set oldest
first, says plainly how many are records rather than obligations, and leaves the decision to a
person. The value is in the surfacing, not in the enforcement. This is one of the cases where
the method's general preference for mechanical enforcement is correctly overridden.

### Why it holds

A malformed marker is a defect in comment prose. Failing the gate on it would stop work that
has nothing to do with it, and that trade teaches people to route around the gate, which costs
more than the malformed marker ever would.

### What it gives up

It gives up, for this one rule, the method's general preference for mechanical enforcement:
the scan surfaces, and a person decides.

## What a project supplies

| What a project supplies | What it is, and how to choose it |
|---|---|
| The family | The thing whose version a claim depends on: the harness, the model tier or the platform. |
| The version probe | However the project reads the version running now. |

Every chapter's decisions, gathered in one place, are in [`adapting.md`](../adapting.md).

## Related

- [Measurement discipline](measurement-discipline.md): how to make the measurement
  trustworthy before it is dated.
- [Rule authoring](rule-authoring.md): a rule built on a stale claim enforces the wrong thing,
  confidently.
