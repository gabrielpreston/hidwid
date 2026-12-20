# Solo-with-agents engineering doctrine

> **This is the snapshot of 2026-09-11, and it is being reworked.** The snapshot is tag
> `v2026-09`. While the rework lands, `main` is half-migrated between that snapshot and the
> next, so pin tag `v2026-09` until the next tag is cut. The corpus is for one person running
> a software project with a team of AI coding agents ([who this is for](#who-this-is-for)).
> This repository says how the method works and why; a separate tools repository implements
> it, and that one is private for now.

A portable corpus of doctrine for running a software project where **one person
directs a team of AI coding agents** across many concurrent worktrees, under a
permission-aware CLI harness. It is the distilled, project-agnostic form of a
working playbook — the *mechanisms* and the *why*. Each chapter names the things a
project must supply for itself, such as its base branch or its linter, and where a
chapter still writes one in an older notation, read it as the plain noun it stands for.
None of this began as a spec: each mechanism was pulled from a running project after a
specific pain forced it in, and the corpus keeps growing as new pain surfaces.

It is **prose to read and adapt**: there is no runnable tool here. Where the
doctrine describes a CLI (`bl`, the backlog tool) or a script,
it documents the shape and contract so you can build or port your own — it does not
ship the implementation. (See *What's not here* below.)

> **New here?** Start with **[`OVERVIEW.md`](OVERVIEW.md)** — a plain-language pitch, the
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
direct-to-trunk merges. Teams, cloud agents without a shared filesystem, a non-git VCS,
or a PR-required merge model each break one or more of those assumptions — sometimes as a
clean adaptation, sometimes as a structural mismatch. **[`OVERVIEW.md`](OVERVIEW.md#when-this-fits-and-when-it-doesnt)**
walks each axis with what transfers and what doesn't; read it before you adopt the
concurrency or merge mechanics.

## How to navigate

If you're new, read **[`OVERVIEW.md`](OVERVIEW.md)** first — it carries the pitch, the
nine big ideas, and a map. For the same material in motion rather than named one at a
time, **[`A-DAY-IN-THE-LIFE.md`](A-DAY-IN-THE-LIFE.md)** walks one work item from first
filing to merge at three depths. From there, the spine is **session-lifecycle** (one front door in,
one gate out) and **backlog-system** (what the lifecycle operates on); the rest are
independent and read in any order.

| File | What it covers | Read it when |
|---|---|---|
| [`OVERVIEW.md`](OVERVIEW.md) | The on-ramp: plain-language pitch, the nine big ideas, the map of chapter → idea, the one reading-path, a glossary | You're new to the corpus, or want the shape before the mechanisms |
| [`A-DAY-IN-THE-LIFE.md`](A-DAY-IN-THE-LIFE.md) | The companion on-ramp: one concurrent-session slice — start to finish — retold at three depths (happy path → what held it up → failing safely); doubles as a story-shaped index into the chapters | You've read OVERVIEW's parts and want to watch them run together under load |
| [`session-lifecycle-doctrine.md`](session-lifecycle-doctrine.md) | The session spine: a multi-flow entry router, the ordered ready-check, the close-out gate, multi-session pause/resume | You're designing how a session starts, hands off, and ends |
| [`backlog-system-doctrine.md`](backlog-system-doctrine.md) | File-per-work-item backlog: state in frontmatter, claims as exclusive-create git refs, the stage machine + decomposition gate, typed parent items | You need a concurrent-safe backlog without a server or DB |
| [`work-item-curation-doctrine.md`](work-item-curation-doctrine.md) | The per-item procedure that earns the promote gate: nine steps, abstain-as-success-state, the four claim types a constructed spec gets wrong, and why the census runs before the mechanism | An item is a one-line intent and you need a defensible decision about whether it is ready to be worked |
| [`worktree-git-workflow-doctrine.md`](worktree-git-workflow-doctrine.md) | Parallel worktrees on one repo: claim liveness, merge discipline, the merge-lock, branch identity, trunk-leak detection | Multiple worktrees share one `.git` and you must keep them from colliding |
| [`multi-agent-coordination-doctrine.md`](multi-agent-coordination-doctrine.md) | When to spawn agents, model-tier routing, the team vs. parallel-spawn choice, three-phase integration, worktree isolation keyed on capability (and what it does not contain) | You're dispatching a team of subagents and need them to coordinate, not corrupt each other's branches |
| [`bounded-autonomy-doctrine.md`](bounded-autonomy-doctrine.md) | Running agents unattended: the constitutional floor, per-session permission scope, the refuter-replaces-review rule, liveness-as-progress supervision, stop-at-a-safe-line, and the frontier self-evolving contract | You're leaving agent sessions to run with no one watching, and supervising several at once |
| [`directing-craft-doctrine.md`](directing-craft-doctrine.md) | The human side of the fleet: fixing the register you're briefed in, setting work altitude by category (lean on tooling, drawing-board on invariants), granting trust as a dated "proven-in-anger" status, and running collaborator + gatekeeper registers at once | The machinery is safe but you can no longer *read* the fleet — the bottleneck moved from "is this safe?" to "can I still direct this?" |
| [`engineering-discipline-doctrine.md`](engineering-discipline-doctrine.md) | The per-commit gate, layer-boundary enforcement, coverage floors, the never-wipe save-migration contract, the no-singleton (swap) contract, the warn→error lint ratchet | You're setting the invariants the codebase enforces mechanically rather than by habit |
| [`debugging-discipline-doctrine.md`](debugging-discipline-doctrine.md) | The four-phase root-cause procedure (root cause → pattern → hypothesis → fix), boundary instrumentation for multi-layer failures, and the three-fix rule | An agent is about to change code to chase a bug whose cause it hasn't named |
| [`measurement-discipline-doctrine.md`](measurement-discipline-doctrine.md) | Verifying before asserting: the claim categories that mandate a lookup, known-positive controls, and the denominator traps that make an instrument report health while it is dead | You are about to assert a fact that steers a decision, or quote a rate your own tooling produced |
| [`review-stances-doctrine.md`](review-stances-doctrine.md) | The two review stances — divergent/coverage at design time, convergent/disprove at verdict time — why tightening a coverage prompt lowers recall, and the self-graded-metric trap that voids a ceremony's own effectiveness field | You are about to put a design, plan or diff in front of a reviewer and have not decided what you are asking them to do |
| [`cost-hygiene-doctrine.md`](cost-hygiene-doctrine.md) | Measuring per-session/per-ticket cost, the single shared capture point, prompt-cache preservation, effort tiers, context-management commands | Spend is unexplained and you want it measured and attributed, not guessed |
| [`claude-code-harness-doctrine.md`](claude-code-harness-doctrine.md) | Working *with* a permission-aware harness: allowlist-friendly commands, self-healing hooks, the run-until-verifiable loop, tool-to-job matching (structured editor / batch substitute / symbol nav) | You're tuning how agents act under a gated CLI and its hooks |
| [`frontend-anti-slop-doctrine.md`](frontend-anti-slop-doctrine.md) | Look-before-you-change UI screenshots, the model's default house style and how to break it, the two-surface font policy | An agent is producing player-/user-facing UI and you want it to not look generated |
| [`prose-anti-slop-doctrine.md`](prose-anti-slop-doctrine.md) | The structural failure modes of generated text, the re-auditable lexical appendix, the read-aloud pass, per-voice calibration | An agent is producing player-/user-facing prose and you want it to not read as generated |
| [`rule-authoring-doctrine.md`](rule-authoring-doctrine.md) | The meta-doctrine for authoring rules: evidence it (name the real failure it prevents), form it (discipline → prohibit, shaping → recipe; why prohibitions backfire), enforce it (harden a skipped rule with a rationalization table) | You're writing a rule, or one you wrote isn't changing the behavior you wanted |
| [`perishable-claims-doctrine.md`](perishable-claims-doctrine.md) | Dating what you measured: calibration markers next to harness/model claims, the standing-claim vs historical-record split, the two honest discharges, and why re-dating without re-probing destroys information | Your docs assert something about a tool or model's behaviour and will outlive the version you measured |
| [`stakeholder-persona-guide.md`](stakeholder-persona-guide.md) | How to build and deploy a roster of read-only persona reviewers beside your craft reviewers | You want engagement/UX defended in review, not just correctness |
| [`stakeholder-persona-template.md`](stakeholder-persona-template.md) | The authoring template for a single persona reviewer | You're writing one persona and need the slot-by-slot scaffold |
| [`PARAMETERIZATION.md`](PARAMETERIZATION.md) | The consolidated catalogue of every value the chapters leave for your project to supply, grouped by concern | You're adapting the doctrine and need everything you must supply in one place |

## What your project supplies

No chapter assumes your project's specifics. Where a mechanism needs something only your
project can provide — its base branch, its linter, the prefix its work-item ids carry,
the command that validates a commit — the chapter names that thing and leaves the value
to you. The doctrine around each name is meant to be lifted **verbatim**; you supply the
concrete value from your own project. Each file ends with its own *parameterization* /
*adapt this* section listing what it asks you to supply and where each one binds in a
reference implementation.

One of these recurs everywhere: **the gate**, your validate step (lint, typecheck and
test), defined in the engineering doctrine and referenced across the corpus. Decide once
what your gate is, and read that into every chapter that names it.

The full catalogue — grouped by concern, with what to supply for each and which chapter
defines it — lives in **[`PARAMETERIZATION.md`](PARAMETERIZATION.md)**. Reach for it when
you're porting a mechanism into your own project; each chapter also carries its own
*adapt-this* section for what it introduces.

## What's not here

This is the **doctrine**, not the implementation. Deliberately excluded:

- **The runnable backlog tool (`bl`) and its scripts.** They are tightly coupled to
  the source project (its id prefixes, paths, and harness). The `backlog-system` and
  `worktree-git-workflow` files document the tool's *contract* and structure so you
  can build or port one; the code itself is not the export target. A concrete
  implementation lives in a separate tools repository, which is private for now.
- **Project-specific content** — game/domain nouns, design specifics, and any one
  product's surfaces. Where a worked example was unavoidable it's generic.

Model-specific (not project-specific) guidance — e.g. a current model's default
house style in the frontend file — is intentionally **kept**, because it transfers
to anyone using that model.

## Maintenance & provenance

This corpus is a **snapshot**, refreshed on demand before each publish — not a
continuously-synced mirror of its source rules. See [`MAINTAIN.md`](MAINTAIN.md)
for the refresh-before-publish checklist.

**Pin to a tag, not to `main`.** Each refresh is published as a dated tag
(`vYYYY-MM`, e.g. `v2026-09`). Because this is a snapshot rather than a live
mirror, `main` moves in jumps — a tag is the unit to cite, return to, and diff
against when you next update. Tags are never rewritten; a correction ships as the
next tag.

This corpus was extracted from the `doctrine/` directory of a working project. That
source is retired: this repository is now where the method is written, and a separate
tools repository is where it is implemented.
