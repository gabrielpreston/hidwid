# Adapting the method to a project

> **In one line.** The decisions a project makes when it adopts these chapters, and what
> each one asks the project to settle, gathered in one place.

This page is for adapting the method, not for learning it; a newcomer starts at
[`start/overview.md`](start/overview.md) instead. Each chapter names the things it asks a
project to supply, most of them in a "What a project supplies" section near its end (directing
craft calls its section "What a setup supplies"); this page gathers those decisions by
concern, and each group links the chapter that explains it. It gives no answers. The right
value is the project's, and the reasoning behind each choice lives in the chapter, not here.

There are two ways through it: settle the decisions by hand, or hand the method to a coding
agent with the prompt at the top of [`start/overview.md`](start/overview.md) and have it
propose a value for each one against the repository. Either way, the result is checked against
this page: an agent will invent a value it could not infer, and this list is where one is
caught.

## Across every chapter

- **The gate.** Decide the checks a branch must pass to land, declare them in one place read
  from the trunk, and decide where they also run early: at session start and before close.
  Every chapter that names the gate means this one definition, so decide it once.
  [Engineering discipline](practice/engineering-discipline.md) says what goes in it
  and why the cheapest check runs first, and
  [measurement discipline](practice/measurement-discipline.md) warns that the gate keeps
  passing while an instrument a decision rests on is wrong.
- **The base branch.** Decide the trunk sessions sync from and merge back into, which is
  also the branch the trunk-leak check reads. The [backlog](practice/backlog-system.md),
  [worktree](practice/worktree-git-workflow.md) and
  [session](practice/session-lifecycle.md) chapters all lean on it.
- **The second layer.** Decide what grades a change where a local bypass cannot reach it: a
  server-side run, or the land step itself, which runs the checks the trunk declares on the
  exact commit. The engineering chapter's reason is that local hooks are necessary but not
  sufficient. Either form is a mechanism against a careless agent; a session whose
  credential can push the trunk directly can still go around the land, a gap
  [promises versus mechanisms](principles/promises-and-mechanisms.md#the-worked-example-the-land-review)
  states openly.
- **Version control.** The method assumes git. [`start/fit.md`](start/fit.md)'s
  [when this fits](start/fit.md#when-this-fits-and-when-it-doesnt) section says what a
  different system has to supply: its own atomic primitive, verified before the claim model
  is trusted not to hand one item to two agents.
- **The doc tool.** Decide the authoritative lookup for library and API questions: a
  documentation server, a vendored snapshot of the docs, or the vendor's site.
  [Measurement discipline](practice/measurement-discipline.md) asks that it be used even when
  the answer seems known.
- **The family and the version probe.** Decide the thing whose version makes a claim
  perishable (the harness, the model tier or the platform) and how the version that is
  running is read. [Perishable claims](practice/perishable-claims.md) says a date shows a
  claim is old, a version shows whether old matters, and re-dating a claim without
  re-probing it manufactures false confidence.
- **Debugging and rule authoring ask for little.**
  [Debugging discipline](practice/debugging-discipline.md) needs only the gate, plus two
  companions: a debugging checklist for one runtime, used first for its class of failure,
  and the failure-ownership posture from engineering. [Rule authoring](practice/rule-authoring.md)
  borrows the prose chapter's failure-mode rubric and otherwise is judgement, not values.

## Review stances

[Review stances](practice/review-stances.md) explains these.

- **The review model tiers.** Decide which model tier runs each end of the review funnel:
  the divergent, coverage-seeking front and the convergent, disproving back. The chapter says
  the two need not be the same, and makes the case for a divergent model chosen for
  exploratory range rather than reusing the back's.
- **The mark-ready step.** Decide the point in the work-item lifecycle where a proposal
  stops being cheap to change, which is where refinement marks an item ready. The chapter
  puts the coverage review there: earlier, there is nothing to be blind about; later, its
  findings are expensive.
- **Which items get the coverage pass.** Decide the classes of item that get the divergent
  pass, and the record a light item carries when it declines it.

## The backlog and the session lifecycle

The [backlog system](practice/backlog-system.md),
[work-item refinement](practice/work-item-curation.md) and the
[session lifecycle](practice/session-lifecycle.md) explain these.

- **Ids and where items live.** Decide the id prefixes (the set of id domains that minting
  and validation read) and where items live: a shared board, or a backlog directory in the
  project tree and the directory an item moves to once, at its close. The id prefix is not
  the commit-type prefix that [`start/overview.md`](start/overview.md)'s worked example
  names; the two are kept apart.
- **The section names.** Decide the spec and intent section headings the stage checks read,
  the resume section that holds a multi-session handoff, and the decomposition words the
  decomposition check looks for. Refinement carries the same spec and intent pair over from
  the backlog chapter.
- **The priority buckets.** Decide the few ordered values an item's priority may take, and
  which one an item with no priority ranks at. Whether these live as constants in the source
  or in one configuration object is an implementation choice, and the backlog chapter says
  one object pays only when the values vary between deployments.
- **The session's verbs.** Decide the router flows (at least the start and close pair),
  which can be a tool or a habit of the lead; the next-and-claim verb that picks and claims in
  one step; the fixed rule that turns an item into a branch name; how a worktree syncs from
  the trunk; and the ready-check a session prints before its first code. The session
  chapter's pause shape is release-on-pause: drop the claim, keep the branch.
- **The handoff note.** Decide the durable, in-repository note a paused item carries: what is
  done, what is next and what is in flight.
- **The two opt-in modules.** Decide whether to run the advisory factoring review after the
  gate, and the close's instrumentation steps, which the cost-hygiene chapter owns. The
  session chapter says they are separable: the lifecycle works without them, and a project
  with neither drops them cleanly.
- **Refinement's own two.** Decide the mark-ready step, which re-derives readiness from
  committed state and refuses anything short, and the hold that keeps two refiners off one
  item.

## Worktrees, claims and liveness

The [worktree workflow](practice/worktree-git-workflow.md) explains these, and the
[backlog system](practice/backlog-system.md) owns the claim model they consume.

- **Where things live and what the operations are called.** Decide where the lock lives, a
  place every worktree of the repository sees; the directory the worktrees live under, which
  reaping reads; and the project's names for the four operations: sync, finalize, the
  merge-lock and reaping. The claim namespace is already generic and needs no change.
- **The timeouts.** Decide the merge-lock's stale timeout, the age at which a held lock may be
  taken over, sized over the longest land; the liveness timeout, which is separate and says
  how stale a session's heartbeat may be before the liveness check calls its owner dead; and
  the grace window that spares a new worktree that has not claimed yet.
- **The liveness source.** Decide the per-session id the harness exports, the per-session
  record that shows a claim is live (such as a transcript's last write or a session
  registry), and the liveness check that answers whether a branch's owner is live or dead.
  The backlog chapter marks the record as tied to the harness, not a value to swap: a project
  on a different harness supplies its own record or falls back to claim absence alone, and
  [the fit page](start/fit.md#when-this-fits-and-when-it-doesnt) calls supplying it the
  harder half of any port.
- **The bypass signal and the process-stop hook.** Decide the environment variable that tells
  the commit hooks to skip themselves for automated commits, and, optionally, a hook that
  stops a session's stray processes, such as a dev server.

## The engineering gate and its invariants

[Engineering discipline](practice/engineering-discipline.md) explains these.

- **The tracker and the baseline check.** Decide where a captured failure lands with its
  evidence, and the opening step that makes a session look at inherited failures first. The
  chapter's reason is that observing at the start forces a deliberate choice, where finding
  the failure at close forces a surprise.
- **The three gate checks and the disable directive.** Decide the linter, type checker and
  test runner, run cheapest first, because a lint error often causes the type error that
  follows it. Run each in its strictest mode, since loose settings let whole classes of bug
  commit, and decide the inline-disable syntax: by exception, with a reason, never
  file-wide. The chapter adds that the unused-directive report should fail the build, not
  warn.
- **How a strict rule lands.** For each rule added to a codebase that already breaks it,
  decide whether it starts as a warning or as an error. A warning makes the debt countable
  without turning the build red; for a small rule whose every hit is genuine, it only trains
  people to ignore warnings. Either way, the rule flips to error only once it is at zero.
- **The hook bypass and the end-to-end suite.** Decide the auditable signal automated commits
  set to skip the local layer of the gate, which the second layer never honours, and whether a
  slower end-to-end suite runs at the merge. The chapter keeps the fast checks fast and runs
  the end-to-end suite at the merge, the last point that can still block, skipping it for
  changes that touch no UI.
- **The second platform.** Where a project runs on more than one platform, decide the host its
  touched tests run on before each land, and where the trunk's last run there is kept. The
  chapter's second-platform test compares the branch head's run there with that last run, and
  is a promise the lead keeps.
- **Layers and their boundary.** Decide the layers, the direction each may depend in, and
  the lint rule that makes a cross-boundary import a build error. The chapter's reason is that
  coupling compounds, so a violation blocks.
- **Coverage floors.** Where a project keeps floors, which is a choice where its stack has a
  coverage tool, decide the tool and a floor per area. A floor set at today's number turns
  noise into red builds and invites gaming; one a few points below absorbs the noise. Per
  area, because a single number for the repo hides an untested corner, and a run that measured
  nothing must fail loudly.
- **The never-wipe contract for stored data.** Decide the ordered migration list, the
  version field that records the last one applied, the runtime coverage stamp and reporter
  that prove each migration is tested, and the check that bans read-time defaults. The
  chapter treats old stored data as an input contract: scraping test source counts a test
  that never runs, and a read-time default is never persisted. A wipe is break-glass only.
- **The multiplicity axis.** Decide the id that scopes all state (a tenant, user or account
  id), the namespaced storage keys, the swappable storage interface, and the marker that flags
  a decision which would break a swap. The chapter calls this cheapest now and most expensive
  later, and says it asks for no multi-tenant feature, only that none be foreclosed.
- **The shared type module.** Decide which shared-type file is lead-owned, and the accessor
  helper that lets consumers move off a widened type one at a time. The chapter's reasons:
  hand estimates of blast radius run low, so measure them, and decomposing through the
  accessor keeps the build green. No shared type is widened speculatively.

## The harness, hooks and cost

[Working with the harness](practice/claude-code-harness.md) and
[cost hygiene](practice/cost-hygiene.md) explain these.

- **Commands the allowlist can read.** Decide the permission-rule syntax and which output
  formatters may follow a pipe. The harness chapter says a chained command prompts even when
  each part is pre-approved, and the stall is pure waste; the test is logical atomicity, not
  the literal chain.
- **The guards.** Decide the checks that screen an action before it runs, each stating what
  it does when it is unable to run. The harness chapter treats a refusal as a stop: the agent
  follows its remedy or reports it, and does not retry it through a wrapper or another
  spelling.
- **The editing tools.** Decide the structured editor, the batch-substitute tool and the
  symbol navigation. The structured editor's uniqueness check is real safety for targeted
  edits but costs many times the tokens on bulk ones; a batch substitution is safe only
  because the gate runs after it; symbol navigation returns the true reference set but can
  under-count on a cold start.
- **The hooks.** Decide where version-controlled hooks live, the setting that points the
  version-control system at them, and the install step that repairs them. The chapter repairs
  only on that single-actor step and warns elsewhere, because repairing on session start
  would flip shared config for every worktree; a local hook is never enough on its own.
- **The commit grammar.** Decide the commit-type prefixes, written so automation's own
  subjects pass, and the explicit signal automation sets to skip the local hooks. The chapter
  keeps one validator with two callers, the local hook and the land's run of the checks,
  which should honour no bypass, so the grammar cannot drift.
- **The run-until-verifiable loop.** Only for a project that runs it: the implementation this
  came from no longer does. Decide the stop hook, the goal source the loop grades against,
  and the paths it may not edit unattended. The loop needs a harness with a programmable stop
  hook.
- **Telemetry and plugins.** Decide where the harness logs tool calls and rejections, what
  usage signal it offers, and where an external discipline library is switched on or off. The
  chapter changes settings only by pattern, never by a raw count, leaves every cut to the
  human, and warns that two calibrations loaded at once are one too many.
- **One capture point for cost.** Decide the single script every exit path routes its cost
  record through, the exit paths the project has (the deliberate close relied on, and a
  shutdown hook, where the harness has one, as a fallback), and the label each caller stamps.
  Cost hygiene's reason: with one capture point, a new exit path cannot skip instrumentation
  silently.
- **Attribution and reporting.** Decide how the close ceremony hands the work-item id to the
  capture, what tool reports per-session cost, and the measured threshold at which a flat
  log is no longer enough. The chapter treats the flat log as the floor and escalates only on
  a measured trigger.
- **The usage reading.** Decide where the shared usage limit's current level is read, if the
  harness or its subscription has one. In the cost chapter the human sets a ceiling on that
  quota and a cap on how many agents run at once, and the lead starts no new agent once usage
  passes a threshold below the ceiling.
- **What the ledger records.** Decide whether to add the optional value signal (caught,
  noise, nothing) and a per-merge timing log kept beside the cost log. In the chapter, an
  absent value means the check did not run, a zero means it ran and caught nothing, and a
  sustained zero is the prune trigger.
- **Budgets on standing context.** Decide a budget per always-loaded surface, an aggregate
  ceiling over all of those rule files together, a path-scoped mechanism that loads a rule
  only when a matching file is read, and the start-of-session checks that warn. A budget too
  tight trains everyone to ignore it, one too loose never fires; per-file budgets alone are
  unbounded across file count; and the checks warn rather than block, because a block invites
  workarounds.
- **Context and effort.** Decide how the harness's compact, reset and drop-last-turn
  operations are used, and its effort dial if it has one. The chapter compacts at named points
  rather than waiting for a worse-timed automatic one, and sets a floor on effort for work that
  needs the model's full reasoning.

## Multi-agent coordination

[Multi-agent coordination](practice/multi-agent-coordination.md) explains these.

- **The constitution and protected files.** Decide the rule file every lane inherits (the
  role brief wins where they conflict) and which files with a wide blast radius only the lead
  may edit, so that several lanes never race on the one file everything imports.
- **The roles and the lane cap.** Decide the roster of agent roles and their write scopes,
  and a budget for how many lanes run at once. The chapter treats the cap as a budget, not a
  limit of what the harness can do, because cost scales linearly with the number of lanes.
- **Model tiers.** Decide the tier aliases, each mapped to the current best model in its
  class, and each role's default tier, named in its definition.
- **Isolation.** Decide how a lane that holds a shell gets its own working copy, and what the
  version control still shares between lanes. The chapter calls isolation necessary and not
  sufficient, because isolated worktrees share one repository database.
- **The opt-in modules.** Decide whether to adopt the code-navigation and UI-discipline
  modules; both are separable, and a project without them drops them rather than carry rules
  nothing reads.

## Bounded autonomy and the lead's lanes

[Bounded autonomy: a lead, its lanes and a fixed floor](practice/bounded-autonomy.md)
explains these, and [the threat model](principles/careless-agent-threat-model.md) says what
its guards do not contain.

- **The floor and its holders.** Decide the hard prohibitions, fixed for every session, and
  for each arm what holds it, said once: a mechanism, a tripwire, a record only, a promise, a
  named exception, or no holder today where nothing beyond a promise holds it. The chapter
  fixes the prohibitions for every setting and grades only their enforcement; the floor moves
  by a human's edit and by no programmatic writer.
- **The wake.** Decide the event that tells the lead or a session that something changed,
  such as the notice before a session's next write that the trunk moved, and a timer as the
  backstop the chapter calls for; no source the chapter cites describes such a timer running
  today.
- **The merge authorization.** Decide who may start a land. In the chapter it is the lead,
  after the declared checks and the land review, with each lane handing its land back.

The chapter's third part tells, in the past tense, how its retired orchestrator ran sessions
with no human watching: the confinement each session was handed at launch, the liveness
thresholds behind its supervisor, the safe line and the refuter. They are decisions only for a
project that runs sessions unattended; the implementation this came from no longer does.

## Directing craft

[Directing craft](practice/directing-craft.md) explains these.

- **The report register.** Decide how the agents report to the director. The chapter keeps
  reports scannable, one block per item with depth on request, and treats the register as
  something to fix and re-calibrate; the exact format is disposable.
- **The triggers and the categories.** Decide the cues that raise reporting depth and work
  rigor, and which classes of work default to lean and which to full rigor. The chapter
  chooses by category rather than by mood, which inverts under pressure, and re-derives the
  split for a project's own stakes.
- **Trust graduation and the dispatch fence.** Decide the dated event that moves a mechanism
  from built to trusted, the conservative default that holds until then, the refuter, and the
  scope clause on dispatched work, such as a declared write scope, its own branch and no land.
  Where agents only ever run with the director watching, the chapter says the graduation
  gating is overhead, though the refuter still earns its place.

## Frontend anti-slop

[Frontend anti-slop](domains/frontend-anti-slop.md) explains these.

- **The house default and the warning against it.** Find the current model's default look
  and name it in a warning. The chapter says a stale warning is worse than none, because it
  gives false confidence.
- **Tokens and fonts.** Decide the design-token source, display face and body font chain, and
  give exact tokens rather than adjectives: every freedom left to judgement is one the default
  takes back. Overriding system fonts everywhere trades legibility for distinctiveness, an
  accessibility cost.
- **Looking before changing.** Decide what counts as a visible change, how the app is run and
  its state seeded, the viewports and themes captured, and the scratch path for evidence. The
  chapter's reason is that editing blind destroys an honest before-and-after; it uses the
  cheap structural snapshot before an image unless the call is visual.
- **The review loop.** Decide the rubric, the cap on edit cycles, the throwaway agent that
  reads screenshots for a verdict, and the check that the served page is fresh. The cap turns
  open-ended polish into a loop that ends, and the verdict agent keeps image tokens out of the
  lead.

## Prose anti-slop

[Prose anti-slop](domains/prose-anti-slop.md) explains these.

- **The two rubrics.** Decide the structural failure modes, which outlast any model version,
  and the dated lists of overused words and tics, which do not. The chapter says a stale list
  is worse than no list.
- **Voices and seats.** Decide the registers the product ships, each with the failure modes
  in force for it, and the two review seats, a reader and a critic. One rubric applied
  everywhere "fixes" surfaces that were already right, and one seat cannot do both jobs,
  because the reader's immersion is what the critic must suspend.
- **Who writes and who checks.** Decide the agent that owns the prose, its generation tier and
  the tier that checks it against the rubric.

## Persona reviewers

The [persona guide](domains/stakeholder-persona-guide.md) and
[persona template](domains/stakeholder-persona-template.md) explain these.

- **The roster.** Decide the user archetypes, chosen for the product's risk surface and kept
  apart by concern, since overlapping personas drift into one generic voice.
- **How they run.** Decide when a persona is spawned, what it may read, and its model tier;
  one or two persona seats join the review a change already earns. The guide shows a persona
  only the surface its user sees, never the code, and calibrates each against known real-user
  feedback before it gets a standing seat.
- **Each persona.** Fill the template for one archetype, its slug and the shared agent
  foundation it inherits. The template warns that a blank left generic produces generic
  feedback, and that filling in what it marks as fixed weakens the discipline.
