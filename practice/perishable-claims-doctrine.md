# Perishable claims: dating what you measured, so the corpus can tell you what went stale

> **In one line.** Claims about your harness and your model are measurements with an
> expiry date — tag each one with what was measured, when, and against which version, and
> let a scan tell you which standing claims are now pinned behind a version you never
> re-checked.

**TL;DR — the mechanisms**
- A claim about tool or model *behaviour* is a **measurement**, not a fact. Store it with its provenance: family, version, date.
- A scan reads those markers, compares against the version running **now**, and reports the standing claims pinned behind it. That report is the obligation.
- **Two honest discharges, and only two:** re-measure, or append an explicit not-re-run disclosure. A disclosure is a true record, not a silencer.
- **Re-dating is not re-verifying.** A version bump that moves a claim's date without re-probing it manufactures false confidence, and is the failure this whole mechanism exists to make visible.
- Tag dated **records** as records **when you write them** — history is not an obligation, but it looks exactly like one once it ages.
- Report unparseable markers; never gate on them. A malformed comment must not block unrelated work.

**Read this when** your documentation asserts something about a tool's behaviour, a
model's characteristics, or a platform's limits — and you expect that documentation to
outlive the version you measured.
**Big ideas:** [mechanical enforcement over habit](../start/overview.md#5-mechanical-enforcement-over-habit) · [judgement stays human](../start/overview.md#1-judgement-stays-human-typing-goes-to-agents)
**Depends on:** [measurement discipline](measurement-discipline-doctrine.md) (how to make the measurement trustworthy in the first place) · [rule-authoring](rule-authoring-doctrine.md) (a rule built on a stale claim enforces the wrong thing, confidently)

---

Documentation about a *system* ages gracefully. Documentation about a *tool's behaviour*
does not: it is a snapshot of an experiment, and the experiment's conditions move
underneath it without any edit to the file.

The two categories that rot fastest:

- **Harness behaviour.** Which hook events fire, what a spawn type receives, whether a
  flag is honoured, what a concurrency cap actually bounds. Every one of these was true
  when someone probed it, and every one is a plausible casualty of the next release.
- **Model behaviour.** How a model responds to an effort setting, whether asking for
  "only serious findings" raises or lowers recall, how literally it reads a scope
  instruction. These claims are load-bearing — they steer prompts and budgets — and they
  are silently invalidated by a model-tier change that nothing in your repository
  announces.

The damage is not that a claim goes stale. It is that a stale claim is **indistinguishable
from a fresh one** by reading. Both are confident declarative prose in a file you trust,
and the reader has no way to tell that one was measured against a version three releases
back.

What you supply is the family (the thing whose version matters — your harness, your
model tier, your platform) and the version probe (however you read the currently-running
version).

---

## Why this shape

The obvious fixes both fail, and it is worth knowing why before adopting the mechanism.

**"Just re-check the docs periodically"** fails because there is no trigger. Nothing
surfaces when a claim ages, so the review happens when someone remembers, which is after
the claim has already misled a decision.

**"Delete claims that might be stale"** fails harder. These claims are expensive — each
one represents a probe someone designed and ran — and most of them are still true. A
policy that discards them on suspicion throws away the corpus's most useful content to
avoid a risk it could instead have *measured*.

The mechanism that works keeps the claim, attaches its provenance, and makes **staleness a
queryable property**. The claim stays where it is doing its job; a scan answers "which of
these were measured against something older than what I am running?" That question has a
mechanical answer, and a mechanical answer can be put in front of someone at session
start, which is the only reliable trigger.

---

## The marker

Adjacent to the claim, in a comment your renderer ignores, record three things:

```
<!-- <family>-calibration: <tool/model> <version>, measured <date> via <how> — <what the probe showed>; re-verify on a version bump -->
```

Four properties earn their keep:

- **Adjacent to the claim, not in a central registry.** A registry drifts from the prose
  it describes; a comment on the same line cannot. It also survives a file move.
- **Names the probe, not just the result.** *"Measured via binary string extraction"* or
  *"measured by reading the live tool surface"* tells the next person how to repeat it —
  which is the difference between a one-hour re-verification and a fresh research task.
- **Carries a version, not only a date.** A date tells you the claim is old. A version
  tells you whether old *matters*, which is the actual question.
- **Machine-readable enough to scan, prose enough to read.** One regex finds them all; a
  human reading the file learns something from it.

### Classify, don't just count

A useful scan reads the running version via the version probe, compares each marker
against it, and sorts the results rather than reporting "N markers, M stale":

| Class | Meaning | Obligation |
|---|---|---|
| **standing, pinned behind** | A live claim measured against an older version | **Yes** — this is the report's payload |
| **disclosed-stale** | Pinned behind, but explicitly marked not-re-run | No — already honest |
| **fresh** | Measured at the current version | No |
| **historical record** | Dated findings from a past round; history, not a standing claim | No |
| **exempt** | Genuinely not version-perishable | No |
| **unparseable** | Malformed marker | Report only — see below |

The distinction that does the work is **standing claim** versus **record**. A sentence
saying *"the cap is per-process with no depth parameter"* is a standing claim: something
depends on it being true right now. A section headed *"Round 7 findings, measured
2026-03-02"* is a record — it was accurate on its date and makes no present-tense
assertion. Both age. Only the first creates an obligation.

**Tag records as records the day you write them.** A round record is history from the
moment it is committed, but it looks exactly like a standing claim once it is a few
versions old — so the classification has to be applied at authoring time, by the person
who knows which it is, not inferred later by someone reading it cold.

---

## The two honest discharges

When the scan puts a pinned claim in front of you, there are exactly two legitimate
responses.

**Re-measure.** Re-run the probe the marker names, update the version and date. If the
behaviour changed, you have caught a real defect, likely one that has been quietly
steering decisions for a while.

**Disclose.** Append an explicit not-re-run clause to the marker. This is a **true
record** — *"this was measured at version X, the tier moved to Y, and nobody re-probed it"*
— and it is strictly more informative than the silent alternative, where the reader cannot
distinguish "still true" from "nobody looked."

What makes disclosure work as an incentive rather than a loophole is that it is *visible*.
A disclosed-stale marker reads, to the next person, as an open question with a name on it.
A silently re-dated one reads as verified.

### Re-dating is not re-verifying

This is the specific failure the mechanism exists to catch, and it is easy to commit with
entirely good intentions.

A version bump lands. Someone sweeps the corpus and updates the affected markers so they
reference the new version. The claims now *look* current. Nothing was probed.

Observed: a set of load-bearing model-behaviour claims — an effort-ladder characterisation,
a critic-recall finding, a scope-adherence observation — were carried across a model-tier
change this way. The correct repair was not to delete them and not to silently re-date
them, but to **re-date them with an explicit unverified marker**: the claim's substance
preserved, its evidentiary status downgraded on the record, and a disclosure clause naming
exactly what had not been re-run.

If you take one thing from this chapter: **a date is a claim about when someone looked.**
Moving it without looking is the one edit that actively destroys information.

---

## Report, don't gate

The scan belongs at session start, as a report. It should **not** block a commit.

The reasoning is narrow and worth preserving. If a malformed marker fails the merge gate, then
comment prose becomes a commit-blocking dependency for work that has nothing to do with
it — someone fixing an unrelated bug is stopped by a stray character in a documentation
comment. That trade is bad, and it teaches people to route around the gate, which costs
more than the malformed marker ever would.

So: report unparseable markers by path and line, report the pinned-behind set oldest-first,
say plainly how many are records rather than obligations, and let the human decide. The
value is in the **surfacing**, not in the enforcement — this is one of the cases where the
corpus's general preference for mechanical enforcement is correctly overridden.

---

## When to adopt this

The threshold is specific: **when your documentation about tooling has outlived a version
bump of that tooling, and you cannot tell by reading which parts survived.**

Before that, the corpus is small enough and recent enough that you remember what you
measured. After it, every one of those claims is a coin flip that reads as a fact — and
the ones that will hurt you are precisely the load-bearing ones, because they are the ones
something was built on.

Start by tagging new claims as you write them. Retrofitting the existing corpus is a
separate and much larger job; the scan will tell you how large, which is itself a useful
first measurement.
