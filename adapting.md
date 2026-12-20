# Adapting the method to your project

> **In one line.** The decisions a project makes when it adopts these chapters — what each
> one asks you to settle, and what the chapter that explains it says the choice trades —
> gathered in one place.

Read this when you are adapting the method, not when you are learning it. New to the
corpus? Start at [`start/overview.md`](start/overview.md) instead. Each chapter names the things it
asks a project to supply, most of them in a *What you supply* section near its end; this
page gathers those decisions by concern, and each group links the chapter that explains
it. It gives no answers. The right value is your project's, and the reasoning behind each
choice lives in the chapter, not here.

**Two ways through it.** Settle the decisions by hand, or hand the corpus to a coding agent
with the prompt at the top of [`start/overview.md`](start/overview.md) and have it propose a value for
each one against your repo. Either way, check the result against this page: an agent will
invent a value it could not infer, and this list is where you catch one.

## Across every chapter

**The gate.** Decide the checks a branch must pass to land, declare them in one place read
from the trunk, and decide where they also run early: at session start and before close.
Every chapter that names the gate means this one definition, so decide it once.
[Engineering discipline](practice/engineering-discipline-doctrine.md) says what goes in it
and why the cheapest check runs first, and
[measurement discipline](practice/measurement-discipline-doctrine.md) warns that the gate keeps
passing while an instrument a decision rests on is wrong.

**The base branch.** Decide the trunk sessions sync from and merge back into, which is
also the branch the trunk-leak check reads. The [backlog](practice/backlog-system-doctrine.md),
[worktree](practice/worktree-git-workflow-doctrine.md) and
[session](practice/session-lifecycle-doctrine.md) chapters all lean on it.

**The second layer.** Decide what grades a change where a local bypass cannot reach it: a
server-side run, or the land step itself, which runs the checks the trunk declares on the
exact commit. The engineering chapter's reason is that local hooks are necessary but not
sufficient. Either form is a mechanism against a careless agent; a session whose
credential can push the trunk directly can still go around the land, a gap
[promises versus mechanisms](principles/promises-and-mechanisms.md#the-worked-example-the-land-review)
states openly.

**Version control.** The corpus assumes git. [`start/fit.md`](start/fit.md)'s
[when this fits](start/fit.md#when-this-fits-and-when-it-doesnt) section says what a
different system has to supply: its own atomic primitive, verified before you trust the
claim model not to hand one item to two agents.

**The doc tool.** Decide your authoritative lookup for library and API questions: a
documentation server, a vendored snapshot of the docs, or the vendor's site.
[Measurement discipline](practice/measurement-discipline-doctrine.md) asks that it be used even when
you think you know the answer.

**The review model tiers.** Decide which model tier runs each end of the review funnel:
the divergent, coverage-seeking front and the convergent, disproving back.
[Review stances](practice/review-stances-doctrine.md) says the front is where a wrong call costs the
most sessions, and that it is a different skill from adjudication, so there is a case for
choosing its tier for range rather than reusing the back's.

**The mark-ready step.** Decide the point in the work-item lifecycle where a proposal
stops being cheap to change, which is where refinement marks an item ready. The
review-stances chapter puts the coverage review there: earlier, there is nothing to be
blind about; later, its findings are expensive.

**The family and the version probe.** Decide the thing whose version makes a claim
perishable (your harness, your model tier, your platform) and how you read the version
that is running. [Perishable claims](practice/perishable-claims-doctrine.md) says a date tells you a
claim is old, a version tells you whether old matters, and re-dating a claim without
re-probing it manufactures false confidence.

**Debugging and rule authoring ask for little.**
[Debugging discipline](practice/debugging-discipline-doctrine.md) needs only the gate, plus two
companions: a debugging checklist for your runtime, used first for its class of failure,
and the failure-ownership posture from engineering. [Rule authoring](practice/rule-authoring-doctrine.md)
borrows the prose chapter's failure-mode rubric and otherwise is judgement, not values.

## The backlog and the session lifecycle

The [backlog system](practice/backlog-system-doctrine.md),
[work-item refinement](practice/work-item-curation-doctrine.md) and the
[session lifecycle](practice/session-lifecycle-doctrine.md) explain these.

**Ids and where items live.** Decide the id prefix registry (the set of id domains that
minting and validation read), the directory active items live in, and the shipped
directory an item moves to once, at close. The id prefix is not the commit-type prefix that
[`start/overview.md`](start/overview.md)'s worked example names; keep the two apart.

**The section names.** Decide the spec and intent section headings the stage checks fire
against, the resume section that holds a multi-session handoff, and the decomposition
keywords the designing-to-ready gate scans for. Refinement carries the same spec and intent
pair over from the backlog chapter.

**The priority buckets.** Decide the few ordered values an item's priority may take, and
which one an item with no priority ranks at. The backlog chapter leaves it to your
implementation whether these values live as constants in the source or in a config
object; it advises one config object only if you expect them to vary from one
deployment to the next.

**The session's verbs.** Decide your router flows (at least the start and close pair), the
next-and-claim verb that picks and claims in one step, the deterministic rule that turns an
item into a branch name, how a worktree syncs from the base branch, and the ready-check a
session prints before its first code. The session chapter's pause shape is
release-on-pause: drop the claim, keep the branch.

**The handoff note and auto-chaining.** Decide the durable, in-repo note a paused item
carries, and, if you chain phases into successor sessions, the trigger that fires the
successor and the depth guard that stops a runaway chain.

**The two opt-in modules.** Decide whether to run the post-gate quality review and the
close-tail instrumentation. The session chapter says they are separable: the lifecycle works
without them, and a project with neither drops them cleanly.

**Refinement's own two.** Decide the mark-ready verb (your gate verb: it re-derives readiness
from committed state and refuses anything short) and the mutex that stops two refiners
taking one item at once.

## Worktrees, claims and liveness

The [worktree workflow](practice/worktree-git-workflow-doctrine.md) explains these, and the
[backlog system](practice/backlog-system-doctrine.md) owns the claim model they consume.

**Where things live and what the scripts are called.** Decide the lock directory every
worktree can see, the directory the worktrees live under, and your names for sync,
finalize, the merge-lock and the reaper. The claim namespace is already generic and needs
no change.

**The timeouts.** Decide the merge-lock's stale timeout, the age at which a held lock may be
stolen, sized over your worst-case merge-back window; the liveness timeout, which is
separate and says how stale a heartbeat may be before its owner counts as dead; and the
grace window that spares a new worktree that has not claimed yet.

**The liveness source.** Decide the per-session id your harness exports and the artifact
whose freshness proves a claim is live. The backlog chapter marks this one as coupled to
the harness, not a constant swap: a project on a different harness must supply its own
heartbeat artifact or fall back to claim absence alone, and
[`start/overview.md`](start/overview.md) calls it the harder half of any port.

**The bypass variable and the process-kill hook.** Decide the environment variable the
commit gate honours as "skip me" for automated commits (CI never honours it), and,
optionally, a hook that kills a session's stray subprocesses.

## The engineering gate and its invariants

[Engineering discipline](practice/engineering-discipline-doctrine.md) explains these.

**The tracker and the baseline check.** Decide where a captured failure lands with its
evidence, and the opening step that makes a session look at inherited failures first. The
chapter's reason is that observing at the start forces a deliberate choice, where finding
the failure at close forces a surprise; its bar is zero invisible failures.

**The three gate checks and the disable directive.** Decide your linter, type checker and
test runner, run cheapest first, because a lint error often causes the type error that
follows it. Run each in its strictest mode, since loose settings let whole classes of bug
commit, and decide your inline-disable syntax: by exception, with a reason, never
file-wide. The chapter adds that the unused-directive report should fail the build, not
warn.

**How a strict rule lands.** For each rule you add to a codebase that already breaks it,
decide whether it starts as a warning or as an error. A warning makes the debt countable
without turning the build red; for a small rule whose every hit is genuine, it only trains
people to ignore warnings. Either way, the rule flips to error only once it is at zero.

**The bypass and the end-to-end suite.** Decide the flag that lets automated commits skip
the local gate, which CI never honours, and whether a slower end-to-end suite runs at the
merge. The chapter keeps the per-commit triad fast and runs the end-to-end suite at the
merge, the last point that can still block, skipping it for changes that touch no UI.

**Layers and their boundary.** Decide your layers, the direction each may depend in, and
the lint rule that makes a cross-boundary import a build error. The chapter's reason is that
coupling compounds, so a violation blocks, and the fix is a new abstraction, not a disabled
rule.

**Coverage floors.** Decide your coverage tool and a floor per area. A floor set at today's
number turns noise into red builds and invites gaming; one a few points below absorbs the
noise. Per area, because a single number for the repo hides an untested corner, and a run
that measured nothing must fail loudly.

**The never-wipe contract for stored data.** Decide your ordered migration list, the
version field that records the last one applied, the runtime coverage stamp and reporter
that prove each migration is tested, and the check that bans read-time defaults. The
chapter treats old stored data as an input contract: scraping test source counts a test
that never runs, and a read-time default is never persisted. A wipe is break-glass only.

**The multiplicity axis.** Decide the id that scopes all state (a tenant, user or account
id), the namespaced storage keys, the swappable storage interface, and the marker that flags
a decision which would break a swap. The chapter calls this cheapest now and most expensive
later, and says it asks for no multi-tenant feature, only that you not foreclose one.

**The shared type module.** Decide which shared-type file is lead-owned, and the accessor
helper that lets consumers move off a widened type one at a time. The chapter's reasons:
hand estimates of blast radius run low, so measure them, and decomposing through the
accessor keeps the build green. Never widen a type speculatively.

## The harness, hooks and cost

[Working with the harness](practice/claude-code-harness-doctrine.md) and
[cost hygiene](practice/cost-hygiene-doctrine.md) explain these.

**Commands the allowlist can read.** Decide your permission-rule syntax and which output
formatters may follow a pipe. The harness chapter says a chained command prompts even when
each part is pre-approved, and the stall is pure waste; atomicity is logical, not literal.

**The editing tools.** Decide your structured editor, your batch-substitute tool and your
symbol navigation. The structured editor's uniqueness check is real safety for targeted
edits but costs many times the tokens on bulk ones; a batch substitution is safe only
because the gate runs after it; symbol navigation returns the true reference set but can
under-count on a cold start.

**The hooks.** Decide where version-controlled hooks live, the setting that points the
version-control system at them, and the install step that repairs them. The chapter repairs
only on that single-actor step and warns elsewhere, because repairing on session start
would flip shared config for every worktree; a local hook is never enough on its own.

**The commit grammar.** Decide your commit-type prefixes, written so automation's own
subjects pass. The chapter keeps one validator, so the grammar cannot drift, and makes the
bypass an explicit sentinel rather than a guess from the terminal.

**The run-until-verifiable loop.** Decide the stop hook, the goal source the loop grades
against, and the paths it may not edit unattended. The chapter ends the loop on a budget,
lets it fail open, and warns on integrity when someone is watching but blocks when no one is;
it is the mechanism most coupled to your harness.

**Telemetry and plugins.** Decide where the harness logs tool calls and rejections, what
usage signal it offers, and where you switch an external discipline library on or off. The
chapter changes settings only by pattern, never by a raw count, leaves every cut to the
human, and warns that two calibrations loaded at once are one too many.

**One capture point for cost.** Decide the single script every exit path routes its cost
record through, which callers you have (a graceful-exit hook, the close ceremony, the pause
verb), and the label each caller stamps. Cost hygiene's reason: with one capture point, a
new exit path cannot skip instrumentation silently, and the label's value set stays open.

**Attribution and reporting.** Decide how the close ceremony hands the work-item id to the
capture, what tool reports per-session cost, and the measured threshold at which a flat
log is no longer enough. The chapter treats the flat log as the floor and escalates only on
a measured trigger.

**What the ledger records.** Decide whether to add the optional value signal (caught,
noise, nothing) and a per-merge timing log kept beside the cost log. In the chapter, an
absent value means the check did not run, a zero means it ran and caught nothing, and a
sustained zero is the prune trigger.

**Budgets on standing context.** Decide a budget per always-loaded surface, an aggregate
ceiling across the rule corpus, a path-scoped mechanism that loads a rule only when a
matching file is read, and the start-of-session checks that warn. A budget too tight trains
everyone to ignore it, one too loose never fires; per-file budgets alone are unbounded
across file count; and the checks warn rather than block, because a block invites
workarounds.

**Context and effort.** Decide how you use your harness's compact, reset and rewind
commands, and its effort dial if it has one. The chapter compacts at named points rather
than waiting for a worse-timed automatic one, and sets a floor on effort for work that needs
the model's full reasoning.

## Multi-agent coordination

[Multi-agent coordination](practice/multi-agent-coordination-doctrine.md) explains these.

**The constitution and protected files.** Decide the rule file every subagent inherits (the
role brief wins where they conflict) and which high-blast-radius files only the lead may
edit, so that several agents never race on the one file everything imports.

**The team.** Decide your roster of agent roles and their write scopes, and a cap on team
size. The chapter treats the cap as a budget, not a capability limit, because cost scales
with the number of agents.

**Model tiers.** Decide which model each tier name maps to. The chapter routes each task to
the cheapest tier that can do it and never makes the top tier a standing assignment.

**Isolation and declared surfaces.** Decide how an agent that holds a shell gets its own
copy of the repo, and how a work item declares the single-author surfaces it edits. The
chapter calls isolation necessary but never sufficient, because isolated worktrees share
one repository database, and its batch selector enforces only what was declared.

**The opt-in modules.** Decide whether to adopt the code-navigation and UI-discipline
modules; both are separable, and a project without them drops them rather than carry rules
nothing reads.

## Bounded autonomy and fleet supervision

[Running a fleet of agents unattended](practice/bounded-autonomy-doctrine.md) explains these, and
[the threat model](principles/careless-agent-threat-model.md) says what its guards do not
contain.

**The orchestrator, the child and the contract.** Decide the process that launches and
monitors unattended sessions, what one unattended session is, and the versioned record of a
session's tools, mode, caps and prompt rules.

**The floor.** Decide your hard prohibitions and, for each, what holds it: a mechanism
where one is cheap, a tripwire otherwise, and the gap written down. The chapter fixes the
prohibitions for every setting and grades only their enforcement; it names no programmatic
writer for the floor, so only a human moves it.

**The permission scope.** Decide the confinement each session is handed at launch: an
allowlist plus an enumerated write-deny. The chapter measured that the ambient permission
store and hooks merge into the child's, so the allowlist is a lower bound and the deny
carries the load.

**Liveness and its thresholds.** Decide your progress signal and the stall and reap cutoffs
behind it, plus a hard wall-clock timeout. The chapter's lesson is that liveness is
progress, not presence: a supervisor that keys on a live process or a held claim calls a
hung session healthy.

**The safe line and the merge authorization.** Decide the point past which a session needs
a human, by default commit and pause, and the explicit permission to merge unattended that a
session can never grant itself. At that line you also choose between parking completed work
on an integration branch for one batch review and promoting each session as it goes green,
which trades review granularity for latency.

**The refuter.** Decide the adversarial critic that replaces the absent human's review. The
chapter allows no discount for a small diff, because the trivial-looking change is where a
weakened assertion hides.

**The pause signal and the quorum.** Decide the event a stopped session emits so the
supervisor wakes on signal, and, only if you adopt the frontier section, the body that may
amend the contract within the floor. The chapter calls that quorum the optional,
least-proven layer.

## Directing craft

[Directing craft](practice/directing-craft-doctrine.md) explains these.

**The report register.** Decide how the fleet reports to you. The chapter keeps reports
terse by default, with depth one sentence away, and treats the register as something to fix
and re-calibrate; the exact format is disposable.

**The triggers and the categories.** Decide the cues that raise reporting depth and work
rigor, and which classes of work default to lean and which to full rigor. The chapter
chooses by category rather than by mood, which inverts under pressure, and says to re-derive
the split for your own stakes.

**Trust graduation and the commit fence.** Decide the dated event that moves a mechanism
from built to trusted, the conservative default that holds until then, and the clause that
keeps delegated work read-only. If your agents only ever run watched, the chapter says the
graduation gating is overhead, though the refuter still earns its place.

## Frontend anti-slop

[Frontend anti-slop](domains/frontend-anti-slop-doctrine.md) explains these.

**The house default and the warning against it.** Find your model's default look and name it
in a warning. The chapter says a stale warning is worse than none, because it gives false
confidence, and that when space is short the warning about the default is the half to keep.

**Tokens and fonts.** Decide your design-token source, display face and body font chain, and
give exact tokens rather than adjectives: every freedom left to judgement is one the default
takes back. Overriding system fonts everywhere trades legibility for distinctiveness, an
accessibility cost.

**Looking before you change.** Decide what counts as a visible change, how you run the app
and seed its state, the viewports and themes you capture, and the scratch path for evidence.
The chapter's reason is that editing blind destroys an honest before-and-after; it prefers
the accessibility snapshot to an image unless the call is visual.

**The review loop.** Decide your rubric, the cap on edit cycles, the throwaway agent that
reads screenshots for a verdict, and the check that the served page is fresh. The cap turns
open-ended polish into a loop that ends, and the verdict agent keeps image tokens out of the
lead.

## Prose anti-slop

[Prose anti-slop](domains/prose-anti-slop-doctrine.md) explains these.

**The two rubrics.** Decide your structural failure modes, which outlast any model version,
and your dated lists of overused words and tics, which do not. The chapter says a stale list
is worse than none, and the perishable half must never stand in for the durable one.

**Voices and seats.** Decide the registers you ship, each with the failure modes in force for
it, and your two review seats, a reader and a critic. One rubric applied everywhere "fixes"
surfaces that were already right, and one seat cannot do both jobs, because the reader's
immersion is what the critic must suspend.

**Who writes and who checks.** Decide the agent that owns your prose, its generation tier and
the tier that checks it against the rubric. The chapter states no trade for this choice.

## Persona reviewers

The [persona guide](domains/stakeholder-persona-guide.md) and
[persona template](domains/stakeholder-persona-template.md) explain these.

**The roster.** Decide your user archetypes, chosen for your product's risk surface and kept
apart by concern, since overlapping personas drift into one generic voice.

**How they run.** Decide when a persona is spawned, what it may read, and its model tier.
The guide keeps personas off the source, because one that reads it reasons like a builder,
and calibrates each before it gets a standing seat.

**Each persona.** Fill the template for one archetype, its slug and the shared agent
foundation it inherits. The template warns that a blank left generic produces generic
feedback, and that filling in what it marks as fixed weakens the discipline.
