# Solo-with-agents engineering doctrine

This repository says how the method works and why. A separate repository, hidwid-tools,
implements it; [`implementations.md`](implementations.md) maps what it does for each chapter,
at the hidwid-tools release the page names.

A portable corpus of doctrine for running a software project where **one person
directs a team of AI coding agents** across many concurrent worktrees, under a
permission-aware CLI harness. It is the distilled, project-agnostic form of a
working playbook — the *mechanisms* and the *why*. Each chapter names the things a
project must supply for itself, such as its base branch or its linter. None of this
began as a spec: each mechanism was pulled from a running project after a specific pain
forced it in, and the corpus keeps growing as new pain surfaces.

It is **prose to read and adapt**: there is no runnable tool here. Where the
doctrine describes a CLI (`bl`, the backlog tool) or a script,
it documents the shape and contract so you can build or port your own — it does not
ship the implementation. (See *What's not here* below.)

> **New here?** Start with **[`start/overview.md`](start/overview.md)** — a plain-language pitch, the
> nine big ideas the whole corpus rests on, and a map of which chapter realizes which
> idea. This README is the navigation desk; OVERVIEW is the on-ramp above it.

> **If the abstraction feels like a lot**, that is by design — it is written to be filled
> in for your stack, not read as-is. OVERVIEW opens with a prompt that hands the corpus to
> a coding agent and has it work out every value your project must supply, so what you
> read back is already in your terms. Check its work; adopt on your own judgement.

## Who this is for

A team lead — human or agent — standing up the operating discipline for a
repo where:

- AI agents do most of the typing, and the human holds judgement, taste, and ship.
- Multiple sessions/worktrees run **concurrently** against one repo and must not
  collide on a shared index or double-claim work.
- Work spans multiple sessions and needs durable, re-derivable handoff.
- A permission-gated harness (Claude Code or similar) mediates every action.

If you run a solo, single-stream repo with no agents, most of this is more
machinery than you need — but the engineering-discipline, cost-hygiene, and
frontend-anti-slop files still pay rent.

**Where this stops fitting.** The concurrency, claim, and merge machinery assumes a
single developer on a local machine, one shared git checkout, git worktrees, and
direct-to-trunk merges. It has since run across several hosts by keeping one writer: one
host writes the board, the others send it board work as requests, and each machine's
merge-lock covers only its own checkout. Teams, cloud agents without a shared filesystem, a non-git VCS,
or a PR-required merge model each break one or more of those assumptions — sometimes as a
clean adaptation, sometimes as a structural mismatch. **[`start/fit.md`](start/fit.md#when-this-fits-and-when-it-doesnt)**
walks each axis with what transfers and what doesn't; read it before you adopt the
concurrency or merge mechanics.

## How to navigate

If you're new, read **[`start/overview.md`](start/overview.md)** first — it carries the pitch, the
nine big ideas, and a map. For the same material in motion rather than named one at a
time, **[`start/day-in-the-life.md`](start/day-in-the-life.md)** walks one work item from first
filing to merge at three depths. From there, the spine is **session-lifecycle** (one front door in,
one gate out) and **backlog-system** (what the lifecycle operates on); the rest are
independent and read in any order.

The four principles, listed in the table after the two on-ramps, are short pages that
state the positions the chapters rest on. They read best after the overview.

An agent starts at [`llms.txt`](llms.txt), which maps every page by reader, and
[`AGENTS.md`](AGENTS.md), which says what to read before changing this repository.

| File | What it covers | Read it when |
|---|---|---|
| [`start/overview.md`](start/overview.md) | The on-ramp: plain-language pitch, the nine big ideas, the map of chapter → idea, the one reading-path; the [glossary](start/glossary.md) and the [fit page](start/fit.md) sit beside it | You're new to the corpus, or want the shape before the mechanisms |
| [`start/day-in-the-life.md`](start/day-in-the-life.md) | The companion on-ramp: one concurrent-session slice — start to finish — retold at three depths (happy path → what held it up → failing safely); doubles as a story-shaped index into the chapters | You've read OVERVIEW's parts and want to watch them run together under load |
| [`principles/gate-is-the-product.md`](principles/gate-is-the-product.md) | A principle: in a system that admits machine-produced work, the part that decides what may land is the thing being built | After the overview, before the chapters |
| [`principles/promises-and-mechanisms.md`](principles/promises-and-mechanisms.md) | A principle: each rule says whether a mechanism, a tripwire or a promise holds it, and what a promise costs | After the overview, before the chapters |
| [`principles/size-the-ceremony.md`](principles/size-the-ceremony.md) | A principle: the review a change gets matches what the change is, and review stops when its rounds repeat | After the overview, before the chapters |
| [`principles/careless-agent-threat-model.md`](principles/careless-agent-threat-model.md) | A principle: the gate and the guards are built to stop careless agents, and deliberate subversion by an agent running as the same user is out of scope, and disclosed | After the overview, before the chapters |
| [`practice/session-lifecycle-doctrine.md`](practice/session-lifecycle-doctrine.md) | The session spine: a multi-flow entry router, the ordered ready-check, the close-out gate, multi-session pause/resume | You're designing how a session starts, hands off, and ends |
| [`practice/backlog-system-doctrine.md`](practice/backlog-system-doctrine.md) | File-per-work-item backlog: state in frontmatter, claims as exclusive-create git refs, the stage machine + decomposition gate, typed parent items | You need a concurrent-safe backlog without a server or DB |
| [`practice/work-item-curation-doctrine.md`](practice/work-item-curation-doctrine.md) | The per-item procedure that makes an item ready to build: nine steps, abstain-as-success-state, the four claim types a constructed spec gets wrong, and why the census runs before the mechanism | An item is a one-line intent and needs a defensible decision about whether it is ready to be worked |
| [`practice/worktree-git-workflow-doctrine.md`](practice/worktree-git-workflow-doctrine.md) | Parallel worktrees on one repo: claim liveness, merge discipline, the merge-lock, branch identity, trunk-leak detection | Multiple worktrees share one `.git` and you must keep them from colliding |
| [`practice/multi-agent-coordination-doctrine.md`](practice/multi-agent-coordination-doctrine.md) | When to spawn agents, model-tier routing, the team vs. parallel-spawn choice, three-phase integration, worktree isolation keyed on capability (and what it does not contain) | You're dispatching a team of subagents and need them to coordinate, not corrupt each other's branches |
| [`practice/bounded-autonomy-doctrine.md`](practice/bounded-autonomy-doctrine.md) | Running agents unattended: the constitutional floor, per-session permission scope, an independent review on every unattended diff, liveness-as-progress supervision, stop-at-a-safe-line, and the frontier self-evolving contract | Agent sessions run with no one watching, several at once, and need supervising |
| [`practice/directing-craft-doctrine.md`](practice/directing-craft-doctrine.md) | The human side of the fleet: fixing the register you're briefed in, setting work altitude by category (lean on tooling, drawing-board on invariants), granting trust as a dated "proven-in-anger" status, and running collaborator + gatekeeper registers at once | The machinery is safe but you can no longer *read* the fleet — the bottleneck moved from "is this safe?" to "can I still direct this?" |
| [`practice/engineering-discipline-doctrine.md`](practice/engineering-discipline-doctrine.md) | The merge gate, layer-boundary enforcement, coverage floors, the never-wipe save-migration contract, the no-singleton (swap) contract, the warn→error lint ratchet | Setting the invariants the codebase enforces mechanically rather than by habit |
| [`practice/debugging-discipline-doctrine.md`](practice/debugging-discipline-doctrine.md) | The four-phase root-cause procedure (root cause → pattern → hypothesis → fix), boundary instrumentation for multi-layer failures, and the three-fix rule | An agent is about to change code to chase a bug whose cause it hasn't named |
| [`practice/measurement-discipline-doctrine.md`](practice/measurement-discipline-doctrine.md) | Verifying before asserting: the claim categories that mandate a lookup, known-positive controls, and the denominator traps that make an instrument report health while it is dead | You are about to assert a fact that steers a decision, or quote a rate your own tooling produced |
| [`practice/review-stances-doctrine.md`](practice/review-stances-doctrine.md) | The two review stances — divergent/coverage at design time, convergent/disprove at verdict time — why tightening a coverage prompt lowers recall, and the self-graded-metric trap that voids a ceremony's own effectiveness field | You are about to put a design, plan or diff in front of a reviewer and have not decided what you are asking them to do |
| [`practice/cost-hygiene-doctrine.md`](practice/cost-hygiene-doctrine.md) | Measuring per-session/per-ticket cost, the single shared capture point, prompt-cache preservation, effort tiers, context-management commands | Spend is unexplained and you want it measured and attributed, not guessed |
| [`practice/claude-code-harness-doctrine.md`](practice/claude-code-harness-doctrine.md) | Working *with* a permission-aware harness: allowlist-friendly commands, self-healing hooks, the run-until-verifiable loop, tool-to-job matching (structured editor / batch substitute / symbol nav) | You're tuning how agents act under a gated CLI and its hooks |
| [`domains/frontend-anti-slop-doctrine.md`](domains/frontend-anti-slop-doctrine.md) | Look-before-you-change UI screenshots, the model's default house style and how to break it, the two-surface font policy | An agent is producing user-facing UI and you want it to not look generated |
| [`domains/prose-anti-slop-doctrine.md`](domains/prose-anti-slop-doctrine.md) | The structural failure modes of generated text, the re-auditable lexical appendix, the read-aloud pass, per-voice calibration | An agent is producing user-facing prose and you want it to not read as generated |
| [`practice/rule-authoring-doctrine.md`](practice/rule-authoring-doctrine.md) | The meta-doctrine for authoring rules: evidence it (name the real failure it prevents), form it (discipline → prohibit, shaping → recipe; why prohibitions backfire), enforce it (harden a skipped rule with a rationalization table) | You're writing a rule, or one you wrote isn't changing the behavior you wanted |
| [`practice/perishable-claims-doctrine.md`](practice/perishable-claims-doctrine.md) | Dating what you measured: calibration markers next to harness/model claims, the standing-claim vs historical-record split, the two honest discharges, and why re-dating without re-probing destroys information | Your docs assert something about a tool or model's behaviour and will outlive the version you measured |
| [`domains/stakeholder-persona-guide.md`](domains/stakeholder-persona-guide.md) | How to build and deploy a roster of read-only persona reviewers beside your craft reviewers | You want engagement/UX defended in review, not just correctness |
| [`domains/stakeholder-persona-template.md`](domains/stakeholder-persona-template.md) | The authoring template for a single persona reviewer | You're writing one persona and need the blank-by-blank scaffold |
| [`adapting.md`](adapting.md) | The decisions the chapters leave for your project, grouped by concern, each with what its chapter says the choice trades | You're adapting the doctrine and need everything you must decide in one place |

## What your project supplies

No chapter assumes your project's specifics. Where a mechanism needs something only your
project can provide — its base branch, its linter, the prefix its work-item ids carry,
the command that validates a commit — the chapter names that thing and leaves the value
to you. The doctrine around each name is meant to be lifted **verbatim**; you supply the
concrete value from your own project. Most chapters end with a *What you supply* section
listing what they ask of your project; the rest name it in their own text.

One of these recurs everywhere: the gate, the checks a change must pass to land. A project
declares them in one place, read from the trunk, and runs the same checks early, when a
session opens and before it closes. [The gate is the product](principles/gate-is-the-product.md)
says why, and [engineering discipline](practice/engineering-discipline-doctrine.md) says
what usually goes in it, such as lint, typecheck and test. Every chapter that names the
gate means this one definition.

Every decision, grouped by concern, with what the chapter that explains it says the
choice trades, is in **[`adapting.md`](adapting.md)**. Reach for it when you're porting a
mechanism into your own project.

## What's not here

This is the **doctrine**, not the implementation. Deliberately excluded:

- **The runnable tools.** They live in hidwid-tools, a separate repository, and
  [`implementations.md`](implementations.md) maps what they do for each chapter. The
  chapters here describe what such a tool must guarantee, not how that one is built.
- **Project-specific content** — game/domain nouns, design specifics, and any one
  product's surfaces. Where a worked example was unavoidable it's generic.

Model-specific (not project-specific) guidance — e.g. a current model's default
house style in the frontend file — is intentionally **kept**, because it transfers
to anyone using that model.

## Maintenance & provenance

How a change is checked and merged, how the implementation map is reconciled, and how a tag
is cut are in [`maintaining.md`](maintaining.md).

**Pin to a tag, not to `main`.** This repository is where the method is written, and a
release of it is a dated tag (`vYYYY-MM`, e.g. `v2026-09`) — the unit to cite, return to,
and diff against when you next update. Tags are never rewritten; a correction ships as the
next tag.

Pin the newest tag. Its message names the hidwid-tools release that
[`implementations.md`](implementations.md) was reconciled with, as the page's header does.
`v2026-09` is the snapshot from before the pages moved into folders, and stays as it is.

This corpus was drawn from the `doctrine/` directory of a working project. That
source is retired: this repository is now where the method is written, and a separate
tools repository is where it is implemented.
