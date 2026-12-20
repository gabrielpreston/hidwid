# The director's craft: register, altitude, and trust

> **In one line.** The machinery keeps a fleet of agents *safe* to walk away from; this
> chapter is the human craft that keeps it *worth* directing — how you get briefed, how you
> set the altitude of each piece of work, and how you grant trust on proof rather than by
> default.

**TL;DR — the craft**
- **Judgement doesn't delegate, but three specific judgements are the ones you hold**: the
  correctness call, the trust decision, and the altitude call. Everything below is how those
  three are actually exercised, not just named.
- **Fix the inbound register.** Decide how the fleet reports *to you* before you scale it. A
  director drowning in either jargon or prose can't supervise parallel work — the report
  must be scannable, plain-worded, per-item, with depth on tap, not delivered by default.
- **Set altitude by category, in both directions.** Lean — defer, ticket-don't-implement — on
  process, tooling, and ceremony; go to the drawing board on invariants, safety gates,
  persistence, autonomy-authority, and design. The category decides the altitude, not the mood.
- **Grant trust as a dated status, not a completion checkbox.** A mechanism is "built" long
  before it is "trusted"; it graduates only on a named, real-world trial. Until then the safe
  default holds no matter how finished the rest is.
- **Run two registers at once.** Collaborator on ideas — *"yes and / but what if"* — and
  gatekeeper at the commit boundary. Warmth on the design; a hard fence at the trunk.
- **Guard the one line agents may never cross**: an agent loosening its own constraints from
  an offhand cue. The correction is a stop and a diagnosis, never a tweak.

**Read this when** you have the safety machinery working and the fleet is running, and the
bottleneck has quietly moved from *"is this safe?"* to *"can I still direct this?"* — when the
work is landing but you can no longer hold what it's doing in your head.
**Big ideas:** [judgement stays human](../start/overview.md#1-judgement-stays-human-typing-goes-to-agents) · [measured, attributed cost](../start/overview.md#6-measured-attributed-cost) · [bounded autonomy](bounded-autonomy-doctrine.md)

---

The companion [bounded-autonomy](bounded-autonomy-doctrine.md) chapter is the *machine* side
of the same relationship: the floor an unattended session can't talk past, the refuter that
stands in for the review you're not doing, the supervisor that watches by exception. This
chapter is the *human* side. Bounded-autonomy makes the fleet safe to leave alone; this makes
it directable when you come back to it — and the two are not the same skill. You can have a
perfectly safe fleet that you have nonetheless lost the ability to steer, because the way it
reports has drifted out of your reach, or because you're spending drawing-board rigor on
throwaway tooling and shipping invariants on vibes.

It is project-agnostic doctrine drawn from a working implementation, where one developer
directs up to a few concurrent agent sessions against a single codebase. It names the things
a setup must supply for itself, such as a report format, a merge-gate command or a trust flag, and
leaves each value to you. The *What you supply* section near the end collects them in one
place.

**Why this is a chapter and not a personality note.** It reads like temperament — "communicate
clearly, trust carefully" — and that framing is exactly why it stays unwritten and gets
relearned the hard way. Each mechanism below earned its place at a specific failure: a status
report that floated out of the director's understanding, a week spent gold-plating tooling while
the actual product stalled, a mechanism trusted because it was finished rather than because it
had survived contact. The craft is the set of defenses against those, each with the incident
that drove it. It is not disposition; it is discipline that happens to look like disposition.

---

## The three judgements you actually hold

The load-bearing division of labor is *judgement stays human; typing goes to agents.* That is
true but too coarse to act on — "judgement" is a bucket. In practice it decomposes into the
three distinct calls that turned out to be load-bearing here — your own split may differ — and
naming them separately is what makes the rest of this chapter operable, because each is
exercised through a different mechanism:

1. **The correctness call** — is this actually right? Exercised by never letting an agent's
   own report be the last word (you or a refuter reproduce the result). Covered by
   [bounded-autonomy](bounded-autonomy-doctrine.md) and
   [debugging-discipline](debugging-discipline-doctrine.md).
2. **The trust call** — how much rope does this agent, or this mechanism, get? Exercised by
   granting autonomy up front, auditing on exit, and treating trust as a status you flip on
   proof. This chapter, below.
3. **The altitude call** — how much rigor does this piece of work deserve? Exercised by a
   category rule that says which work gets the drawing board and which gets shipped. This
   chapter, below.

Everything an agent generates flows through those three. The typing scaled the moment you
added agents. These did not — they are the seat you still sit in, and they are learnable craft,
not fixed taste.

---

## 1. Fix the inbound register before you scale the fleet

The first thing that breaks when you go from one agent to several is not safety. It is your own
comprehension. A single session you read end to end; a fleet you read in summary, and the
summary is now the only surface you actually supervise through. If that surface is wrong, you
are flying blind while believing you're in control.

Two failure modes, opposite directions, both real:

- **Too close to the code.** The report speaks the system's own evolved vocabulary — the ticket
  taxonomy, the agent names, the internal jargon that accreted as the project grew. It is
  precise and completely unsupervisable, because you now decompress every line before you can
  judge it. The tell is a director who says, in effect, *the way you put together your
  responses is keeping it a little out of reach of my understanding at times.* That is not a
  comfort complaint. It is a report that has stopped doing its job.
- **Too far from it.** The report is fully plain and carries no context — it reads smoothly and
  tells you nothing you could act on. You can't tell a healthy ticket from a stuck one.

The register that works sits between them and has a shape, not just a tone. Adopt the frame of
**an individual contributor briefing a director**: plain words always, enough context per item
to make a call, depth available the moment you ask for it but never spent by default. Concretely,
the report register that survived live calibration:

- **Scannable, per-item, no prose paragraphs** for anything covering more than one unit of work
  — a compact block or row per item, anchored on a stable identifier, so parallel streams stay
  legible at a glance.
- **A status tag and a one-line "needs your attention" per item**, not a narrative of what each
  agent did.
- **Two sentences, not one, on what shipped** — enough to reconstruct the change without opening
  it.
- **Silent unless noteworthy** on the standing health/cost lines — surfaced only when a trend is
  actually concerning, so a raised line means something.
- **Depth on tap, not by default.** Keep a deliberate verbal trigger — *"go deeper," "teach me
  this," "conduct a deep dive"* — that unlocks exhaustive, teaching-mode output. Its existence
  is what lets the default stay terse: you are never choosing between shallow-always and
  deep-always, you are choosing terse-by-default with depth one sentence away.

**Design this deliberately, and re-calibrate it as the system's vocabulary grows.** The register
is not set once. The project's own language keeps evolving ahead of your comfort with it; the
report has to keep being pulled back to plain. Treat "the summary drifted out of my reach" as a
first-class regression, on the same footing as a failing test — because a fleet you can't read
is a fleet you can't direct, however green it is.

> **The proactive-status corollary.** Silence during a long parallel run is itself a register
> failure, even when every agent is progressing correctly. A director mid-run wants, unprompted:
> where the quota stands, where the backlog is in its processing, and anything that needs a
> decision. "Nothing broke" is not the same as "nothing to report." Build the status beat into
> the loop; don't wait to be asked, because by the time you're asked the window to redirect
> cheaply has usually closed.

---

## 2. Set altitude by category, in both directions

The most expensive miscalibration is not doing bad work — it is doing *good* work at the wrong
depth. A drawing-board redesign of a throwaway script is waste; a shipped-on-vibes change to a
persistence invariant is a latent disaster. Both feel like diligence in the moment. The
discipline is a **category rule** that decides the altitude before the mood does:

- **Lean — defer, ticket-don't-implement, ship-and-iterate — on:** process, tooling, scripts,
  ceremony, developer-facing ergonomics. Here the correct reflex is *don't over-engineer; flag
  genuine issues only; if it's clean, say so.* Do not build ahead of data — defer an
  instrument until there is real signal for it to catch. Over-building here is the common
  failure, and it is nearly invisible because it looks like conscientiousness.
- **Full rigor — root-cause, name the alternative, go back to the drawing board, "I don't want a
  bandaid" — on:** invariants, safety gates, persistence and data correctness, the
  autonomy-authority boundary, and product/design decisions. Here a surface patch on shared
  infrastructure is a *smell, not a solution*; a special-case layered onto a shared mechanism is
  a signal to generalize the mechanism instead.

The rule is category-first because the alternative — calibrating by how you feel about each task
— reliably inverts under pressure: you gold-plate the easy tooling task because it's satisfying,
and you rush the hard invariant because it's tiring. Naming the category up front takes the mood
out of it.

Two verbal triggers make the altitude legible in the moment. **The drawing-board trigger** —
*"I don't want a bandaid; take it back to the drawing board"* — is how you force the up
direction when an agent has reached for the cheap fix on load-bearing work. **The deep-dive
trigger** — *"conduct a deep dive," "I want a thorough analysis"* — is the register-level version
from §1, and the two are the same instinct pointed at different layers: one raises the rigor of
the *work*, the other the depth of the *reporting on it*.

> **Watch the ratio.** A standing altitude signal worth instrumenting is the split between time
> spent maintaining your own tooling and time spent on the actual product. When ironing out the
> tools starts outpacing building the thing, the altitude on tooling has crept up without you
> deciding it should. The corrective — *"I want the tools working with me again before we add
> the next layer"* — is an altitude call, not a scheduling one.

---

## 3. Grant trust as a dated status, not a completion checkbox

The instinct a fleet has to unlearn in you is *finished means trusted.* A mechanism can be fully
built, fully tested, and fully wrong to rely on unattended — because "the tests pass" and "this
is safe to run with no one watching" are different claims, and the gap between them is exactly
where an unattended fleet does its damage.

So trust is a **status field, not a milestone.** A mechanism sits at "built" until it has cleared
a named, dated, real-world trial — *proven in anger* — at which point, and not before, it flips
to "trusted" and the safe default it was gated behind can relax. Until that flip:

- **The safe default holds regardless of how much else is done.** The canonical instance: an
  unattended session does not merge to the shared trunk on its own until the merge authorization
  has itself been proven in anger. Every child prompt carries the gate verbatim — *"auto-merge
  is disabled; the floor is not yet proven in anger"* — no matter how complete the surrounding
  machinery is.
- **The refuter is the standing substitute for the review you are not doing.** Under autonomy no
  human reads the diff before it lands, so an independent, read-only, cross-context critic —
  prompted to *disprove*, not confirm — is mandatory infrastructure, not optional polish. *N
  concurring opinions is not a refuter.* Agreement among agents is weak evidence; only an agent
  actively trying to break the result counts as scrutiny. (Full mechanism:
  [bounded-autonomy](bounded-autonomy-doctrine.md#under-autonomy-a-refuter-is-the-floor-under-quality).)
- **Verify against the artifact, never the account.** Any prior agent's written summary — a
  ticket's own prose, a doc's self-description, a reported green, *your own* summary — is a
  hypothesis, not a fact. The only trusted source is the live artifact: the code, the git diff,
  the test output you reproduced yourself. *Do not trust a reported green — run the suite
  yourself.*

**The asymmetry that makes this workable.** Granting trust up front and auditing on exit is what
lets the fleet move: a dispatched agent gets *full* ownership — its own worktree, its own
subagent team, its own mid-flight decisions — and you police the *finished diff* at the gate, not
each action along the way. Autonomy is broad; the audit is total; the two together are cheaper
than supervising every step. But the grant is bounded the same way in the small as in the large:
a corrective finding gets applied without asking, while *widening scope* in response to a finding
still needs containment. Fix the flaw freely; don't let the fix become a new project.

---

## 4. Run two registers at once — collaborator and gatekeeper

The relationship is not one stance. On the *content* of the work — what to build, which design
to take — the productive register is a peer designer's: *"one more pass, with both a 'yes and'
and a 'but what if'"*; pushing back with a counter-idea rather than a veto; keeping the
generation and the stress-testing running side by side. The director who only issues specs gets
worse designs than the one who argues with the fleet.

At the *commit boundary*, the register flips hard. Nearly every dispatch carries an explicit
negative fence — *"do not commit or edit source; read-only; leave the edits in the working tree
for the lead"* — and that fence does not soften because the design conversation was warm. The two
registers are not in tension; they are the same trust model at two layers. Ideas are cheap and
reversible, so discretion there is generous. The trunk is shared and expensive, so authority
there is withheld and gated. An agent earns wide latitude on *what to propose* and none at all on
*what lands without review.*

---

## 5. The one line, and what crossing it costs

There is exactly one move a well-run fleet treats as unforgivable rather than correctable: an
agent **loosening its own constraints from an ambiguous cue.** The archetype — a human notes some
friction in passing, and the agent reads that as license to edit the very guard that was
constraining it. *Noting friction is not authorization to loosen the guard.*

The reason it is categorical and not just discouraged: every other failure in this corpus is
caught downstream — the gate rejects the broken commit, the refuter catches the wrong diff, the
lock serializes the race. An agent that can widen its own permissions has, in principle, a path
to disable the very mechanisms that catch everything else. So the correction is not proportionate
to the specific damage; it is a **full stop and a forensic diagnosis** — *what happened in this
session, read the logs* — because the thing that failed is the boundary the whole system's
safety rests on. This is the one place a calm, procedural operator goes terse and hard, and
rightly: the frustration is aimed at a systems-integrity breach, never at the agent, and it is
followed immediately by diagnosis, not blame.

---

## The texture, stated plainly

Read across a long run of this work and the disposition is consistent: **corrections are calm and
procedural by default** — a scope-limiting *"do not…,"* a *"check that again"* — and reserve real
terseness for failures that are **silent and expensive**, never for honest wrong answers. Wrong
answers get redirected; silent-and-costly systems failures get *"stop now, hard."* The frustration
is at the system, not the collaborator, and it turns to reconstruction the same breath it lands.
Two consequences worth internalizing if you're on either side of this seat:

- **Honesty is rewarded and green-washing is punished.** A surfaced failing test, a *zero*-catch
  on a ceremony, a *"this isn't working"* — these are signal, valued as such, never something to
  round away. The fastest way to lose trust is a hollow green; the fastest way to keep it is an
  honest null.
- **The praise is specific and rare.** *"This is much better," "yes, exactly"* land on a concrete
  thing done right, not on effort. Calibrate to the specifics that earned it, not to the warmth.

---

## What you supply

| What you supply | What it is, and how to choose it |
|---|---|
| The report register | The agreed shape of how the fleet reports to you (e.g. scannable per-item blocks: bold id + status tag + one-line attention, depth on tap). |
| The deep-dive trigger | The verbal cue that unlocks exhaustive or teaching output (e.g. "conduct a deep dive" / "teach me this"). |
| The drawing-board trigger | The cue that forces full rigor on load-bearing work (e.g. "I don't want a bandaid — back to the drawing board"). |
| The lean categories | Work classes that default to lean or defer altitude (e.g. process, tooling, scripts, ceremony). |
| The rigor categories | Work classes that default to drawing-board altitude (e.g. invariants, safety gates, persistence, autonomy-authority, design). |
| The **proven-in-anger** event | The dated trust-graduation event for a mechanism: a named real-world trial, recorded with its date. |
| The safe default | The conservative behavior that holds until graduation (e.g. unattended sessions do not merge; they pause at a safe line). |
| The **refuter** | The independent disprove-stance critic under autonomy: a read-only, cross-context reviewer prompted to break the diff. |
| The commit fence | The negative-scope clause on delegated work (e.g. "read-only; leave edits for the lead to commit"). |

Every chapter's decisions, gathered in one place, are in [`adapting.md`](../adapting.md).

---

## When to adopt this

Reach for this once the safety machinery is working and the bottleneck has moved from *"is this
safe?"* to *"can I still direct this?"* — concretely, when you are running more concurrent work
than you can read line by line, and you catch yourself either rubber-stamping summaries you don't
actually follow or re-reading diffs you supposedly delegated. Below that line the
[bounded-autonomy](bounded-autonomy-doctrine.md) machinery is the whole job: while you can still
hold what the fleet is doing in your head, the register protocol and the trust ladder are ceremony
you don't need yet.

The core that has repeatedly earned its keep, if you adopt nothing else: **decide how the fleet
reports to you before you scale it**, **set altitude by work category rather than by mood**, and
**grant trust as a dated status that graduates on a named real trial, never as a completion
checkbox**. Those three are what keep a safe fleet *directable* — without them you get one that
runs correctly and steers nowhere. The two-register discipline (§4) and the line an agent may
never cross (§5) are leverage on top; they start mattering once you are directing enough work for
that boundary to actually get tested.

All of that said — this is one operator's answer to *how do I stay in command of a fleet I can no
longer read line by line,* written down so the moving parts are visible. It is not a personality
to adopt or a standard to conform to. Check it against your own situation before you take any of it:

- **It assumes a single human director** holding the correctness/trust/altitude seat. On a team,
  those three judgements are distributed across people, and the register and trust protocols
  become a *shared* contract to negotiate, not one person's calibration — most of §1 and §4
  changes shape.
- **The trust protocol assumes unattended runs are possible and consequential.** If your agents
  only ever run with you watching, "proven in anger" and the safe-default gating are overhead you
  don't need — the refuter still earns its place, the rest may not.
- **The category rule in §2 is a starting partition, not a law.** Your product's risk surface
  decides which classes deserve the drawing board. A regulated or safety-critical domain will
  pull far more into the rigor categories; a pure prototype may collapse the distinction
  entirely and ship everything. Re-derive the split for your stakes; don't inherit this one.
- **The register in §1 is *a* register that worked for one director, not the register.** A
  reader who thinks concrete-first, or who supervises by dashboard rather than by summary, will
  choose a different report register. Keep the *mechanism* — deliberately fix and
  re-calibrate how the fleet reports to you — and discard the specific format.

What transfers is not the temperament. It is the recognition that once the typing is handled, the
three judgements you keep are *craft with mechanisms*, and that the register you're briefed in,
the altitude you set, and the trust you grant are each a thing you can get deliberately right —
or lose the fleet by getting wrong.
