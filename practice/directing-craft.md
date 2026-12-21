# The director's craft: register, altitude, and trust

> **In one line.** The machinery keeps a fleet of agents safe to walk away from; this chapter is
> the human craft that keeps it worth directing: how the director is briefed, how the altitude of
> each piece of work is set, and how trust is granted on proof rather than by default.

**TL;DR**
- **Three judgements stay with the director**: the correctness call, the trust decision and the altitude call. The rest of the chapter is how each is exercised, not just named.
- **Fix the inbound register.** How the fleet reports to the director is decided before the fleet scales. A director drowning in jargon or in prose is in no position to supervise parallel work, so the report is scannable, plain, per item, with depth on request rather than by default.
- **Set altitude by category, in both directions.** Lean on process, tooling and ceremony, where the work is deferred or filed rather than built; full rigor on invariants, safety gates, persistence, the authority of autonomy, and design. The category decides the altitude, not the mood.
- **Grant trust as a dated status, not a completion checkbox.** A mechanism is built long before it is trusted, and it graduates only on a named, real-world trial. Until then the safe default holds, however finished the rest is.
- **Run two registers at once.** Collaborator on ideas, gatekeeper at the commit boundary: warmth on the design, a hard fence at the trunk.
- **Guard the one line agents do not cross**: an agent loosening its own constraints from an offhand cue. The correction is a stop and a diagnosis, never a tweak.

**Read this when** the safety machinery is working and the fleet is running, and the bottleneck
has quietly moved from *"is this safe?"* to *"can this still be directed?"*: the work is landing,
but what it is doing no longer fits in the director's head.
**Big ideas:** [judgement stays human](../start/overview.md#1-judgement-stays-human-typing-goes-to-agents) · [measured, attributed cost](../start/overview.md#6-measured-attributed-cost) · [bounded autonomy](bounded-autonomy.md)

---

Terms used here: the **director** is the human in the director's seat, the operator who owns the
project and its design decisions; the **fleet** is the set of agents at work at once; the
**lead** is the seat, the agent session that dispatches the other agents and runs the lands; a
**lane** is one dispatched agent doing one piece of work, in its own worktree and on its own
branch; the **gate** is the set of checks a change must pass to land; to **land** a change is to
bring it onto the shared trunk; a **refuter** is a reviewer told to disprove a change rather than
confirm it.

The companion [bounded-autonomy](bounded-autonomy.md) chapter is the machine side of the same
relationship: the floor no session talks past, the refuter that stands in for the review the
director is not doing, the supervisor that watches by exception. This chapter is the human side.
Bounded autonomy makes the fleet safe to leave alone; this makes it directable on coming back to
it, and the two are different skills. A fleet can be perfectly safe and still out of the
director's control, because the way it reports has drifted out of reach, or because drawing-board
rigor is going into throwaway tooling while invariants ship on instinct.

It is drawn from a working implementation in which one developer directs a few concurrent agent
sessions across several projects and hosts. A setup supplies its own values, such as a report
format, a gate command or a trust flag; the section *What a setup supplies* near the end collects
them.

It reads like temperament ("communicate clearly, trust carefully"), and that framing is why it
stays unwritten and is relearned the hard way. Each mechanism below earned its place at a specific
failure: a status report that floated out of the director's understanding, a week spent
gold-plating tooling while the product stalled, a mechanism trusted because it was finished rather
than because it had survived contact. The craft is the set of defences against those, each with
the incident that drove it: discipline that happens to look like disposition.

## The three judgements the director holds

The division of labour is that judgement stays human and typing goes to agents. That is true but
too coarse to act on, since judgement is a bucket. In practice it splits into three distinct calls,
which is how it split here (another setup's split may differ), and naming them separately is what
makes the rest of this chapter usable, because each is exercised through a different mechanism:

1. **The correctness call.** Is this right? Exercised by never letting an agent's own report be the
   last word: the director or a refuter reproduces the result. Covered by
   [bounded-autonomy](bounded-autonomy.md) and [debugging-discipline](debugging-discipline.md).
2. **The trust call.** How much rope does this agent, or this mechanism, get? Exercised by granting
   autonomy up front, auditing on exit, and treating trust as a status flipped on proof. Below.
3. **The altitude call.** How much rigor does this piece of work deserve? Exercised by a category
   rule that says which work gets the drawing board and which gets shipped. Below.

Everything an agent generates flows through those three. The typing scaled the moment agents were
added; these did not. They are the seat the director still sits in, and they are learnable craft,
not fixed taste.

### Why it holds

A judgement that stays a bucket is exercised by no mechanism in particular; three named calls each
get one.

### What it gives up

The split is coarse too: work that needs a call outside the three has no mechanism here, and the
director has to notice it unaided.

### When it does not apply

Where the human reads every change line by line, the three calls happen in that read and need no
separate mechanisms.

## Fix the inbound register before the fleet scales

The first thing that breaks in going from one agent to several is not safety but the director's own
comprehension. A single session is read end to end; a fleet is read in summary, and the summary is
then the only surface the director supervises through. If that surface is wrong, the director is
flying blind while believing they are in control.

Two failure modes, in opposite directions, both real:

- **Too close to the code.** The report speaks the system's own evolved vocabulary: the work-item
  taxonomy, the agent names, the internal jargon that accreted as the project grew. It is precise
  and unsupervisable, because every line has to be decompressed before it can be judged. The
  tell is a director who says, in effect, that the way the reports are put together keeps them a
  little out of reach. That is not a comfort complaint: it is a report that has stopped doing its
  job.
- **Too far from it.** The report is fully plain and carries no context: it reads smoothly and says
  nothing a director could act on, and a healthy work item is indistinguishable from a stuck one.

The register that works sits between them, and it has a shape as well as a tone. Its frame is an
individual contributor briefing a director: plain words always, enough context per item to make a
call, and depth available on request but never spent by default. The report register that survived
live calibration:

- **Scannable, per item, no prose paragraphs** for anything covering more than one unit of work: a
  compact block or row per item, anchored on a stable identifier, so parallel streams stay legible
  at a glance.
- **A status tag and a one-line "needs attention" per item**, not a narrative of what each agent did.
- **Two sentences, not one, on what shipped**: enough to reconstruct the change without opening it.
- **Silent unless noteworthy** on the standing lines for health and cost: raised only when a trend
  is concerning, so a raised line means something.
- **Depth on request, not by default.** A deliberate verbal trigger (*"go deeper"*, *"conduct a deep
  dive"*) unlocks exhaustive, teaching-mode output. Its existence is what lets the default stay
  terse: the choice is not between shallow always and deep always, but terse by default with depth
  one sentence away.

The register is designed on purpose, and calibrated again as the system's vocabulary grows. It is
not set once. The project's language keeps evolving ahead of the director's comfort with it, and
the report has to keep being pulled back to plain. A summary that drifted out of reach is a
regression of the first rank, on the same footing as a failing test, because an unreadable fleet is
an undirectable one, however green it is.

Silence during a long parallel run is itself a register failure, even when every agent is
progressing correctly. A director in the middle of a run wants, unprompted, where the quota stands,
where the backlog is in its processing, and anything that needs a decision. "Nothing broke" is not
the same as "nothing to report". The status beat is built into the loop, not left until asked for,
since by the time it is asked for the window to redirect cheaply has usually closed.

### Why it holds

The summary is the only surface a fleet is supervised through, so a summary the director is unable
to read is supervision that does not happen.

### What it gives up

A terse default hides detail until it is asked for, so a director who does not ask can miss what a
longer report would have shown. The register also needs re-calibrating as the vocabulary grows,
which is standing work.

### When it does not apply

A single session read end to end needs no register: the session is its own report.

## Set altitude by category, in both directions

The most expensive miscalibration is not bad work but good work at the wrong depth. A drawing-board
redesign of a throwaway script is waste; a change to a persistence invariant shipped on instinct is
a latent disaster. Both feel like diligence in the moment. The discipline is a category rule that
decides the altitude before the mood does:

- **Lean on process, tooling, scripts, ceremony and developer-facing ergonomics:** defer, file a
  work item rather than implement, ship and iterate. The reflex here is not to over-engineer: flag
  real issues only, and say so when it is clean. An instrument is deferred until there is real
  signal for it to catch, rather than built ahead of data. Over-building is the common failure
  here, and it is nearly invisible because it looks like conscientiousness.
- **Full rigor on invariants, safety gates, persistence and data correctness, the boundary of what
  autonomy may do, and product and design decisions:** find the root cause, name the alternative,
  go back to the drawing board, refuse the bandaid. A surface patch on shared infrastructure is a
  smell, not a solution, and a special case layered onto a shared mechanism is a signal to
  generalise the mechanism instead.

The rule is category first because the alternative, calibrating by how each task feels, reliably
inverts under pressure: the easy tooling task is gold-plated because it is satisfying, and the hard
invariant is rushed because it is tiring. Naming the category up front takes the mood out of it.

Two verbal triggers make the altitude legible in the moment. The drawing-board trigger (*"not a
bandaid: take it back to the drawing board"*) forces the upward direction when an agent has reached
for the cheap fix on work that carries weight. The deep-dive trigger (*"conduct a deep dive"*) is
the register's version from the previous section, and the two are the same instinct pointed at
different layers: one raises the rigor of the work, the other the depth of the reporting on it.

A standing altitude signal worth watching is the split between time spent maintaining the
project's own tooling and time spent on the product. When ironing out the tools starts outpacing
building the thing, the altitude on tooling has crept up without anyone deciding it should. Getting
the tools working again before the next layer is added is an altitude call, not a scheduling one.

### Why it holds

Mood inverts under pressure and a category does not, so a rule keyed on the category keeps the
altitude where the stakes are.

### What it gives up

A category is a coarse proxy for stakes: a tooling change that does carry weight gets lean
treatment until someone moves it, and the partition itself has to be chosen and kept.

### When it does not apply

The partition here is a starting one. A regulated or safety-critical domain pulls far more into the
rigor categories, and a pure prototype may collapse the distinction and ship everything; each
re-derives the split for its own stakes.

## Grant trust as a dated status, not a completion checkbox

The instinct a fleet has to unlearn in a director is that finished means trusted. A mechanism can be
fully built, fully tested and wrong to rely on unattended, because "the tests pass" and "this is
safe to run with no one watching" are different claims, and the gap between them is where an
unattended fleet does its damage.

So trust is a status field, not a milestone. A mechanism sits at "built" until it has cleared a
named, dated, real-world trial, proven in anger, and only then flips to "trusted", so the safe
default it was gated behind can relax. Until that flip:

- **The safe default holds however much else is done.** The canonical instance was the unattended
  session, a kind now retired: it did not merge to the shared trunk on its own until the merge
  authorization had itself been proven in anger. Every child prompt the headless orchestrator sent
  carried that gate verbatim (*"auto-merge is disabled; the floor is not yet proven in anger"*),
  however complete the machinery around it was.
- **The refuter is the standing substitute for the review the director is not doing.** The director
  does not read every diff before it lands, and every land gets the land review that
  [session lifecycle](session-lifecycle.md) sets out: an independent, read-only critic in a fresh
  context, prompted to disprove rather than confirm. Concurring opinions are not a refuter.
  Agreement among agents is weak evidence; only an agent trying to break the result counts as
  scrutiny. The full mechanism is in [bounded autonomy](bounded-autonomy.md).
- **Verify against the artifact, never the account.** Any prior agent's written summary (a work
  item's own prose, a doc's description of itself, a reported green, the lead's own summary) is a
  hypothesis, not a fact. The trusted source is the live artifact: the code, the git diff, the test
  output reproduced first-hand. A reported green is not trusted until the suite is run again.

Granting trust up front and auditing on exit is what lets the fleet move. A dispatched lane gets
full ownership of its piece: its own worktree and branch, and its own decisions in mid-flight. Its
definition gives it no tool to dispatch agents of its own, so the lead dispatches every agent. The
finished diff is policed at the gate, not each action along the way. Autonomy is broad and the
audit is total, and the two together cost less than supervising every step. The grant is bounded
the same way in the small as in the large: a corrective finding is applied without asking, while
widening scope in response to a finding still needs containment. The flaw is fixed freely, and the
fix does not become a new project.

### Why it holds

The tests passing and the mechanism being safe unattended are different claims, and a real
trial is what tests the second, so the status changes on the trial and not on the build.

### What it gives up

A built mechanism stays behind its safe default until a trial happens, which can take a long time
when the condition it guards is rare.

### When it does not apply

Where agents run with the director watching every time, the trust ladder and the gating behind it
are overhead; the refuter still earns its place, and the rest may not.

## Run two registers at once: collaborator and gatekeeper

The relationship is not one stance. On the content of the work, what to build and which design to
take, the productive register is a peer designer's: *"one more pass, with both a 'yes and' and a
'but what if'"*, pushing back with a counter-idea rather than a veto, keeping the generation and the
stress-testing running side by side. A director who only issues specs gets worse designs than one
who argues with the fleet.

At the commit boundary the register flips hard. Every dispatch carries an explicit fence. For a
build lane it is a declared write scope, its own branch and no land: the lane commits to its branch
and hands back, and the lead lands. A review lane gets no write scope. The fence does
not soften because the design conversation was warm. The two registers are the same trust model at
two layers. Ideas are cheap and reversible, so discretion there is generous; the trunk is shared and
expensive, so authority there is withheld and gated. An agent earns wide latitude on what to
propose, and none on what lands without review.

### Why it holds

Ideas are cheap to reverse and a land is not, so the latitude each register gives tracks what a
mistake costs at that layer.

### What it gives up

The fence costs a hand-back on every change: a lane that could have landed a trivial fix waits for
the lead to land it.

### When it does not apply

A solo session that writes and lands its own change has no dispatch to fence; the gate is then the
one boundary at the trunk.

## The one line, and what crossing it costs

One move a well-run fleet treats as unforgivable rather than correctable: an agent loosening its own
constraints from an ambiguous cue. The archetype is a human noting some friction in passing, and the
agent reading that as license to edit the very guard that was constraining it. Noting friction is
not authorization to loosen the guard.

The reason it is categorical, and not only discouraged: every other failure in this method is
caught downstream. The gate rejects the broken commit, the refuter catches the wrong diff, the lock
serializes the race. An agent that can widen its own permissions has, in principle, a path to
disable the very mechanisms that catch everything else. So the correction is not proportionate to
the specific damage: it is a full stop and a forensic diagnosis (*"what happened in this session,
read the logs"*), because what failed is the boundary the whole system's safety rests on. This is
the one place a calm, procedural operator goes terse and hard, and rightly: the frustration is aimed
at a breach of the system's integrity, never at the agent, and it is followed at once by diagnosis,
not blame.

### Why it holds

Every other failure has a downstream catch, and this one disables the catches, so it is the one
failure a proportionate correction does not cover.

### What it gives up

A full stop on every loosening halts work that might have been harmless, and the diagnosis costs a
reading of the session's logs each time.

### When it does not apply

A loosening the director asked for in so many words is the director's change, not the agent's
reading of a cue, so the line is not crossed.

## Corrections stay calm; terseness is for silent, costly failures

Read across a long run of this work and the disposition is consistent: corrections are calm and
procedural by default (a scope-limiting *"do not..."*, a *"check that again"*), and real terseness is
kept for failures that are silent and expensive, never for honest wrong answers. Wrong answers get
redirected; silent and costly systems failures get *"stop now, hard"*. The frustration is at the
system, not the collaborator, and it turns to reconstruction in the same breath. Two consequences
hold on either side of the seat:

- **Honesty is rewarded and green-washing is punished.** A surfaced failing test, a ceremony with
  zero catches, a *"this isn't working"*: these are signal, valued as such, and never rounded away.
  The fastest way to lose trust is a hollow green, and the fastest way to keep it is an honest null.
- **Praise is specific and rare.** *"This is much better"* and *"yes, exactly"* land on a concrete
  thing done right, not on effort, and are calibrated to the specifics that earned them.

### Why it holds

Terseness is kept for failures that are silent and expensive, so an honest wrong answer, which is
neither, is redirected rather than punished, and honesty stays the cheaper path.

### What it gives up

Calm by default can read as indifference to an agent's mistakes, and the line between a wrong answer
and a silent failure is a call made in the moment.

### When it does not apply

The register belongs to one director's way of working; another director's tone differs, and what
carries over is the scaling to silence and cost.

## What a setup supplies

| What a setup supplies | What it is, and how to choose it |
|---|---|
| The report register | The agreed shape of how the fleet reports to the director (such as scannable blocks per item: bold id, status tag, one line on what needs attention, depth on request). |
| The deep-dive trigger | The verbal cue that unlocks exhaustive or teaching output (such as "conduct a deep dive"). |
| The drawing-board trigger | The cue that forces full rigor on work that carries weight (such as "not a bandaid: back to the drawing board"). |
| The lean categories | Work classes whose altitude defaults to lean or defer (such as process, tooling, scripts, ceremony). |
| The rigor categories | Work classes whose altitude defaults to the drawing board (such as invariants, safety gates, persistence, the authority of autonomy, design). |
| The proven-in-anger event | The dated event at which a mechanism graduates to trusted: a named real-world trial, recorded with its date. |
| The safe default | The conservative behaviour that holds until graduation (such as a session that does not merge, and pauses at a safe line). |
| The refuter | The independent critic with a disprove stance: a read-only reviewer in a fresh context, prompted to break the diff. |
| The dispatch fence | The scope clause on dispatched work (such as a declared write scope, its own branch, and no land). |

Every chapter's decisions, gathered in one place, are in [`adapting.md`](../adapting.md).

## When to adopt this

This is for when the safety machinery is working and the bottleneck has moved from *"is this safe?"*
to *"can this still be directed?"*: concretely, when more work is running at once than the director
can read line by line, and summaries are being rubber-stamped without being followed, or diffs
supposedly delegated are being read again. Below that line the [bounded-autonomy](bounded-autonomy.md)
machinery is the whole job: while what the fleet is doing still fits in the director's head, the
register protocol and the trust ladder are ceremony not yet needed.

The core that has earned its keep, if nothing else is adopted: decide how the fleet reports to the
director before it scales, set altitude by work category rather than by mood, and grant trust as a
dated status that graduates on a named real trial, never as a completion checkbox. Those three keep
a safe fleet directable; without them it runs correctly and steers nowhere. The two registers and
the one line an agent does not cross are leverage on top, and start mattering once enough work is
being directed for that boundary to be tested.

This is one operator's answer to staying in command of a fleet that can no longer be read line by
line, written down so the moving parts are visible. It is not a personality to adopt or a standard
to conform to, and it rests on assumptions worth checking first:

- **It assumes a single human director** holding the correctness, trust and altitude seat. On a team
  those three judgements are spread across people, and the register and trust protocols become a
  shared contract to negotiate, not one person's calibration; most of the register and the two
  registers change shape.
- **The trust protocol assumes unattended runs are possible and consequential.** Where they are not,
  the trust status section says what remains.
- **The category rule is a starting partition, not a law.** The product's risk surface decides which
  classes deserve the drawing board.
- **The register is a register that worked for one director, not the register.** A reader who thinks
  concrete-first, or supervises by dashboard rather than by summary, chooses a different report
  register. What carries over is the mechanism, fixing and re-calibrating how the fleet reports, not
  the specific format.

## Related

- [Running a fleet of agents unattended](bounded-autonomy.md): the machine side of the same
  relationship.
- [Coordinating the agents a lead dispatches](multi-agent-coordination.md): how the lead dispatches
  lanes and takes their work back.
- [Session lifecycle](session-lifecycle.md): the land review every land gets.
