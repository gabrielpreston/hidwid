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
> `npm run lint && tsc --noEmit && npm test`, run before every commit, and the linter it
> runs is ESLint. The commit-type prefixes are `feat`, `fix` and `infra`. The merge-lock
> is a local lockfile that serializes merges so two sessions never write `main` at once,
> and CI is the GitHub Actions workflow that re-runs the gate on push.
>
> That is what every chapter reads like once its values are supplied. To get the same
> thing for *your* stack, hand the corpus to a coding agent and have it work out the
> values your project must supply — then check its work against the example above,
> because an agent will cheerfully invent a value it could not infer. A prompt to adapt:
>
> > Read this doctrine corpus — `OVERVIEW.md` first, then `adapting.md`, then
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
> [When this fits, and when it doesn't](#when-this-fits-and-when-it-doesnt) before you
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
  shared branch — goes through a single lock. Nothing an agent does mid-session can reach
  the trunk unchecked, so the safety lives in the shape of the system rather than in how
  closely you watch it.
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

## When this fits, and when it doesn't

This corpus is one person's answer to "how do I run a fleet of coding agents without it
turning into chaos," written down so you can see the moving parts and take what works for
you. It is not a standard to conform to. Before you adopt a mechanism, check it against
the setup the whole thing assumes — because some of the defenses are welded to that setup
and quietly stop working outside it. A mechanism that silently half-works is worse than
one you knowingly skipped.

The setup it was built for: a **single developer**, running the **Claude Code CLI on a
local machine**, with agents coordinating through **one shared git checkout** and using
**git worktrees** for parallelism. Each line below is a way your situation might differ —
what still transfers, what doesn't, and why.

- **Concurrency — worktrees on a shared filesystem.** Fits when every session is a git
  worktree under one `.git` on one machine. The isolation, the merge-lock, and the
  stale-claim cleanup are single-machine, single-filesystem mechanisms (an OS file lock,
  a local ref). Agents spread across machines, or a cloud fleet with no shared disk, need
  different primitives for all three. The *ideas* — isolate work, serialize the merge,
  probe liveness — carry; the *implementations* don't.
- **Version control — git, and its atomic ref-creation.** Claiming a work item leans on
  git's exclusive-create (`O_CREAT|O_EXCL`) ref semantics on a local filesystem, so
  exactly one session wins a race for the same ticket. A different VCS, or git reached
  over a network backend, needs its own atomic primitive — verify it before you trust the
  claim model not to hand the same work to two agents.
- **Harness — a permission-gated CLI with a heartbeat.** Pause/resume and liveness ride a
  session heartbeat the Claude Code harness exports. Porting to a different agent (or a
  raw API loop) is the harder half: swapping the filesystem is easy, supplying a
  compatible liveness signal is not.
- **One human in the loop.** Every design call, type-system lock, and integration
  decision routes to a single, continuously-available lead who is the last word. On a
  team, "ask the lead" turns into a bottleneck and "who owns the trunk" becomes a real
  question this doctrine doesn't answer — the coordination model assumes exactly one
  arbiter.
- **Trust — broad local permissions, a layered merge.** Agents here run with wide local
  tool access. Each merge passes the declared checks and a review by an agent that did not
  write the change, and the human rules on design. Least-privilege agent permissions,
  mandatory multi-reviewer sign-off, or compliance that gates every AI-written change all
  break that assumption. The mechanics still run; the trust posture
  is a solo-developer tradeoff, not a team-safe one.
- **Cost — one wallet, one ledger.** The spend discipline assumes one person can see the
  bill and judge whether a session paid for itself. A shared key across a team, or spend
  routed through procurement with no per-session visibility, removes the signal the whole
  cost-hygiene chapter feeds on.
- **Merge — direct-to-trunk, not pull-request-gated.** The worktree + merge-lock flow *is*
  the review ceremony; it merges branches straight to the trunk. If your shop *requires*
  pull requests — enforced branch protection, required reviewers — the merge mechanics
  don't apply as written; that's a structural mismatch, not a tuning knob. If PRs are your
  habit but not enforced, it's an adaptation: keep the human-as-lead as the reviewer and
  add a PR step to the close gate.

These limits also show up further down, at the mechanism level — the merge-lock chapter
notes its single-machine assumption, the claim-liveness section notes its single-
filesystem one. This is the aggregated version: the place to decide go/no-go before you
descend.

One framing note, because the ground is moving: this is built for **local-machine-rooted**
agents, and cloud-run agents are fast becoming the norm. Read the cloud cases above not as
"fringe, ignore them" but as "the local-rooted mechanisms here will need cloud-native
equivalents, and those aren't in this corpus yet." Worktree isolation, the merge-lock, and
the liveness probe are the three that will need them first.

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
so the human spends attention on judgement and almost none on mechanics, and so an
agent is never the last word on whether work is correct. Most of the other six ideas
exist to protect this one: to keep the human out of the plumbing, and to put a check
between an agent's confidence and the trunk.
→ realized across the [multi-agent coordination](multi-agent-coordination-doctrine.md)
chapter (the always-loaded agent brief, model-tier routing), the
[debugging discipline](debugging-discipline-doctrine.md) (an agent's guessed fix is
never the last word on the cause), and the review idea below. The *how* of the
judgement the human keeps — the register they're briefed in, the altitude they set, and
the trust they grant — is its own craft, in [directing craft](directing-craft-doctrine.md).

### 2. Concurrency without collision

Many agent sessions run at the same time against one repository, each in its own
working copy. The hazard is shared state: two sessions claiming the same ticket, or
editing the same files and colliding when they merge. The defense is to make claiming a
ticket something exactly one session can win, give each session its own isolated copy
of the repo, and funnel the one step that genuinely must happen one-at-a-time — the
merge back to the shared branch — through a single lock. No server, no database, no
queue; just git refs, worktrees, and a lock file.
→ realized in [the backlog system](backlog-system-doctrine.md) (claims as
exclusive-create refs) and [the worktree workflow](worktree-git-workflow-doctrine.md)
(isolation, the merge-lock, liveness).

### 3. One front door in, one gate out

Every unit of agent work — a **session** — enters through a single router that
classifies what kind of work it is, and exits through a single close ceremony that runs
the validation gate before anything merges. Bounding work this way means the heavy
ceremony attaches only to the work that needs it, and nothing reaches the shared trunk
without passing the same checks. The entry router and the exit gate are the two places
the whole lifecycle is enforced.
→ realized in [the session lifecycle](session-lifecycle-doctrine.md).

### 4. Durable, re-derivable handoff

An agent session has no memory of its own past, and its context window is volatile — it
can vanish mid-task. So state that needs to survive a session lives in the
**repository**: committed work, a handoff note on the work item, the backlog's own
records — never only in the conversation. A fresh session, started cold, can read the
durable artifacts and pick the work up where it was left. This is what makes
multi-session work and pause/resume safe rather than a gamble on a window staying alive.
→ realized in [the session lifecycle](session-lifecycle-doctrine.md) (pause/resume, the
handoff block) and [the backlog system](backlog-system-doctrine.md).

### 5. Mechanical enforcement over habit

Any discipline that lives only as good intention gets skipped — under pressure, by a
newcomer, or by an agent that never absorbed the culture — and the skip is silent until
it costs something. So each discipline is converted into a structure the build itself
checks: a pre-commit gate, a layer-boundary lint, a coverage floor, a never-wipe
migration contract, a self-healing hook. Violating the rule becomes a visible failure
instead of an invisible omission.
→ realized in [engineering discipline](engineering-discipline-doctrine.md),
[working with the harness](claude-code-harness-doctrine.md) (the hooks that keep the gate
alive), the [debugging discipline](debugging-discipline-doctrine.md) (the four phases and
the three-fix stop as procedure over reflex), and the
[rule-authoring doctrine](rule-authoring-doctrine.md) (evidence a rule's failure, match its
form, and harden it only where it's skipped).

### 6. Measured, attributed cost

A fleet of agent sessions spends real money, and that spend evaporates from view the
moment a session ends. Doctrine you can't measure is unfalsifiable — you can't tell a
discipline that pays for itself from ceremony that doesn't. So every session leaves a
cost trace attributed to its ticket and branch through one shared capture point, and the
standing context every session re-reads is kept on a budget so it can't grow unnoticed.
→ realized in [cost hygiene](cost-hygiene-doctrine.md).

### 7. Defend the experience in review

A correctness review asks whether the work is well-built. It can't ask the orthogonal
question — whether the person on the receiving end would actually care, or quit. So the
review stage adds read-only **persona reviewers**, vivid and narrow stand-ins for real
user archetypes, beside the craft reviewers, along with explicit defenses against
AI-generated work converging on a generic, average-of-everything look. Convergence is
countered by an adversarial seat — a reviewer whose job is to disprove the work, not
to concur with it.
→ realized in [the persona-reviewer guide](stakeholder-persona-guide.md) and
[template](stakeholder-persona-template.md), and in
[frontend anti-slop](frontend-anti-slop-doctrine.md) and
[prose anti-slop](prose-anti-slop-doctrine.md) — whose recipe-shaped form the
[rule-authoring doctrine](rule-authoring-doctrine.md) explains (Part 2).

### 8. Bounded autonomy under a constitutional floor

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
→ realized in [running a fleet of agents unattended](bounded-autonomy-doctrine.md).

### 9. Observe the fleet, interrupt on signal

You cannot watch several unattended sessions the way you watch one. So don't: **poll cheap
liveness signals on a slow cadence, classify each session into a fixed taxonomy, handle the
routine outcomes, and escalate only the exceptions.** The load-bearing subtlety is that
liveness is *progress, not presence* — a hung session keeps its process alive and its claim
held, so a supervisor that keys on those calls a dead session healthy; the real signal is
whether its transcript still advances. Sessions **stop at a safe line** and commit rather than
reaching the shared trunk unwatched, and a stuck one is recovered by reap-and-resume, never by
the supervisor taking over its work. You look at the fleet when it asks for you.
→ realized in [running a fleet of agents unattended](bounded-autonomy-doctrine.md).

## The map

Each chapter realizes one or more of the big ideas above:

| Chapter | Realizes | One-line |
|---|---|---|
| [session-lifecycle](session-lifecycle-doctrine.md) | [3](#3-one-front-door-in-one-gate-out) · [4](#4-durable-re-derivable-handoff) | The session spine: front door in, gate out, pause/resume |
| [backlog-system](backlog-system-doctrine.md) | [2](#2-concurrency-without-collision) · [4](#4-durable-re-derivable-handoff) | File-per-item backlog; claims as git refs; the stage machine |
| [work-item-curation](work-item-curation-doctrine.md) | [3](#3-one-front-door-in-one-gate-out) · [5](#5-mechanical-enforcement-over-habit) | The procedure that earns the gate; abstaining is a success state |
| [worktree-git-workflow](worktree-git-workflow-doctrine.md) | [2](#2-concurrency-without-collision) | Parallel worktrees on one repo without collision |
| [multi-agent-coordination](multi-agent-coordination-doctrine.md) | [1](#1-judgement-stays-human-typing-goes-to-agents) · [7](#7-defend-the-experience-in-review) | When and how to spawn a team; integrate without corruption |
| [bounded-autonomy](bounded-autonomy-doctrine.md) | [8](#8-bounded-autonomy-under-a-constitutional-floor) · [9](#9-observe-the-fleet-interrupt-on-signal) | Run agents unattended behind a floor; supervise a fleet by exception |
| [directing-craft](directing-craft-doctrine.md) | [1](#1-judgement-stays-human-typing-goes-to-agents) · [6](#6-measured-attributed-cost) | The human craft under the machinery: the register you're briefed in, the altitude you set, the trust you grant |
| [engineering-discipline](engineering-discipline-doctrine.md) | [5](#5-mechanical-enforcement-over-habit) | Turn each habit into a gate, floor, boundary, or census |
| [debugging-discipline](debugging-discipline-doctrine.md) | [1](#1-judgement-stays-human-typing-goes-to-agents) · [5](#5-mechanical-enforcement-over-habit) | Find the cause before you change anything; three failed fixes means stop |
| [measurement-discipline](measurement-discipline-doctrine.md) | [1](#1-judgement-stays-human-typing-goes-to-agents) · [5](#5-mechanical-enforcement-over-habit) | Reach for the tool on stakes, not on doubt; distrust the number your own instrument printed |
| [review-stances](review-stances-doctrine.md) | [1](#1-judgement-stays-human-typing-goes-to-agents) · [7](#7-defend-the-experience-in-review) | Name the stance before you spawn; concurrence is not refutation |
| [rule-authoring](rule-authoring-doctrine.md) | [5](#5-mechanical-enforcement-over-habit) · [7](#7-defend-the-experience-in-review) | Author rules that hold: evidence the failure, match the form, harden against the excuse |
| [perishable-claims](perishable-claims-doctrine.md) | [1](#1-judgement-stays-human-typing-goes-to-agents) · [5](#5-mechanical-enforcement-over-habit) | Tag what you measured with its version; re-dating is not re-verifying |
| [cost-hygiene](cost-hygiene-doctrine.md) | [6](#6-measured-attributed-cost) | Measure and attribute spend; budget the standing context |
| [claude-code-harness](claude-code-harness-doctrine.md) | [1](#1-judgement-stays-human-typing-goes-to-agents) · [5](#5-mechanical-enforcement-over-habit) | Make a permission-aware harness pull its weight |
| [frontend-anti-slop](frontend-anti-slop-doctrine.md) | [7](#7-defend-the-experience-in-review) | Break the model's default look; look before you change |
| [prose-anti-slop](prose-anti-slop-doctrine.md) | [7](#7-defend-the-experience-in-review) | Name the failure modes of generated text; read before you write |
| [stakeholder-persona-guide](stakeholder-persona-guide.md) | [7](#7-defend-the-experience-in-review) | Build and deploy a roster of persona reviewers |
| [stakeholder-persona-template](stakeholder-persona-template.md) | [7](#7-defend-the-experience-in-review) | The authoring scaffold for one persona |

**The one reading-path that matters.** If you read three chapters in order, read
[session-lifecycle](session-lifecycle-doctrine.md) (the spine), then
[backlog-system](backlog-system-doctrine.md) (what the spine operates on), then
[worktree-git-workflow](worktree-git-workflow-doctrine.md) (how the concurrency
underneath stays safe). Those three are the operating core; the rest are independent and
read in any order, when their problem becomes yours.

**Prefer to see it run before you read it named?** This page defines each part on its own.
Its companion on-ramp, [**A day in the life**](A-DAY-IN-THE-LIFE.md), follows one work
item from first filing to merge, retold at three depths — the present-lead ideas (1–7)
shown catching real falls, in the order a working afternoon meets them. (Ideas 8–9, the
unattended fleet, live in their own chapter — a working afternoon with a human present
doesn't meet them.) Read either first; they're built to be read together.

## Glossary

The shared vocabulary you'll meet across the chapters. Each term is defined fully where
it's load-bearing; this is the quick reference.

- **Session** — one bounded unit of agent work, from entry-router to close-gate. The
  atom the lifecycle operates on.
- **The gate** — the validate step run before every commit and at session close: lint +
  typecheck + test. Called the merge gate at its first use in a chapter; elsewhere,
  required checks or a quality gate. Referenced everywhere; defined in the engineering
  chapter.
- **Ruling** — a decision the human made and recorded, which sessions then follow rather
  than decide again.
- **Epic** — a parent item that groups child tickets under one outcome. It is never claimed
  or worked itself. Once every child ticket is closed, a delivered epic closes as done
  through its close check, and one that delivered nothing is retired instead. Defined in
  the backlog chapter.
- **Close check** — an epic's own condition for closing: a stanza that re-reads the epic's
  intent against its roster of child tickets and says whether anything went unowned. Not
  the session's close gate, which runs the gate at the end of a session.
- **Claim** — a record that exactly one session owns a work item, implemented as an
  exclusive-create git ref so two sessions can't both win it.
- **Worktree** — an isolated working copy of the repo sharing one `.git` database; one
  per concurrent session.
- **Trunk / base branch** — the shared branch sessions sync from and merge back into
  (e.g. `main`).
- **Land** — reach the trunk under the merge-lock, either as a branch merged back once the
  gate has passed, or, where work items live in the project tree, as a newly filed work
  item cherry-picked there on its own commit.
  Elsewhere this is a merge, a land or a submit.
- **Merge-lock** — the single-holder lock that serializes the merge-back-to-trunk step,
  the one moment concurrency must be funnelled to one writer.
- **Liveness** — the probe that tells a dead session's abandoned claim from a live
  session's held one, so stale work can be reclaimed safely.
- **Ready-check** — the ordered pre-work check a session passes before touching code.
- **Release-on-pause** — ending a session mid-work by dropping the claim but keeping the
  branch, so a fresh session can adopt and continue from durable state.
- **Persona reviewer** — a read-only agent that reacts to an artifact as a specific user
  archetype would, beside the craft reviewers.
- **Seat** — a role in the work or in a review, held by the human or by an agent: the
  director's seat the human sits in, a persona reviewer's seat, the adversarial seat whose
  job is to disprove the work.
- **Constitutional floor** — the small set of human-only prohibitions an unattended agent,
  and any process that amends its permissions, can never grant away; changed only by a human
  in a reviewed commit. Defined in the bounded-autonomy chapter.
- **Unattended / autonomous session** — an agent session that takes a work item, builds,
  tests, and tries to land it with no human watching; confined by a permission scope and the
  floor.
- **Liveness is progress, not presence** — the rule that a session is "alive" only if its
  transcript is still advancing, not merely because its process runs or its claim is held —
  the signal that distinguishes a working session from a hung one.
- **Stop at a safe line** — the default that an unattended session commits and pauses rather
  than merging to the shared trunk itself; reaching the trunk needs an explicit, un-self-
  grantable authorization.
- **Reap-and-resume** — recovering a stuck unattended session by killing it and releasing its
  claim, then resuming its committed branch in a fresh session — never by the supervisor
  taking the work over in place.

---

New to the corpus? You're in the right place — descend into a chapter from the map above
when its problem is yours. Adapting it to your project? Every decision is gathered in
[`adapting.md`](adapting.md); maintenance and re-publish steps are in
[`MAINTAIN.md`](MAINTAIN.md).
