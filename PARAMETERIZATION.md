# Parameterization: every slot in one place

> **In one line.** The consolidated catalogue of every `«slot»` in the corpus — what to
> fill each with and which chapter defines it — for when you're porting a mechanism into
> a project of your own.

This is the L3 reference layer: read it when you're adapting the doctrine, not when
you're learning it. New to the corpus? Start at [`OVERVIEW.md`](OVERVIEW.md) instead;
each chapter also carries its own *parameterization / adapt-this* section for the slots
it introduces. This file is the union of all of them.

> **Two ways through this table.** Bind these slots by hand, or hand the corpus to a
> coding agent and have it fill them against your project in one pass — [`OVERVIEW.md`](OVERVIEW.md)
> carries the prompt. Either way, this catalogue is the checklist you verify the result
> against: an agent will bind a slot to a value it only guessed at, and this is where you
> catch it.

Every **configuration** slot across the corpus, grouped by concern, with the file that
defines it and a typical concrete value. (The persona *template* also uses inline `«…»`
placeholders, but those are fill-in-the-blank *authoring prompts* documented within that
file — they are not deployment config and are omitted here.)

## The `«slot»` convention

Everything project-specific in this corpus is written as a **`«slot»`** —
`«BASE_BRANCH»`, `«linter»`, `«PREFIX»`, and so on. The doctrine around a slot is meant
to be lifted **verbatim**; you fill the slot with your project's concrete value. Each
chapter ends with its own *parameterization* / *adapt this* section listing the slots it
introduces and where each binds in a reference implementation.

A few slots recur as plain prose markers rather than config: `«slot»` itself (the
generic "a project-specific noun goes here" marker) and `«gate»` (your validate step —
lint + typecheck + test; defined in the engineering doctrine and referenced everywhere).
Fill `«gate»` once, mentally, and reuse it across all files.

## Cross-cutting

| Slot | What you fill it with | Defined in |
|---|---|---|
| `«slot»` | Generic marker: any project-specific noun | all files |
| `«gate»` | Your validate step (lint + typecheck + test), run before every commit | engineering · referenced everywhere |
| `«doc-tool»` | Your authoritative lookup for library/API questions — a documentation MCP server, a vendored doc snapshot, or the vendor site | measurement |
| `«divergent-model»` | The model tier you reach for at the front of the review funnel (discovery/coverage) | review-stances |
| `«convergent-model»` | The model tier you reach for at the back of the funnel (verdict/disprove) — need not equal the divergent tier | review-stances |
| `«promote-gate»` | The point in your work-item lifecycle where a proposal stops being cheap to change | review-stances · backlog |
| `«ratify»` | Your gate verb — re-derives readiness from committed state and refuses anything short | curation |
| `«mutex»` | Whatever prevents two curators working the same item at once | curation |
| `«family»` | The thing whose version makes a claim perishable — your harness, model tier, or platform | perishable-claims |
| `«version-probe»` | However you read the currently-running version of that family | perishable-claims |
| `«BASE_BRANCH»` | The trunk branch to merge from / detect leaks against (e.g. `main`) | backlog · worktree · session |
| `«ci»` | Your CI gate / workflow that backstops the local gate | engineering · harness |
| `«vcs»` | Your version-control system (this corpus assumes git) | harness |

## Backlog & lifecycle

| Slot | What you fill it with | Defined in |
|---|---|---|
| `«PREFIX»` | Your id-prefix registry (features / infra / content / …) | backlog |
| `«ID»` | A work-item id (`«PREFIX»-42`) — also the filename stem | backlog |
| `«BACKLOG_DIR»` / `«SHIPPED_DIR»` | Active-items dir / terminal-archive dir | backlog |
| `«SPEC_SECTION»` / `«INTENT_SECTION»` | Section names the promotion gate fires against | backlog |
| `«RESUME_SECTION»` | The multi-session handoff-block heading | backlog · session |
| `«CAP»` | Priority ceiling (e.g. 99) | backlog |
| `«claim-next»` / `«branch-name»` / `«sync»` / `«ready-check»` / `«pause»` | Your concrete session verbs (pick-and-claim, branch derivation, merge-from-trunk, the ordered pre-work check, release-on-pause) | session |
| `«router flows»` | Your session-entry classification set (resume / start / groom / ad-hoc) | session |
| `«handoff note»` | Your durable cross-session handoff artifact | session |
| `«chain-depth»` / `«chain-trigger»` | Auto-chain runaway guard (`depth-remaining` in the handoff note, decremented on each adopt) · the harness trigger that fires the successor session | session |

## Worktrees, claims & liveness

| Slot | What you fill it with | Defined in |
|---|---|---|
| `«LOCK_DIR»` / `«WORKTREE_DIR»` | Where worktrees and their locks live | worktree |
| `«merge-lock»` / `«finalize»` / `«reaper»` | Your merge-serialization lock, finalize-merge helper, stale-worktree reaper | worktree · session |
| `«liveness»` / `«liveness-timeout»` / `«STALE_TIMEOUT»` / `«GRACE_MINUTES»` | The claim-liveness probe and its timeouts — **harness-coupled**, supply your own heartbeat source | worktree · backlog |
| `«process-kill»` | How you hard-terminate a dead session/worktree | worktree |
| `«SESSION_UUID»` | The per-session id var your harness exports (claim stamp + liveness) | backlog · worktree |
| `«BYPASS_ENV»` / `«hook-bypass»` | The env sentinel that lets automated commits skip local hooks | worktree · engineering · harness |

## Engineering gate & invariants

| Slot | What you fill it with | Defined in |
|---|---|---|
| `«linter»` / `«typechecker»` / `«test-runner»` | Your three gate tools | engineering |
| `«baseline-check»` / `«tracker»` | Pre-work clean-tree check; your work-item tracker | engineering |
| `«import-boundary-lint»` | The lint rule enforcing layer boundaries | engineering |
| `«disable-directive»` | Your lint inline-disable syntax (use sparingly, with reason) | engineering · harness |
| `«coverage-tool»` / `«coverage-meta»` / `«coverage-reporter»` | Coverage instrument + the test-attributed coverage-census mechanism | engineering |
| `«migration-list»` / `«version-field»` / `«backfill-check»` | Your save-migration array, version field, and the backfill-ban check | engineering |
| `«namespace»` / `«storage-interface»` / `«swap-risk-marker»` | Per-tenant key namespace · the swappable storage adapter contract · the comment marker flagging swap-breaking decisions | engineering |
| `«type-prefix»` | Your commit-message type prefixes (feat / fix / refactor / …) | harness · engineering |
| `«shared-type-module»` / `«require-accessor»` | The lead-owned type module everything imports · an accessor helper (`requireX(state): X`) that localizes a nullability-widening change instead of touching every call site | engineering |

## Harness, hooks & cost

| Slot | What you fill it with | Defined in |
|---|---|---|
| `«tool»` / `«structured-editor»` / `«batch-substitute»` / `«symbol-nav»` | A harness tool · safe string-replace editor · raw bulk-substitute tool · language-server nav capability | harness |
| `«hooks-dir»` / `«hookspath-config»` / `«install-vector»` | Where hooks live · the config pointing at them · how they self-install | harness |
| `«stop-hook»` / `«session-end-hook»` / `«budget-check-hook»` / `«catalog-check-hook»` | Your harness lifecycle hooks | harness · cost |
| `«goal-source»` / `«protected-paths»` / `«protected-files»` | Standing-goal source · paths agents must not touch · high-blast-radius lead-only files | harness · multi-agent |
| `«settings»` / `«telemetry-log»` / `«usage-insight»` | Harness settings file · the cost log · the usage-reporting tool | harness · cost |
| `«plugin-config»` | The harness's plugin/extension enable setting (switch an external discipline library on/off) | harness |
| `«capture-script»` / `«cost-tool»` / `«session-ticket»` / `«captured-via»` | The single cost-capture point · cost CLI · ticket-attribution var · capture-source tag | cost |
| `«compact»` / `«clear»` / `«rewind»` | Your context-management commands | cost |
| `«path-scope»` | The rule-frontmatter mechanism that conditionally auto-loads a situational rule only when a matching file is read (a third mode between resident and read-on-demand) | cost |
| `«value-signal»` / `«merge-timings-log»` / `«corpus-ceiling»` | Optional per-session critic-catch field (caught / noise / nothing) · the append-only per-merge timing log · the aggregate line-ceiling on the always-loaded rule corpus (prune trigger when exceeded) | cost |

## Multi-agent coordination

| Slot | What you fill it with | Defined in |
|---|---|---|
| `«constitution»` | Your always-loaded agent instructions (the project brief every agent inherits) | multi-agent |
| `«team menu»` / `«team-cap»` | Your roster of named specialist + persona agents · the per-session agent cap | multi-agent |
| `«layer-rules»` / `«isolation»` | The layer import boundaries agents respect · the worktree-isolation flag for shell-holding agents (necessary, not sufficient — isolated worktrees share one repository database) | multi-agent |
| `«path»` | The worktree path embedded in a spawn prompt | multi-agent |
| `«single-author-touches»` | The `touches:` frontmatter declaring the single-author surfaces a work item edits; drives the swarm batch selector | multi-agent |

## Bounded autonomy & fleet supervision

| Slot | What you fill it with | Defined in |
|---|---|---|
| `«orchestrator»` / `«child»` | The supervising process that fans out + polls · one unattended session on one work item | bounded-autonomy |
| `«child-contract»` / `«constitutional-floor»` | The versioned record of a session's tools/mode/caps/prompt-rules · your hard, un-amendable prohibitions and where they're enforced | bounded-autonomy |
| `«permission-scope»` | The per-session confinement (allowlist + write-deny) handed in at launch | bounded-autonomy |
| `«liveness-probe»` / `«stall / reap thresholds»` | Your progress signal (process-alive + transcript-freshness) · the recover-slowly / recover-now cutoffs + wall-clock timeout | bounded-autonomy |
| `«safe line»` / `«merge-authorization»` | Stop-at-a-safe-line default (commit + pause) · the explicit, un-self-grantable permission to merge unattended | bounded-autonomy |
| `«integration-branch»` / `«refuter»` | The non-trunk staging branch completed work assembles on · the adversarial gate that replaces the absent human's review | bounded-autonomy |
| `«pause-signal»` / `«ratification-quorum»` | The event a stopped session emits so the supervisor wakes on signal · **frontier**: the body that may evolve the contract within the floor | bounded-autonomy |

## Directing craft (the human seat)

| Slot | What you fill it with | Defined in |
|---|---|---|
| `«report-register»` | The agreed shape of how the fleet reports *to you* (e.g. scannable per-item blocks: id + status tag + one-line attention, depth on tap) | directing-craft |
| `«deep-dive-trigger»` / `«drawing-board-trigger»` | The verbal cue that unlocks exhaustive/teaching output · the cue that forces full rigor on load-bearing work | directing-craft |
| `«lean-categories»` / `«rigor-categories»` | Work classes that default to lean/defer altitude (tooling, ceremony) · classes that default to the drawing board (invariants, safety, persistence, autonomy-authority, design) | directing-craft |
| `«proven-in-anger»` / `«safe-default»` | The dated trust-graduation event that flips a mechanism from built→trusted · the conservative behavior that holds until it does | directing-craft |
| `«commit-fence»` | The negative-scope clause on delegated work ("read-only; leave edits for the lead to commit") | directing-craft · multi-agent |

## Frontend anti-slop

| Slot | What you fill it with | Defined in |
|---|---|---|
| `«player-facing»` | What counts as a user-facing surface in your product | frontend |
| `«run-the-app»` / `«fixture-bridge»` / `«viewport-set»` / `«theme-set»` | How you launch the app · seed fixture state · the viewport + theme matrix to capture | frontend |
| `«screenshot»` / `«snapshot»` / `«tmp»` | Screenshot capture · a11y-tree snapshot · the ephemeral scratch dir | frontend |
| `«house-default»` / `«model-tell-block»` / `«its-default-palette»` | Your model's default house style · the warning block naming it · its give-away palette | frontend |
| `«token-source»` / `«display-font»` / `«body-font-chain»` | Your design-token source of truth · display typeface · body/data font fallback chain | frontend |
| `«rubric»` / `«verdict-subagent»` / `«cycle-cap»` / `«stale-transform-check»` | The review rubric · the throwaway verdict agent · the edit-cycle cap · the served-transform freshness check | frontend |

## Prose anti-slop

| Slot | What you fill it with | Defined in |
|---|---|---|
| `«failure-modes»` | Your durable structural rubric — the shapes generated text fails in, model-version-independent | prose |
| `«banned-words»` / `«banned-tics»` | Your perishable lexical appendix (overused words · punctuation reflexes), dated and re-audited each model tier | prose |
| `«voice»` | The registers you ship, each with its own in-force / relaxed failure modes | prose |
| `«reader-seat»` / `«critic-seat»` | Your two review stances — immersion check vs. adversarial slop-hunt | prose |
| `«authoring-agent»` / `«gen-tier»` / `«critic-tier»` | The prose-owning agent · its generation model tier · the one-step-up rubric-check tier | prose |

## Persona reviewers

| Slot | What you fill it with | Defined in |
|---|---|---|
| `«archetype»` / `«archetype-slug»` | A user archetype and its slug | persona guide · template |
| `«your harness's shared agent-foundation file»` | The file every spawned agent inherits | persona template |
