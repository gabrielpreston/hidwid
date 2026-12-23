# Implementations: what hidwid-tools does for each part of the method

> **In one line.** A map from each chapter and principle of this method to what
> hidwid-tools, the repository that implements it, does for it, at one named release.

**Reconciled with hidwid-tools v0.17.1 on 2026-12-22.**

This repository says how the method works and why. hidwid-tools is one implementation of it:
a board of work items, a gate of declared checks a branch must pass before it lands, a
ledger of what the ceremony costs, and a service that, on Linux, restarts each project's
agent server after a crash. The dispatcher that started agents with no human attached is
retired. That repository is private for now, so the
paths below cannot be opened yet. Each names a file, a directory or a doc section there, at
the release in the header, and never a line.

The map follows the pattern of a specification and its implementations: an implementation
names the version of the method it follows, and one table shows where the two have drifted
apart. A row says what the tools do at that release, never more than their source says. It
names the main things built for its chapter and is not a full inventory. "Partly" marks a row
whose chapter has a large piece that is not built, and the row names it, as does the list at
the end. [`maintaining.md`](maintaining.md) says how the rows are re-checked when a new
release is named.

**Words.** The method and the tools mostly share their words; where they differ, this is the
mapping. An *epic* is an epic in the tools' messages too, though its ticket field records it
as `parentKind: gate` and some messages and docs still call it a gate. The *close check* is
the epic's `## Close` section. To *close* a ticket is to *ship* it (`stet bl ship`).
*Refinement* is the tools' *curation* (the curate-ticket skill), and to *mark ready* is to
*ratify* (`stet bl ratify`). *Land* and *the gate* mean the same in both.

## The chapters

One row per chapter of [the overview's map](start/overview.md#the-map), in its order. The
Ideas column names the [big ideas](start/overview.md#the-big-ideas) each chapter realizes.

| Chapter | Ideas | What hidwid-tools does | Where |
|---|---|---|---|
| [session-lifecycle](practice/session-lifecycle.md) | 3, 4 | Partly. The kit a project receives carries a start-session command (check the tools, pick a ready ticket, branch, claim, sync, run the baseline checks) and a close-session command (the checks, a land review, the close, then the land under the merge lock). A paused ticket resumes from its Resume section. A session-start router is built as a tool, but neither the tools repository's own settings nor the consumer guide's snippet wires it in. | kit/project/.claude/commands (start-session.md, close-session.md); docs/project-config.md, section Resume and follow-ups |
| [backlog-system](practice/backlog-system.md) | 2, 4 | Tickets are Markdown files in a board repository, with their stage in frontmatter, and a claim is a git ref under refs/claims/ that one session wins. The stage ladder is triage, designing, ready, in-progress. A decomposition check refuses a Spec with more than four top-level items unless the ticket declares single-session-justified. An epic cannot be claimed, and closes after its children do; a closed ticket leaves a record in docs/features/. | internal/backlog/core (git.go, relations.go, promote.go); internal/blcli (verbs_claim.go, verbs_ship.go); docs/features/ |
| [work-item-curation](practice/work-item-curation.md) | 3, 5 | A skill takes a ticket from a triage stub to ready: Intent and Spec, forks for the human, a review by an agent that did not write the Spec, a closing verdict, and a failure-case floor whose probes are filled at close, each recording that a reverted fix turned its test red. The ratify verb runs the same readiness list and refuses on any failing line, and the claim refuses any ticket not at ready. | .claude/skills/curate-ticket (SKILL.md, reference.md); CLAUDE.md, section Curating a ticket; docs/project-config.md, sections Curation and Refuter |
| [worktree-git-workflow](practice/worktree-git-workflow.md) | 2 | Each lane works in its own git worktree. The land runs under one merge lock: it grades the branch with the checks main declares, at the tools release main pins, then fast-forwards main or refuses. A shared-git guard refuses, from a session, object-store gc, prune and repack, reflog expiry, a worktree prune, move or unlock, a forced worktree remove, a stash pop or drop that names no entry, and a push whose refspec names main. Shared ref moves, such as update-ref, are not covered. | internal/landing (doc.go); internal/mergelock; docs/reference/shared-git-state.md |
| [multi-agent-coordination](practice/multi-agent-coordination.md) | 1, 7 | Typed agent definitions, each declaring its model: a builder, a reviewer seat, two technical reviewers (cross-OS and security), a read-only search agent and three personas. A request between sessions carries an id on its first line and is answered with an ack, then the settled artifact. The batch selector for single-author surfaces is retired. | .claude/agents/; CLAUDE.md, section Cross-session requests; internal/blcli (verbs_select.go) |
| [bounded-autonomy](practice/bounded-autonomy.md) | 8, 9 | Partly. The tools' headless orchestrator is retired, so the unattended runs this chapter describes are not built. Guards refuse writes to the base checkout and to the board, the shared-git hazards above, and a push of main. A write outside the repository is recorded, not refused, and the network-egress guard is not among those an interactive session runs. A refuter reviews each Spec and a reviewer each land diff, as promises, and a spawn tripwire stops a fourth review round. Session liveness is read from the harness's own session registry, each session is told before its next write that main moved, and on Linux a daemon restarts each project's agent server after a crash. The self-evolving contract and a supervisor with a fixed outcome taxonomy are not built. | internal/pretool (basemut, boardraw, sharedgit, outofrepo, goegress, reviewloop); internal/sessreg; internal/peerevents; docs/fleet/units.md |
| [directing-craft](practice/directing-craft.md) | 1, 6 | Not implemented. | |
| [engineering-discipline](practice/engineering-discipline.md) | 5 | Partly. One check driver runs every land check as one Go program: vet for three operating systems, checks over the source's syntax and types, a dependency hygiene step that holds the module files, the vendored copy and an allowlist to one reviewed change, and the tests; each step first asserts the pinned toolchain. Package import boundaries are held by tests where they are tested, and declared in package docs elsewhere. There is no coverage floor. | internal/checkdriver; CLAUDE.md, section Build policy; .claude/skills/import-boundary |
| [debugging-discipline](practice/debugging-discipline.md) | 1, 5 | Not implemented. | |
| [measurement-discipline](practice/measurement-discipline.md) | 1, 5 | Not implemented, apart from the revert probe a failure-case floor records (the work-item-curation row). | |
| [review-stances](practice/review-stances.md) | 1, 7 | The review rule a project receives asks for a disprove pass, in a fresh context, before a Spec is marked ready and before a diff lands. A hazard-class change adds a separate blindspot pass, prompted to report every issue. Each review closes on a verdict line, and the ratify verb reads the Spec's. A session still records whether a refuter ran by emitting a signal itself, and a stop hook warns, without blocking, when a non-trivial branch recorded none: a self-emitted signal, of the kind the chapter says to test before it is trusted. | kit/project/.claude/rules/review.md; .claude/agents/reviewer.md; docs/project-config.md, section Refuter |
| [rule-authoring](practice/rule-authoring.md) | 5, 7 | Not implemented. | |
| [perishable-claims](practice/perishable-claims.md) | 1, 5 | A session-start hook takes a census of the calibration markers in the tree and reports it, never gating, and warns when the installed harness is not the version the tools' pins were measured on. | internal/orch/cliversion (markers.go, pins.go); .claude/settings.json |
| [cost-hygiene](practice/cost-hygiene.md) | 6 | Partly. One cost record per session is appended to a shared ledger by one capture tool, which the tools repository's session-end hook and the pause verb call, and a report summarizes it. A test holds the tools repository's own CLAUDE.md to a 200-line budget; the warn-only budget hook is built, but neither that repository's settings nor the consumer guide's snippet wires it in. | internal/sessioncost; internal/blcli (verbs_pause.go); .claude/settings.json; internal/ledger/report; internal/repohygiene (claudemd_slim_test.go); internal/docbudgets |
| [claude-code-harness](practice/claude-code-harness.md) | 1, 5 | The repository's settings run one guard dispatcher before each tool call (writes to the base checkout or the board, shared git state, the tools store, cross-session sends, a scan of writes to rule and memory files, and the review-loop tripwire), and hooks at session start (the tools version, the harness version), after a tool call (a dirty worktree is checkpointed to a scratch ref), at stop (a warning when no refuter ran) and at session end (cost capture). The local commit hooks honour a bypass variable, BL_HOOK_BYPASS, which the claim, the ship and the close-session merge set on their own git calls. Of the old run-until-verifiable stop hook, just its advisory smoke arm was ported; the loop itself is not built. | .claude/settings.json; internal/pretool (registry.go); internal/wipcheckpoint; internal/githooks; internal/hooks/e2esmoke; docs/reference/shared-git-state.md |
| [frontend-anti-slop](domains/frontend-anti-slop.md) | 7 | Not implemented. | |
| [prose-anti-slop](domains/prose-anti-slop.md) | 7 | Not implemented. | |
| [stakeholder-persona-guide](domains/stakeholder-persona-guide.md) | 7 | Partly. The tools repository reviews its own docs and gate with three read-only persona reviewers: a project adopting the tools, the operator, and an agent that wants its work landed. There is no roster guide for a project's own users. | .claude/agents (persona-consumer.md, persona-operator.md, persona-adversarial-agent.md) |
| [stakeholder-persona-template](domains/stakeholder-persona-template.md) | 7 | Not implemented. | |

## The principles

| Principle | What hidwid-tools does | Where |
|---|---|---|
| [The gate is the product](principles/gate-is-the-product.md) | The tools' own brief says the gate is the product, and that a change which makes it easier to pass without making the work better is a regression, even when every test is green. | CLAUDE.md, section What this repo is |
| [Promises versus mechanisms](principles/promises-and-mechanisms.md) | The repository's rules say which of them are promises. The land review is one, and nothing records that it happened; the one rule with a tripwire says the tripwire fails open. | CLAUDE.md, section Review posture; .claude/rules/ceremony-sizing.md |
| [Size the ceremony to the change](principles/size-the-ceremony.md) | A rule file sizes review to the change (one light review for a rename or a docs edit, adversarial rounds for gate changes) and stops after a second callback on one ticket; the spawn tripwire enforces the stop. | .claude/rules/ceremony-sizing.md; internal/pretool/reviewloop |
| [The threat model is careless agents](principles/careless-agent-threat-model.md) | The brief and the configuration reference name careless agents as the threat. Deliberate subversion by an agent running as the same user is out of scope, and its accepted limits are listed. | CLAUDE.md, section Review posture; docs/project-config.md, section Threat model |

## Not implemented

At v0.17.1, hidwid-tools has nothing for these:

- the chapters on directing craft, debugging discipline and rule authoring;
- the two anti-slop chapters, and the persona template, in `domains/`;
- measurement discipline, beyond the floor's revert probe;
- within bounded autonomy, unattended runs, the self-evolving contract, and a slow-cadence
  supervisor with a fixed outcome taxonomy;
- within the harness chapter, the run-until-verifiable stop loop;
- within session lifecycle, a session-start router wired into any settings;
- within engineering discipline, a coverage floor.
