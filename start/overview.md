# Start here: what this corpus is and how it fits together

> **In one line.** A working playbook for running a real software project where one
> person directs a team of AI coding agents — the mechanisms that keep that fast and
> the reasons each one earns its place.

> **This is written abstract-first, on purpose — and it's meant to be compiled, not
> read raw.** I think about this work from the general shape down, so that's how it's
> written. Each chapter names the things a project must supply for itself, such as its
> base branch or its linter, and leaves the values to you. Leaving them out is what makes
> it portable, but if you think concrete-first, it's hard to hold in your head — you end
> up translating "the linter" and "the base branch" into your own stack on every line.
> So don't. Here is one
> chapter's worth of those values already supplied for a plain stack — a solo developer
> on GitHub Actions, using npm, merging to `main`. The base branch is `main`. The gate is
> `npm run lint && tsc --noEmit && npm test`, and the linter it runs is ESLint. The gate
> runs when a session opens, before it closes, and again when the branch lands. The
> commit-type prefixes are `feat`, `fix` and `infra`. The merge-lock
> is a local lockfile that serializes merges so two sessions never write `main` at once,
> and CI is the GitHub Actions workflow that re-runs the gate on push.
>
> That is what every chapter reads like once its values are supplied. To get the same
> thing for *your* stack, hand the corpus to a coding agent and have it work out the
> values your project must supply — then check its work against the example above,
> because an agent will cheerfully invent a value it could not infer. A prompt to adapt:
>
> > Read this doctrine corpus — `start/overview.md` first, then `adapting.md`, then
> > the chapters they point to. It is an abstract, project-agnostic playbook for
> > directing AI coding agents, and each chapter names things a project must supply for
> > itself. Work out the values this project must supply: read my repo first, and ask me
> > only what you cannot infer from it. Then give me (1) a table of the values this
> > project must supply, each with its value for my stack, (2) which chapters are
> > load-bearing for my setup and which I can skip, and (3) the mechanisms to adopt
> > first. Flag anything that does not fit my setup instead of forcing it.
>
> Then read the chapters it flags as load-bearing. The agent gets you a concrete version
> you can hold in your head. What is worth keeping is still yours to judge.

> **Built for one setup — check yours first.** This came out of a *single developer*
> running the Claude Code CLI on a *local machine*, with agents coordinating through
> *one shared git checkout* and *git worktrees* for parallelism. That shape is
> load-bearing: the claiming, the merge-lock, and the liveness probe are welded to it.
> It has since run across several hosts, with a caveat: the board still has one writer,
> and the merge-lock is still one machine's. If you work on a team, run cloud agents with
> no shared disk, use a non-git VCS, or require pull requests to merge, parts of this
> won't transfer as written — read
> [When this fits, and when it doesn't](fit.md#when-this-fits-and-when-it-doesnt) before you
> adopt anything.

## The pitch

I build software on my own, and over the last year or two what one person can take on has
changed. A coding agent does the typing, tracks down a bug, refactors across a whole
codebase, and I can run more than one at a time — so I can carry a project that used to need
a team. I build the project itself by feel, but I'm a systems thinker and an automation
builder underneath — and most of what I actually do here is loop engineering, wrapping enough
structure around the feel that I can trust what comes out.

What I kept running into is that the tools are good enough to hand real work to and too raw
to leave unwatched. Run several agents at once, across several copies of the same project,
and they will overwrite each other's work, re-solve the same thing twice, merge half-finished
code, and agree with each other while being wrong. So the problem was never how capable the
agents are. It was how to get work I could rely on out of a fleet I couldn't fully trust,
without spending all the time back on watching them that I ran them to save.

Watching did help, but not the way I expected. In the moment it caught the obvious misfires
— a failed action, a detail misread. What actually moved things was slower, and it cut
against the grain of the tools: left to themselves, agents add. They extend whatever is
already there, agree with where you point them, and rarely stop to ask whether the frame
itself is wrong — so fixes pile up while the real cause stays put.

None of this was designed up front. I knew the shape I was after, not the rough edges —
those turned up by running into them. The improvements that held came from noticing the same
pain surface again and again, and forcing the work back to first principles instead of taking
the next plausible patch. Most of what is in this corpus started there: a recurring pain,
rethought from the whole problem down to its root, and closed off so it stops coming back.

That is what this corpus is — a way to run a fleet of AI agents in parallel like a small
studio, safe enough to walk away, honest enough to know it's working.

Two ideas in it are worth handing to anyone doing this kind of work, and both come down to
the same move: taking the trust off the individual agent and putting it into the structure
around it.

- **Safe-by-construction.** Design the dangerous move out of the system rather than rely
  on catching it, and that is most of what this turned out to be. Each session works in
  its own isolated copy of the repo; claiming a piece of work is something exactly one
  session can win; the one step that must happen one-at-a-time — the merge back to the
  shared branch — goes through a single lock. Work reaches the trunk through the land's
  checks, and the guards stop the careless routes around them that they know; a deliberate
  agent can still get past them, and
  [the threat model](../principles/careless-agent-threat-model.md) says so. So the safety
  lives in the shape of the system rather than in how closely you watch it.
- **Prune your own ceremony.** The defenses accrete — a gate, a review pass, a handoff
  note, each one added the day something went wrong. The trap is losing track of which are
  still earning their place and which you now run out of habit. So this one keeps a built-in
  way to ask, of any given check, whether it is still catching anything — an honesty ledger
  that records when a check fires and, just as plainly, when it runs and finds nothing. A
  check that never catches anything is one you can retire, and the ledger is what lets you
  tell the difference instead of guessing. It keeps the system honest with you about which
  of its own defenses are still doing something.

The rest of the corpus is the machinery those two ideas need to actually run — how a
session starts and ends, how work is claimed so two agents never grab the same thing, how
parallel copies of the repo merge back without corrupting each other, when to spawn a
team of agents versus do it yourself, and how to keep the codebase correct when the
"people" editing it are stateless and turn over every session.

It is **prose to read and adapt**, freely given — a record of hard-won experience, not a
tool to install and not a product. Each mechanism is written with its reasoning and the
incident that drove it attached, so you can judge whether it fits your situation before
you adopt it, and skip the ones that don't. Everything specific to the source project is
left out, and each chapter names instead what your project must supply in its place, so
the doctrine around it lifts cleanly into a project of your own.

If you direct AI agents on a codebase and have felt the coordination cost start to bite
— merge collisions, lost context between sessions, work you can't account for — the
chapters below are the defenses, each with the incident that drove it.

## The big ideas

Nine ideas carry the whole corpus. Everything in the individual chapters is one of
these made concrete. Read these nine and you have the shape; descend into a chapter
when you need the mechanism. The first seven are the supervised, present-lead core; the
last two carry the unattended-fleet frontier — read them last, when leaving agents to run
without you becomes the problem.

### 1. Judgement stays human; typing goes to agents

The division of labor everything else serves. Agents generate, search, refactor, and
draft at volume; the human holds the parts that don't delegate well — taste, the call
on whether something is right, and the decision to ship. The whole system is arranged
so the human spends attention on judgement and almost none on mechanics. No agent is the
last word on its own work: each change passes the declared checks and a review by an
agent that did not write it, and the human rules on design. Most of the other ideas exist
to protect this one: to keep the human out of the plumbing, and to put a check between an
agent's confidence and the trunk.
→ realized across the [multi-agent coordination](../practice/multi-agent-coordination-doctrine.md)
chapter (the always-loaded agent brief, model-tier routing), the
[debugging discipline](../practice/debugging-discipline-doctrine.md) (an agent's guessed fix is
never the last word on the cause), and the review idea below. The *how* of the
judgement the human keeps — the register they're briefed in, the altitude they set, and
the trust they grant — is its own craft, in [directing craft](../practice/directing-craft-doctrine.md).

### 2. Concurrency without collision

Many agent sessions run at the same time against one repository, each in its own
working copy. The hazard is shared state: two sessions claiming the same ticket, or
editing the same files and colliding when they merge. The defense is to make claiming a
ticket something exactly one session can win, give each session its own isolated copy
of the repo, and funnel the one step that genuinely must happen one-at-a-time — the
merge back to the shared branch — through a single lock. No server, no database, no
queue; just git refs, worktrees, and a lock file.
→ realized in [the backlog system](../practice/backlog-system-doctrine.md) (claims as
exclusive-create refs) and [the worktree workflow](../practice/worktree-git-workflow-doctrine.md)
(isolation, the merge-lock, liveness).

### 3. One front door in, one gate out

Every unit of agent work, a **session**, starts the same way and ends the same way. It
starts from a ready item, a claim and a clean baseline, and it ends with a review and then
a land that grades the branch with the checks the trunk declares. Bounding work this way
lets the heavy ceremony attach only to the work that needs it, while every land passes
the same checks. The start and the land are the two places the lifecycle is enforced.

Two steps bracket a session. Before it, refinement turns a one-line item into one ready
to build: an intent and a spec, a review by an agent that did not write the spec, then
the step that marks it ready; a claim refuses an item that has not been marked ready.
At its end, the land review has an agent that did not write the change read the diff and
try to disprove it; that review is a promise, not a mechanism.
→ realized in [the session lifecycle](../practice/session-lifecycle-doctrine.md) and
[work-item refinement](../practice/work-item-curation-doctrine.md).

### 4. Durable, re-derivable handoff

An agent session has no memory of its own past, and its context window is volatile — it
can vanish mid-task. So state that needs to survive a session lives in the
**repository**: committed work, a handoff note on the work item, the backlog's own
records — never only in the conversation. A fresh session, started cold, can read the
durable artifacts and pick the work up where it was left. This is what makes
multi-session work and pause/resume safe rather than a gamble on a window staying alive.
→ realized in [the session lifecycle](../practice/session-lifecycle-doctrine.md) (pause/resume, the
handoff block) and [the backlog system](../practice/backlog-system-doctrine.md).

### 5. Mechanical enforcement over habit

Any discipline that lives only as good intention gets skipped — under pressure, by a
newcomer, or by an agent that never absorbed the culture — and the skip is silent until
it costs something. So each discipline is converted into a structure the build itself
checks: a merge gate, a layer-boundary lint, a coverage floor, a never-wipe
migration contract, a self-healing hook. Violating the rule becomes a visible failure
instead of an invisible omission.
→ realized in [engineering discipline](../practice/engineering-discipline-doctrine.md),
[working with the harness](../practice/claude-code-harness-doctrine.md) (the hooks that keep the gate
alive), the [debugging discipline](../practice/debugging-discipline-doctrine.md) (the four phases and
the three-fix stop as procedure over reflex), and the
[rule-authoring doctrine](../practice/rule-authoring-doctrine.md) (evidence a rule's failure, match its
form, and harden it only where it's skipped).

### 6. Measured, attributed cost

A fleet of agent sessions spends real money, and that spend evaporates from view the
moment a session ends. Doctrine you can't measure is unfalsifiable — you can't tell a
discipline that pays for itself from ceremony that doesn't. So every session leaves a
cost trace attributed to its ticket and branch through one shared capture point, and the
standing context every session re-reads is kept on a budget so it can't grow unnoticed.
→ realized in [cost hygiene](../practice/cost-hygiene-doctrine.md).

### 7. Defend the experience in review

A correctness review asks whether the work is well-built. It can't ask the orthogonal
question — whether the person on the receiving end would actually care, or quit. So the
review stage adds read-only **persona reviewers**, vivid and narrow stand-ins for real
user archetypes, beside the craft reviewers, along with explicit defenses against
AI-generated work converging on a generic, average-of-everything look. Convergence is
countered by an adversarial seat — a reviewer whose job is to disprove the work, not
to concur with it.
→ realized in [the persona-reviewer guide](../domains/stakeholder-persona-guide.md) and
[template](../domains/stakeholder-persona-template.md), and in
[frontend anti-slop](../domains/frontend-anti-slop-doctrine.md) and
[prose anti-slop](../domains/prose-anti-slop-doctrine.md) — whose recipe-shaped form the
[rule-authoring doctrine](../practice/rule-authoring-doctrine.md) explains (Part 2).

### 8. Bounded autonomy under a constitutional floor

Ideas 8 and 9 record how unattended sessions were run and what that taught. The system
they came from has since retired its unattended runs; the floor in idea 8 applies to every
session.

Ideas 1–7 assume a human lead in the loop. Pull that lead out — let a session take a work
item, build it, test it, and try to land it with no one watching — and its judgement has to
be replaced by something structural, because there is no one to fall back on. The defense is
a **constitutional floor**: a small set of prohibitions the agent, and any process that
amends the agent's permissions, can never grant away — no destructive or network power, no
writing outside its own workspace, and above all no self-authorized path past the merge gate.
The contract *above* the floor is tunable, even by agents; the floor *below* it moves only by
a human editing code and prose in one reviewed commit. Inside that boundary, an adversarial
**refuter** on every unattended diff replaces the review the absent human would have run —
because self-confirmed green is the cheapest path, not proof.
→ realized in [running a fleet of agents unattended](../practice/bounded-autonomy-doctrine.md).

### 9. Observe the fleet, interrupt on signal

You cannot watch several unattended sessions the way you watch one. So don't: **poll cheap
liveness signals on a slow cadence, classify each session into a fixed taxonomy, handle the
routine outcomes, and escalate only the exceptions.** The load-bearing subtlety is that
liveness is *progress, not presence* — a hung session keeps its process alive and its claim
held, so a supervisor that keys on those calls a dead session healthy; the real signal is
whether its transcript still advances. Sessions **stop at a safe line** and commit rather than
reaching the shared trunk unwatched, and a stuck one is recovered by reap-and-resume, never by
the supervisor taking over its work. You look at the fleet when it asks for you.
→ realized in [running a fleet of agents unattended](../practice/bounded-autonomy-doctrine.md).

## The principles

Four short pages state the positions the chapters rest on. They read best after the nine
ideas and before any chapter.

- [The gate is the product](../principles/gate-is-the-product.md): the part that decides
  what may land is the thing being built, and the rest feeds it or audits it.
- [Promises versus mechanisms](../principles/promises-and-mechanisms.md): each rule says
  whether something enforces it or someone only keeps it.
- [Size the ceremony to the change](../principles/size-the-ceremony.md): review is
  matched to what a change is, and stops when its rounds repeat.
- [The threat model is careless agents](../principles/careless-agent-threat-model.md): the
  gate and the guards are built to stop honest mistakes, and deliberate subversion by an
  agent running as the same user is out of scope, and disclosed.

## The map

Each chapter realizes one or more of the big ideas above:

| Chapter | Realizes | One-line |
|---|---|---|
| [session-lifecycle](../practice/session-lifecycle-doctrine.md) | [3](#3-one-front-door-in-one-gate-out) · [4](#4-durable-re-derivable-handoff) | The session spine: front door in, gate out, pause/resume |
| [backlog-system](../practice/backlog-system-doctrine.md) | [2](#2-concurrency-without-collision) · [4](#4-durable-re-derivable-handoff) | File-per-item backlog; claims as git refs; the stage machine |
| [work-item-curation](../practice/work-item-curation-doctrine.md) | [3](#3-one-front-door-in-one-gate-out) · [5](#5-mechanical-enforcement-over-habit) | The procedure that earns the gate; abstaining is a success state |
| [worktree-git-workflow](../practice/worktree-git-workflow-doctrine.md) | [2](#2-concurrency-without-collision) | Parallel worktrees on one repo without collision |
| [multi-agent-coordination](../practice/multi-agent-coordination-doctrine.md) | [1](#1-judgement-stays-human-typing-goes-to-agents) · [7](#7-defend-the-experience-in-review) | When and how to spawn a team; integrate without corruption |
| [bounded-autonomy](../practice/bounded-autonomy-doctrine.md) | [8](#8-bounded-autonomy-under-a-constitutional-floor) · [9](#9-observe-the-fleet-interrupt-on-signal) | Run agents unattended behind a floor; supervise a fleet by exception |
| [directing-craft](../practice/directing-craft-doctrine.md) | [1](#1-judgement-stays-human-typing-goes-to-agents) · [6](#6-measured-attributed-cost) | The human craft under the machinery: the register you're briefed in, the altitude you set, the trust you grant |
| [engineering-discipline](../practice/engineering-discipline-doctrine.md) | [5](#5-mechanical-enforcement-over-habit) | Turn each habit into a gate, floor, boundary, or census |
| [debugging-discipline](../practice/debugging-discipline-doctrine.md) | [1](#1-judgement-stays-human-typing-goes-to-agents) · [5](#5-mechanical-enforcement-over-habit) | Find the cause before you change anything; three failed fixes means stop |
| [measurement-discipline](../practice/measurement-discipline-doctrine.md) | [1](#1-judgement-stays-human-typing-goes-to-agents) · [5](#5-mechanical-enforcement-over-habit) | Reach for the tool on stakes, not on doubt; distrust the number your own instrument printed |
| [review-stances](../practice/review-stances-doctrine.md) | [1](#1-judgement-stays-human-typing-goes-to-agents) · [7](#7-defend-the-experience-in-review) | Name the stance before you spawn; concurrence is not refutation |
| [rule-authoring](../practice/rule-authoring-doctrine.md) | [5](#5-mechanical-enforcement-over-habit) · [7](#7-defend-the-experience-in-review) | Author rules that hold: evidence the failure, match the form, harden against the excuse |
| [perishable-claims](../practice/perishable-claims-doctrine.md) | [1](#1-judgement-stays-human-typing-goes-to-agents) · [5](#5-mechanical-enforcement-over-habit) | Tag what you measured with its version; re-dating is not re-verifying |
| [cost-hygiene](../practice/cost-hygiene-doctrine.md) | [6](#6-measured-attributed-cost) | Measure and attribute spend; budget the standing context |
| [claude-code-harness](../practice/claude-code-harness-doctrine.md) | [1](#1-judgement-stays-human-typing-goes-to-agents) · [5](#5-mechanical-enforcement-over-habit) | Make a permission-aware harness pull its weight |
| [frontend-anti-slop](../domains/frontend-anti-slop-doctrine.md) | [7](#7-defend-the-experience-in-review) | Break the model's default look; look before you change |
| [prose-anti-slop](../domains/prose-anti-slop-doctrine.md) | [7](#7-defend-the-experience-in-review) | Name the failure modes of generated text; read before you write |
| [stakeholder-persona-guide](../domains/stakeholder-persona-guide.md) | [7](#7-defend-the-experience-in-review) | Build and deploy a roster of persona reviewers |
| [stakeholder-persona-template](../domains/stakeholder-persona-template.md) | [7](#7-defend-the-experience-in-review) | The authoring scaffold for one persona |

**The one reading-path that matters.** If you read three chapters in order, read
[session-lifecycle](../practice/session-lifecycle-doctrine.md) (the spine), then
[backlog-system](../practice/backlog-system-doctrine.md) (what the spine operates on), then
[worktree-git-workflow](../practice/worktree-git-workflow-doctrine.md) (how the concurrency
underneath stays safe). Those three are the operating core; the rest are independent and
read in any order, when their problem becomes yours.

**Prefer to see it run before you read it named?** This page defines each part on its own.
Its companion on-ramp, [**A day in the life**](day-in-the-life.md), follows one work
item from first filing to merge, retold at three depths — the present-lead ideas (1–7)
shown catching real falls, in the order a working afternoon meets them. (Ideas 8–9, the
unattended fleet, live in their own chapter — a working afternoon with a human present
doesn't meet them.) Read either first; they're built to be read together.

---

New to the corpus? You're in the right place — descend into a chapter from the map above
when its problem is yours. Adapting it to your project? Every decision is gathered in
[`adapting.md`](../adapting.md); how this repository is checked and tagged is in
[`maintaining.md`](../maintaining.md), and what hidwid-tools implements of each chapter is in
[`implementations.md`](../implementations.md).
