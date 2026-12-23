# Solo-with-agents engineering method

This repository says how the method works and why. A separate repository, hidwid-tools,
implements it; [`implementations.md`](implementations.md) maps what it does for each chapter,
at the hidwid-tools release the page names.

A portable method of chapters for running a software project where one person
directs a team of AI coding agents across many concurrent worktrees, under a
permission-aware CLI harness. It is the project-agnostic form of a working method: the
mechanisms, and the reasons for them. Each chapter names the things a
project must supply for itself, such as its base branch or its linter. None of this
began as a spec: each mechanism was pulled from a running project after a specific pain
forced it in, and the method keeps growing as new pain surfaces.

It is prose to read and adapt: there is no runnable tool here. Where a chapter describes
what a tool must guarantee, it gives the shape and the contract, not the implementation,
which lives in hidwid-tools (see What's not here, below).

> New readers start with [`start/overview.md`](start/overview.md): a plain-language pitch, the
> nine big ideas the whole method rests on, and a map of which chapter realizes which
> idea. This README is the navigation desk; the overview is the on-ramp above it.

> The abstraction is by design: the method is written to be filled in for a stack, not read
> as is. The overview opens with a prompt that hands the method to a coding agent and has it
> work out every value a project must supply, so what comes back is already in the project's
> terms. Its work is still checked, and what to adopt is still a judgement.

## Who this is for

Whoever stands up the operating discipline, a person or an agent, for a
repo where:

- AI agents do most of the typing, and the human holds judgement, taste and the design
  decisions.
- Multiple sessions/worktrees run concurrently against one repo and must not
  collide on a shared index or double-claim work.
- Work spans multiple sessions and needs durable, re-derivable handoff.
- A permission-gated harness (Claude Code or similar) mediates every action.

A solo, single-stream repo with no agents needs little of this machinery, though the
engineering-discipline, cost-hygiene and frontend-anti-slop chapters still pay their way
there. [The fit page](start/fit.md#where-to-begin) says where most chapters start to pay.

The concurrency, claim and merge machinery assumes a
single developer on a local machine, one shared git checkout, git worktrees, and
direct-to-trunk merges. It has since run across several hosts by keeping one writer: one
host writes the board, the others send it board work as requests, and each machine's
merge-lock covers only its own checkout.
Teams, cloud agents without a shared filesystem, a non-git VCS,
or a PR-required merge model each break one or more of those assumptions, sometimes as a
clean adaptation, sometimes as a structural mismatch. [`start/fit.md`](start/fit.md#when-this-fits-and-when-it-doesnt)
walks each axis with what transfers and what doesn't; it is read before the concurrency or
merge mechanics are adopted.

## How to navigate

A newcomer reads [`start/overview.md`](start/overview.md) first: it carries the pitch, the
nine big ideas, and a map. For the same material in motion rather than named one at a
time, [`start/day-in-the-life.md`](start/day-in-the-life.md) walks one work item from first
filing to merge at three depths. From there, the spine is session-lifecycle (one front door in,
one gate out) and backlog-system (what the lifecycle operates on); the rest are
independent and read in any order.

The four principles, listed in the table after the two on-ramps, are short pages that
state the positions the chapters rest on. They read best after the overview.

An agent starts at [`llms.txt`](llms.txt), which maps every page by reader, and
[`AGENTS.md`](AGENTS.md), which says what to read before changing this repository.

| File | What it covers | Read it when |
|---|---|---|
| [`start/overview.md`](start/overview.md) | The on-ramp: plain-language pitch, the nine big ideas, the map of chapter to idea, the one reading path; the [glossary](start/glossary.md) and the [fit page](start/fit.md) sit beside it | New to the method, or wanting the shape before the mechanisms |
| [`start/day-in-the-life.md`](start/day-in-the-life.md) | The companion on-ramp: one slice of a lead and its lanes, start to finish, retold at three depths (the happy path, what held it up, failing safely); doubles as a story-shaped index into the chapters | The overview's parts have been read, and the next step is to watch them run together under load |
| [`principles/gate-is-the-product.md`](principles/gate-is-the-product.md) | A principle: in a system that admits machine-produced work, the part that decides what may land is the thing being built | After the overview, before the chapters |
| [`principles/promises-and-mechanisms.md`](principles/promises-and-mechanisms.md) | A principle: each rule says whether a mechanism, a tripwire or a promise holds it, and what a promise costs | After the overview, before the chapters |
| [`principles/size-the-ceremony.md`](principles/size-the-ceremony.md) | A principle: the review a change gets matches what the change is, and review stops when its rounds repeat | After the overview, before the chapters |
| [`principles/careless-agent-threat-model.md`](principles/careless-agent-threat-model.md) | A principle: the gate and the guards are built to stop careless agents, and deliberate subversion by an agent running as the same user is out of scope, and disclosed | After the overview, before the chapters |
| [`practice/session-lifecycle.md`](practice/session-lifecycle.md) | The session spine: a front door that classifies intent, the ordered ready-check, the gate as a pre-check and the land's verdict, ship or pause, the land review on every land, and the close order | Designing how a session starts, hands off, and ends |
| [`practice/backlog-system.md`](practice/backlog-system.md) | File-per-work-item backlog: the board first, state in frontmatter, claims as exclusive-create git refs, the stage machine and the decomposition check, typed parent items | A backlog has to be safe for concurrent sessions without a server or DB |
| [`practice/work-item-curation.md`](practice/work-item-curation.md) | Refining a work item: the procedure behind the mark-ready step, the conditions for ready, abstaining as a success, the four claim types a constructed spec gets wrong, the census before the mechanism, and the failure-case floor where a project keeps one | An item is a one-line intent and needs a defensible decision about whether it is ready to be worked |
| [`practice/worktree-git-workflow.md`](practice/worktree-git-workflow.md) | Parallel worktrees on one repo: a branch named from the work item, sync by merge commit, the merge-lock, the fast-forward land, reaping behind data-loss guards | Multiple worktrees share one `.git` and must be kept from colliding |
| [`practice/multi-agent-coordination.md`](practice/multi-agent-coordination.md) | Coordinating the agents a lead dispatches: lanes that report to the lead, one constitution every lane inherits, context in the prompt, a model per role, a refuter over agreement, isolation and what it does not contain, requests between sessions | A lead is dispatching several agents and needs them to coordinate, not collide |
| [`practice/bounded-autonomy.md`](practice/bounded-autonomy.md) | Bounded autonomy: a lead and its lanes, the constitutional floor and what holds each of its prohibitions today, liveness as progress, and the retired unattended orchestrator, in the past tense | A lead is about to dispatch agents into lanes, or the question is what holds each thing an agent is forbidden to do |
| [`practice/directing-craft.md`](practice/directing-craft.md) | The human side of directing agents: the interview before acting, fixing the register the director is briefed in, setting work altitude by category (lean on tooling, drawing-board on invariants), granting trust as a dated "proven-in-anger" status, and running collaborator and gatekeeper registers at once | The machinery is safe but the work no longer fits in the director's head: the bottleneck moved from "is this safe?" to "can this still be directed?" |
| [`practice/engineering-discipline.md`](practice/engineering-discipline.md) | The merge gate and its second layer, the second-platform test, layer-boundary enforcement, dependency admission, coverage floors where a project keeps them, the never-wipe migration contract, the no-singleton (swap) contract, the warn-to-error lint ratchet | Setting the invariants the codebase enforces mechanically rather than by habit |
| [`practice/debugging-discipline.md`](practice/debugging-discipline.md) | The four-phase root-cause procedure (root cause → pattern → hypothesis → fix), boundary instrumentation for multi-layer failures, and the three-fix rule | An agent is about to change code to chase a bug whose cause it hasn't named |
| [`practice/measurement-discipline.md`](practice/measurement-discipline.md) | Verifying before asserting: the claim categories that mandate a lookup, known-positive controls, and the denominator traps that make an instrument report health while it is dead | About to assert a fact that steers a decision, or to quote a rate the project's own tooling produced |
| [`practice/review-stances.md`](practice/review-stances.md) | The two review stances (divergent, or coverage, at design time; convergent, or disprove, at verdict time), why asking a coverage pass for just the serious findings lowers recall, one disposition per finding, and the self-graded-metric trap that voids a ceremony's own effectiveness field | A design, plan or diff is about to go in front of a reviewer, and what the reviewer is asked to do is not yet decided |
| [`practice/cost-hygiene.md`](practice/cost-hygiene.md) | Measuring per-session and per-work-item cost, the single shared capture point, the ceiling the human sets on shared usage, budgets on the standing context, prompt-cache preservation, effort matched to the work | Spend is unexplained, and is to be measured and attributed, not guessed |
| [`practice/claude-code-harness.md`](practice/claude-code-harness.md) | Working with a permission-aware harness: one command per permission match, guards and a refusal as a stop, tool-to-job matching (structured editor, batch substitute, symbol navigation), one managed config that pins every tool, self-healing hooks, and the run-until-verifiable loop, now retired | Tuning how agents act under a gated CLI and its hooks |
| [`domains/frontend-anti-slop.md`](domains/frontend-anti-slop.md) | Looking before changing: a UI captured before its first edit and again before the work is reported done, the model's default house style and how to break it, the two-surface font policy | An agent is producing user-facing UI that should not look generated |
| [`domains/prose-anti-slop.md`](domains/prose-anti-slop.md) | The structural failure modes of generated text, the re-auditable lexical appendix, the read-aloud pass, per-voice calibration | An agent is producing user-facing prose that should not read as generated |
| [`practice/rule-authoring.md`](practice/rule-authoring.md) | Writing rules: evidence it (name the real failure it prevents), form it (a prohibition for a discipline failure, a recipe for a shaping failure; why prohibitions backfire), harden it (a skipped rule earns a table of its excuses), raise a clash between rules at once, write a legacy tool's lesson down before deleting it, and the shape a rule is written in | A rule is being written, or one already written is not changing the behaviour it was meant to change |
| [`practice/perishable-claims.md`](practice/perishable-claims.md) | Dating what was measured: calibration markers next to harness and model claims, the standing-claim vs historical-record split, the two honest discharges, why re-dating without re-probing destroys information, and checking what an agent's note names before acting on it | Documentation asserts something about a tool's or model's behaviour and will outlive the version it was measured at |
| [`domains/stakeholder-persona-guide.md`](domains/stakeholder-persona-guide.md) | How to build and deploy a roster of read-only persona reviewers, one or two persona seats beside the review a change already earns | Engagement and UX should be defended in review, not just correctness |
| [`domains/stakeholder-persona-template.md`](domains/stakeholder-persona-template.md) | The authoring template for a single persona reviewer | One persona is being written and needs the blank-by-blank scaffold |
| [`adapting.md`](adapting.md) | The decisions the chapters leave to a project, grouped by concern | Adapting the method, with every decision to make in one place |

## What a project supplies

No chapter assumes a project's specifics. Where a mechanism needs something only the
project can provide (its base branch, its linter, the prefix its work-item ids carry,
the command that validates a commit), the chapter names that thing and leaves the value
to the project. The method around each name is meant to be lifted as written, with the
concrete value supplied from the project. Most chapters end with a "What a project supplies"
section listing what they ask of a project; the rest name it in their own text.

One of these recurs everywhere: the gate, the checks a change must pass to land. A project
declares them in one place, read from the trunk, and runs the same checks early, when a
session opens and before it closes. [The gate is the product](principles/gate-is-the-product.md)
says why, and [engineering discipline](practice/engineering-discipline.md) says
what usually goes in it, such as lint, typecheck and test. Every chapter that names the
gate means this one definition.

Every decision, grouped by concern, is in [`adapting.md`](adapting.md), for porting a
mechanism into a project.

## What's not here

This is the method, not the implementation. Deliberately excluded:

- **The runnable tools.** They live in hidwid-tools, a separate repository, and
  [`implementations.md`](implementations.md) maps what they do for each chapter. The
  chapters here describe what such a tool must guarantee, not how that one is built.
- **Project-specific content**: game or domain nouns, design specifics, and any one
  product's surfaces. Where a worked example was unavoidable it's generic.

Guidance about a model, not about one project, is kept: in the frontend chapter the house
default is whatever the current model converges on unprompted, discovered and then warned
against by name, and its one example of a default look is marked undated.

## Maintenance & provenance

How a change is checked and merged, how the implementation map is reconciled, and how a tag
is cut are in [`maintaining.md`](maintaining.md).

Pin to a tag, not to `main`. This repository is where the method is written, and a
release of it is a dated tag (`vYYYY-MM`, e.g. `v2026-09`): the unit to cite, return to,
and diff against at the next update. Tags are never rewritten; a correction ships as the
next tag.

Pin the newest tag. Its message names the hidwid-tools release that
[`implementations.md`](implementations.md) was reconciled with, as the page's header does.
`v2026-09` is the snapshot from before the pages moved into folders, and stays as it is.

This method was drawn from the `doctrine/` directory of a working project. That
source is retired: this repository is now where the method is written, and a separate
tools repository is where it is implemented.
