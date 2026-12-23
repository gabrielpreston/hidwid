# Start here: what this method is and how it fits together

> **In one line.** A working method for running a real software project where one
> person directs a team of AI coding agents: the mechanisms that keep that fast, and
> the reasons each one earns its place.

> **This is written abstract-first, on purpose, and is meant to be compiled, not read
> raw.** It is written from the general shape down. Each chapter names the things a
> project must supply for itself, such as its base branch or its linter, and leaves the
> values to the project. Leaving them out is what makes it portable, but for a reader who
> thinks concrete-first it is hard to hold in mind: "the linter" and "the base branch"
> have to be translated into one's own stack on every line.
> So here is one
> chapter's worth of those values already supplied for a plain stack: a solo developer
> on GitHub Actions, using npm, merging to `main`. The base branch is `main`. The gate is
> `npm run lint && tsc --noEmit && npm test`, and the linter it runs is ESLint. The gate
> runs when a session opens, before it closes, and again when the branch lands. The
> commit-type prefixes are `feat`, `fix` and `infra`. The merge-lock
> is a local lockfile that serializes merges so two sessions never write `main` at once,
> and CI is the GitHub Actions workflow that re-runs the gate on push.
>
> That is what every chapter reads like once its values are supplied. To get the same
> thing for another stack, hand the method to a coding agent and have it work out the
> values the project must supply, then check its work against the example above,
> because an agent will cheerfully invent a value it could not infer. A prompt to adapt:
>
> > Read this method: `start/overview.md` first, then `adapting.md`, then
> > the chapters they point to. It is an abstract, project-agnostic method for
> > directing AI coding agents, and each chapter names things a project must supply for
> > itself. Work out the values this project must supply: read my repo first, and ask me
> > only what you cannot infer from it. Then give me (1) a table of the values this
> > project must supply, each with its value for my stack, (2) which chapters are
> > load-bearing for my setup and which I can skip, and (3) the mechanisms to adopt
> > first. Flag anything that does not fit my setup instead of forcing it.
>
> Then read the chapters it flags as the ones that matter. The agent's answer is a
> concrete version that fits in one head; what is worth keeping is still the reader's call.

> **Built for one setup; check the setup first.** This came out of a single developer
> running the Claude Code CLI on a local machine, with agents coordinating through
> one shared git checkout and git worktrees for parallelism. The claiming, the
> merge-lock and the liveness probe are welded to that shape.
> It has since run across several hosts, with a caveat: the board still has one writer,
> and the merge-lock is still one machine's. A team, cloud agents with no shared disk, a
> non-git VCS or a required pull-request merge each leave parts of this that do not
> transfer as written. Read
> [When this fits, and when it doesn't](fit.md#when-this-fits-and-when-it-doesnt) before
> adopting anything.

## The pitch

I build software on my own, and over the last year or two what one person can take on has
changed. A coding agent does the typing, tracks down a bug, refactors across a whole
codebase, and I can run more than one at a time, so I can carry a project that used to need
a team. I build the project itself by feel, but I'm a systems thinker and an automation
builder underneath, and most of what I actually do here is loop engineering, wrapping enough
structure around the feel that I can trust what comes out.

What I kept running into is that the tools are good enough to hand real work to and too raw
to leave unwatched. Run several agents at once, across several copies of the same project,
and they will overwrite each other's work, re-solve the same thing twice, merge half-finished
code, and agree with each other while being wrong. So the problem was never how capable the
agents are. It was how to get work I could rely on out of a fleet I couldn't fully trust,
without spending all the time back on watching them that I ran them to save.

Watching did help, but not the way I expected. In the moment it caught the obvious misfires:
a failed action, a detail misread. What actually moved things was slower, and it cut
against the grain of the tools: left to themselves, agents add. They extend whatever is
already there, agree with where you point them, and rarely stop to ask whether the frame
itself is wrong, so fixes pile up while the real cause stays put.

None of this was designed up front. I knew the shape I was after, not the rough edges;
those turned up by running into them. The improvements that held came from noticing the same
pain surface again and again, and forcing the work back to first principles instead of taking
the next plausible patch. Most of what is in this method started there: a recurring pain,
rethought from the whole problem down to its root, and closed off so it stops coming back.

That is what this method is: a way to run a fleet of AI agents in parallel like a small
studio, safe enough to hand real work to, honest enough to know it's working.

Two ideas in it are worth handing to anyone doing this kind of work, and both come down to
the same move: taking the trust off the individual agent and putting it into the structure
around it.

- **Safe-by-construction.** Design the dangerous move out of the system rather than rely
  on catching it, and that is most of what this turned out to be. Each session works in
  its own isolated copy of the repo; claiming a piece of work is something exactly one
  session can win; the one step that must happen one at a time, the merge back to the
  shared branch, goes through a single lock. Work reaches the trunk through the land's
  checks, and the guards stop the careless routes around them that they know; a deliberate
  agent can still get past them, and
  [the threat model](../principles/careless-agent-threat-model.md) says so. So the safety
  lives in the shape of the system rather than in how closely you watch it.
- **Prune your own ceremony.** The defenses accrete: a gate, a review pass, a handoff
  note, each one added the day something went wrong. The trap is losing track of which are
  still earning their place and which you now run out of habit. So this one keeps a built-in
  way to ask, of any given check, whether it is still catching anything: an honesty ledger
  that records when a check fires and, just as plainly, when it runs and finds nothing. A
  check that never catches anything is one you can retire, and the ledger is what lets you
  tell the difference instead of guessing. It keeps the system honest with you about which
  of its own defenses are still doing something.

The rest of the method is the machinery those two ideas need to actually run: how a
session starts and ends, how work is claimed so two agents never grab the same thing, how
parallel copies of the repo merge back without corrupting each other, when to spawn a
team of agents versus do it yourself, and how to keep the codebase correct when the
"people" editing it are stateless and turn over every session.

It is prose to read and adapt, freely given: a record of hard-won experience, not a
tool to install and not a product. Each mechanism is written with its reasoning and the
incident that drove it attached, so you can judge whether it fits your situation before
you adopt it, and skip the ones that don't. Everything specific to the source project is
left out, and each chapter names instead what your project must supply in its place, so
the method around it lifts cleanly into a project of your own.

If you direct AI agents on a codebase and have felt the coordination cost start to bite
(merge collisions, lost context between sessions, work you can't account for), the
chapters below are the defenses, each with the incident that drove it.

## The big ideas

Nine ideas carry the method, and each chapter makes one or more of them concrete. The nine
give the shape; a chapter gives the mechanism. The first seven are the core, with a human
lead present. The last two are the floor that holds under every session and the way a lead
supervises its lanes, with what the retired unattended runs taught.

### 1. Judgement stays human; typing goes to agents

The division of labor everything else serves. Agents generate, search, refactor, and
draft at volume; the human holds the parts that don't delegate well: taste, the call
on whether something is right, and the design decisions. The whole system is arranged
so the human spends attention on judgement and almost none on mechanics. No agent is the
last word on its own work: each change passes the declared checks and a review by an
agent that did not write it, and the human rules on design. Most of the other ideas exist
to protect this one: to keep the human out of the plumbing, and to put a check between an
agent's confidence and the trunk.
→ realized across the [multi-agent coordination](../practice/multi-agent-coordination.md)
chapter (one constitution every lane inherits, a model per role), the
[debugging discipline](../practice/debugging-discipline.md) (an agent's guessed fix is
never the last word on the cause), and the review idea below. The craft of the judgement
the human keeps is its own chapter, [directing craft](../practice/directing-craft.md): the
interview before acting, the register the director is briefed in, the altitude the director
sets, and the trust the director grants.

### 2. Concurrency without collision

Many agent sessions run at the same time against one repository, each in its own
working copy. The hazard is shared state: two sessions claiming the same ticket, or
editing the same files and colliding when they merge. The defense is to make claiming a
ticket something exactly one session can win, give each session its own isolated copy
of the repo, and funnel the one step that must happen one at a time, the merge back to
the shared branch, through a single lock. No server, no database, no
queue; just git refs, worktrees, and a lock file.
→ realized in [the backlog system](../practice/backlog-system.md) (claims as
exclusive-create refs) and [the worktree workflow](../practice/worktree-git-workflow.md)
(isolation, the merge-lock, liveness).

### 3. One front door in, one gate out

Every unit of agent work, a **session**, starts the same way and ends the same way. It
starts from a ready item, a claim and a clean baseline. It ends with an early run of the
gate, a review, the item closed on its branch, and then a land that grades the branch with
the checks the trunk declares. Bounding work this way
lets the heavy ceremony attach only to the work that needs it, while every land passes
the same checks. The start and the land are the two places the lifecycle is enforced.

Two steps bracket a session. Before it, refinement turns a one-line item into one ready
to build: an intent and a spec, a review by an agent that did not write the spec, then
the step that marks it ready; a claim refuses an item that is not at ready.
At its end, the land review has an agent that did not write the change read the diff and
try to disprove it; that review is a promise, not a mechanism.
→ realized in [the session lifecycle](../practice/session-lifecycle.md) and
[work-item refinement](../practice/work-item-curation.md).

### 4. Durable, re-derivable handoff

An agent session has no memory of its own past, and its context window is volatile: it
can vanish mid-task. So state that needs to survive a session lives in the
**repository**: committed work, a handoff note on the work item, the backlog's own
records, never only in the conversation. A fresh session, started cold, can read the
durable artifacts and pick the work up where it was left. This is what makes
multi-session work and pause/resume safe rather than a gamble on a window staying alive.
→ realized in [the session lifecycle](../practice/session-lifecycle.md) (pause/resume, the
handoff block) and [the backlog system](../practice/backlog-system.md).

### 5. Mechanical enforcement over habit

Any discipline that lives only as good intention gets skipped, under pressure, by a
newcomer, or by an agent that never absorbed the culture, and the skip is silent until
it costs something. So each discipline is converted into a structure the build itself
checks: a merge gate, a layer-boundary lint, a coverage floor, a never-wipe
migration contract, a self-healing hook. Violating the rule becomes a visible failure
instead of an invisible omission.
→ realized in [engineering discipline](../practice/engineering-discipline.md),
[working with the harness](../practice/claude-code-harness.md) (the hooks that keep the gate
alive), the [debugging discipline](../practice/debugging-discipline.md) (the four phases and
the three-fix stop as procedure over reflex), and the
[rule-authoring chapter](../practice/rule-authoring.md) (evidence a rule's failure, match its
form, and harden it only where it's skipped).

### 6. Measured, attributed cost

A fleet of agent sessions spends real money, and that spend evaporates from view the
moment a session ends. A method that cannot be measured is unfalsifiable: there is no
telling a discipline that pays for itself from ceremony that does not. So every session
leaves a cost trace attributed to its work item and branch through one shared capture
point, and the standing context every session re-reads is kept on a budget so it can't
grow unnoticed. The human sets a ceiling on a shared usage quota and a cap on how many
agents run at once.
→ realized in [cost hygiene](../practice/cost-hygiene.md).

### 7. Defend the experience in review

A correctness review asks whether the work is well-built. It can't ask the orthogonal
question: whether the person on the receiving end would actually care, or quit. So the
review stage adds read-only **persona reviewers**, vivid and narrow stand-ins for real
user archetypes, beside the craft reviewers, along with explicit defenses against
AI-generated work converging on a generic, average-of-everything look. Convergence is
countered by an adversarial seat: a reviewer whose job is to disprove the work, not
to concur with it.
→ realized in [the persona-reviewer guide](../domains/stakeholder-persona-guide.md) and
[template](../domains/stakeholder-persona-template.md), and in
[frontend anti-slop](../domains/frontend-anti-slop.md) and
[prose anti-slop](../domains/prose-anti-slop.md), the recipe family whose form the
[rule-authoring chapter](../practice/rule-authoring.md)'s form section explains.

### 8. Bounded autonomy under a constitutional floor

A lead session dispatches agents into lanes, each in its own worktree and on its own branch,
and lands what they hand back, after the declared checks and a review by an agent that did not
write the change. Under every session, a lead, a lane or any other, lies a **constitutional
floor**: a short list of prohibitions that neither the agent nor any process that amends its
permissions may grant away, and which a human changes. It forbids destruction past the
session's own worktree and any network write beyond two named pushes; writing outside the
session's own worktree; and any self-authorized way past the land's checks. The prohibitions
are fixed. What holds each of them today is graded: a mechanism, a tripwire, a record, or no
holder beyond a promise, and the chapter says which, arm by arm.

The floor came from unattended sessions, run by an orchestrator that is now retired, which
took a work item, built it, tested it and tried to land it with no one watching. Its rule
was that every unattended change be disproved by an independent refuter, a critic told to
assume the change was wrong, before it landed, standing in for the review the absent human
would have given.
→ realized in [bounded autonomy](../practice/bounded-autonomy.md).

### 9. Observe the fleet, interrupt on signal

A lead with several lanes running does not watch each one. It learns how a lane went from the
lane's hand-back; from a message mid-run, when the lane's definition gives it that channel;
and from the notice, before the lead's next write, that the trunk moved. A change should
announce itself, with a timer as the backstop, so a missed signal degrades to a plain look on
the timer and not to silence. One rule outlived the system that taught it: liveness is *progress, not
presence*. A hung session keeps its process alive and its claim held, so a check that keys on
those calls a dead session healthy; a session is alive only while its process runs and its
transcript advanced recently.

The retired supervisor polled cheap liveness signals on a slow cadence, sorted each session
into a fixed set of states, handled the routine outcomes itself and escalated the exceptions.
Its sessions stopped at a safe line, committing and pausing rather than reaching the shared
trunk unwatched, and a stuck one was recovered by reap-and-resume, never by the supervisor
taking over its work.
→ realized in [bounded autonomy](../practice/bounded-autonomy.md).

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
| [session-lifecycle](../practice/session-lifecycle.md) | [3](#3-one-front-door-in-one-gate-out) · [4](#4-durable-re-derivable-handoff) | The session spine: front door in, the gate as a pre-check and the land's verdict, ship or pause, the close order |
| [backlog-system](../practice/backlog-system.md) | [2](#2-concurrency-without-collision) · [4](#4-durable-re-derivable-handoff) | File-per-item backlog; the board first; claims as git refs; the stage machine and the decomposition check |
| [work-item-curation](../practice/work-item-curation.md) | [3](#3-one-front-door-in-one-gate-out) · [5](#5-mechanical-enforcement-over-habit) | The procedure behind the mark-ready step; abstaining is a success |
| [worktree-git-workflow](../practice/worktree-git-workflow.md) | [2](#2-concurrency-without-collision) | Parallel worktrees on one repo without collision; one lock, a fast-forward land, reaping behind guards |
| [multi-agent-coordination](../practice/multi-agent-coordination.md) | [1](#1-judgement-stays-human-typing-goes-to-agents) · [7](#7-defend-the-experience-in-review) | How a lead dispatches lanes and takes their work back; a model per role; a refuter over agreement |
| [bounded-autonomy](../practice/bounded-autonomy.md) | [8](#8-bounded-autonomy-under-a-constitutional-floor) · [9](#9-observe-the-fleet-interrupt-on-signal) | A lead and its lanes inside a fixed floor, each arm's holder named; the retired unattended orchestrator, for what it taught |
| [directing-craft](../practice/directing-craft.md) | [1](#1-judgement-stays-human-typing-goes-to-agents) · [6](#6-measured-attributed-cost) | The human craft under the machinery: the interview, the register the director is briefed in, the altitude set, the trust granted |
| [engineering-discipline](../practice/engineering-discipline.md) | [5](#5-mechanical-enforcement-over-habit) | Turn each habit into a gate, floor, boundary, or census |
| [debugging-discipline](../practice/debugging-discipline.md) | [1](#1-judgement-stays-human-typing-goes-to-agents) · [5](#5-mechanical-enforcement-over-habit) | Find the cause before changing anything; three failed fixes mean stop |
| [measurement-discipline](../practice/measurement-discipline.md) | [1](#1-judgement-stays-human-typing-goes-to-agents) · [5](#5-mechanical-enforcement-over-habit) | Reach for the tool on stakes, not on doubt; distrust the number the project's own instrument printed |
| [review-stances](../practice/review-stances.md) | [1](#1-judgement-stays-human-typing-goes-to-agents) · [7](#7-defend-the-experience-in-review) | Name the stance before dispatching the reviewer; concurrence is not refutation |
| [rule-authoring](../practice/rule-authoring.md) | [5](#5-mechanical-enforcement-over-habit) · [7](#7-defend-the-experience-in-review) | Write rules that hold: evidence the failure, match the form, harden against the excuse, write down the reason |
| [perishable-claims](../practice/perishable-claims.md) | [1](#1-judgement-stays-human-typing-goes-to-agents) · [5](#5-mechanical-enforcement-over-habit) | Tag what was measured with its version; re-dating is not re-verifying |
| [cost-hygiene](../practice/cost-hygiene.md) | [6](#6-measured-attributed-cost) | Measure and attribute spend; a ceiling on shared usage; budget the standing context |
| [claude-code-harness](../practice/claude-code-harness.md) | [1](#1-judgement-stays-human-typing-goes-to-agents) · [5](#5-mechanical-enforcement-over-habit) | Actions the matcher can read, refusals that stop, hooks that heal |
| [frontend-anti-slop](../domains/frontend-anti-slop.md) | [7](#7-defend-the-experience-in-review) | Know the model's default look and break it; look before changing |
| [prose-anti-slop](../domains/prose-anti-slop.md) | [7](#7-defend-the-experience-in-review) | Name the failure modes of generated text; read before writing |
| [stakeholder-persona-guide](../domains/stakeholder-persona-guide.md) | [7](#7-defend-the-experience-in-review) | Build and deploy a roster of persona reviewers |
| [stakeholder-persona-template](../domains/stakeholder-persona-template.md) | [7](#7-defend-the-experience-in-review) | The authoring scaffold for one persona |

The one reading path that matters: three chapters read in order are
[session-lifecycle](../practice/session-lifecycle.md) (the spine), then
[backlog-system](../practice/backlog-system.md) (what the spine operates on), then
[worktree-git-workflow](../practice/worktree-git-workflow.md) (how the concurrency
underneath stays safe). Those three are the operating core; the rest are independent and
read in any order, when their problem arrives. [The fit page](fit.md#where-to-begin) gives
the point at which each chapter starts to pay.

To see it run before reading it named: this page defines each part on its own, and its
companion on-ramp, [A day in the life](day-in-the-life.md), follows one work item from
first filing to merge, retold at three depths, with the present-lead ideas (1 to 7) shown
catching real falls in the order a working afternoon meets them. Ideas 8 and 9 are not beats
of that afternoon; their chapter is [bounded autonomy](../practice/bounded-autonomy.md).
Either page can be read first; they are built to be read together.

---

A reader new to the method descends into a chapter from the map above when its problem
arrives. Every decision a project makes when adapting the method is gathered in
[`adapting.md`](../adapting.md); how this repository is checked and tagged is in
[`maintaining.md`](../maintaining.md), and what hidwid-tools implements of each chapter is in
[`implementations.md`](../implementations.md).
