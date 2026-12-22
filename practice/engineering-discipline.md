# Engineering discipline: enforce the invariant, don't rely on the habit

> **In one line.** Convert each engineering discipline from a habit anyone can skip into
> a structure the build itself enforces, so that a violation is a visible failure rather
> than a silent omission, and name the one check the land does not read as a promise the
> lead keeps.

**TL;DR**
- Transitive ownership: a failure a session sees is its own to fix, capture or surface,
  whoever caused it, and a success it claims needs fresh evidence, not confidence.
- One gate, a fixed and ordered set of checks every change passes before it lands through the
  land path, run when
  a session opens and before it closes. A rule that goes inert reports nothing, which reads
  like a rule finding nothing. A gate's false-block and bypass rates are measured before it
  changes.
- A local hook gives fast feedback; the layer a local bypass does not reach is a server-side
  run or the land step itself.
- A project on more than one platform tests the parts a change touches on the second
  platform before each land.
- Layered import boundaries held by a lint error, not by convention.
- Every dependency beyond the standard library is an admission: one reviewed change that moves
  the manifest, the lockfile, the vendored copy and an allowlist together.
- Coverage floors, where a project keeps them, set just below current as a floor against
  regression.
- A time-threshold test gets a margin or an injected clock.
- Old stored records migrate forward and are never wiped; a census proves each step runs.
- No single-tenant assumption in the data model (the swap contract).
- The blast radius of widening a shared type is measured before the work is planned, and no
  shared type is widened speculatively.

**Read this when** setting the invariants a codebase enforces mechanically.
**Big ideas:** [mechanical enforcement over habit](../start/overview.md#5-mechanical-enforcement-over-habit)

---

Terms used here: the **gate**, or merge gate, is the set of checks a change must pass to land,
declared once and read from the trunk; the **trunk** is the shared branch sessions sync from
and land on; to **land** a change is to bring it onto the trunk; a **session** is one bounded
unit of agent work; the **lead** is the agent session that dispatches other agents and runs the
lands; the **operator** is the one human who owns the project and its design decisions. A
rule's grade (mechanism, tripwire or promise) is the one [promises versus
mechanisms](../principles/promises-and-mechanisms.md) defines.

This chapter is about keeping a codebase correct as it grows and as the people and agents
editing it turn over. Each discipline it covers ("write tests", "don't couple the layers",
"own the failures", "don't break old data") is a cultural habit until something enforces it.
A discipline that survives as good intention alone is skipped sooner or later: under
pressure, by a newcomer, or by an agent that never absorbed the culture, and the skip is
silent until it costs something. The move is applied ten ways below. Eight encode the
discipline as a gate, a floor, a boundary or a census, so that violating it is a visible
failure; two are promises kept beside the gate: the second-platform test, which the lead
keeps, and the margin on a time-threshold test.

A project supplies its own values, such as its layer set, its lint rules and its coverage
tool; [What a project supplies](#what-a-project-supplies) near the end collects them. What
hidwid-tools, one implementation of this method, does for this chapter is mapped in
[`implementations.md`](../implementations.md).

The [session lifecycle chapter](./session-lifecycle.md) fixes when the gate runs: the same
checks at the opening baseline and before the close. This chapter says what the gate
contains and which standing invariants it defends. The lifecycle says when work commits;
this chapter says what has to be true before it does.

## Why this shape

A growing codebase accumulates correctness obligations: tests have to exist, layers have to
stay decoupled, old persisted data has to keep loading, failures have to be owned. Each is
normally carried as a norm, something the team agrees to and mostly remembers. Norms fail in
three ways, and all three compound over time.

- **Pressure.** Under a deadline the norm is the first thing dropped, because dropping it is
  invisible this week and costs something later.
- **Turnover.** A new contributor, human or agent, never absorbed the norm. Nothing in the
  repository says it; the knowledge lived in people who moved on.
- **Erosion.** Each skip looks harmless ("just this once"), so the norm degrades one
  reasonable-looking exception at a time until it is gone.

The defence against all three is to make the obligation mechanical. A gate that fails the
build, a coverage floor the gate fails below, an import-boundary lint that errors, a
migration census that refuses a gap: none of these depends on anyone remembering or caring.
Each turns "should" into "may not proceed until", the one form of discipline that survives
pressure, turnover and erosion.

The eight ideas below apply that move, roughly in dependency order. Ownership is the
posture; the gate is the enforcement point; the second-platform test is a promise the lead
keeps beside the gate, for a platform one host does not run; the boundary, the floor, the
never-wipe contract and the no-singleton contract are the standing invariants the gate
defends; and the speculative pass protects the costliest change of all, a widening of the
shared type contract, by measuring its blast radius before the work is scoped.

One theme recurs. A gate that can pass without enforcing anything is worse than no gate,
because its green result buys false confidence. A coverage gate that passes when no tests
ran, a migration census that counts a deleted test as covered, a budget check that a
worktree can bypass: each looks green while enforcing nothing. Several ideas below spend
their hardest design effort on closing the gate's own escape hatches rather than on the
happy path.

What the gate runs is declared once and read from the trunk, not from the branch under
judgement; [the gate is the product](../principles/gate-is-the-product.md) says why.

## Transitive ownership of failures

Any failing check a session meets is its problem, whoever caused it. The moment a session
sees a failure, at the opening baseline, mid-work or at the close, it owns the decision about
that failure, even when its own changes are blameless. "It was already broken" is not a
response. The repository's state at the end of a session is the baseline the next one
inherits, and a failure seen and left uncaptured degrades that baseline for every session
after it.

When a failure surfaces, three responses are on the table, and each failure gets one of them.

1. **Fix it.** When the failure is in scope, or cheap enough that triage would cost more than
   repair, fix it inline. When the underlying bug had no coverage, add a regression test.
   The fix is committed apart from the session's main work, so it can be reviewed and
   reverted on its own.
2. **Capture it.** When it is out of scope (a different subsystem, or a decision this session
   is not placed to make), file a tracked work item with the evidence: the failing check and its
   assertion, the actual and expected output pasted from the runner, the commit where it was
   first seen, and the best hypothesis the history of the relevant files supports. The work
   item is the paper trail; without it the failure is invisible to the next session.
3. **Surface it.** When neither fits (the check itself looks wrong, the project is mid-pivot,
   or the failure hints at something deeper), stop and escalate to the operator. A session
   does not proceed past a failure it neither understands nor documented.

The forbidden fourth response is the one this rule exists to remove: noting the failure in
passing ("there's a pre-existing failure in X") and moving on having done none of the three.
That is how a baseline rots.

The compliance condition for a session: at its close, every failure it met has a fix commit,
a tracked work item or an escalation on record. An agent that reports "tests pass except for
some unrelated failures", without saying what it did about each one, has broken the rule, and
the supervising session runs it again with the rule cited.

### Evidence over confidence

Ownership governs the failures a session sees; its mirror governs the successes it claims.
No "done" or "passing" claim is made without fresh evidence at the moment of the claim: run
the check, read the output, then claim. A green remembered from earlier in the session, a
confident "that should work", a subagent's report of success: none of these is evidence.
Each is an assertion about a build state nobody just observed, and the gap between
confidence and evidence is where a regression hides.

The two halves are one posture, an honest relationship to the build's actual state. One
forbids ignoring red that was seen; the other forbids asserting green that was not. Both
fail the same way, by putting a belief about the build in place of what it was just watched
doing. The discipline closes that gap at the moment of the claim.

The posture binds at two points elsewhere in the method. When work is delegated, a
subagent's green report is a claim the lead re-verifies before accepting it, the
post-completion validation gate in the
[multi-agent coordination chapter](./multi-agent-coordination.md). Where the harness allows
it, the claim is gated mechanically: a stop-hook loop re-runs the checks and refuses to let a
turn end on an unproven "done", the run-until-verifiable loop in the
[harness chapter](./claude-code-harness.md).

### Why it holds

Ownership transfers to whoever sees a failure, not to whoever caused it, because causation is
often unknowable and always backward-looking, while the next session's experience is concrete.
Tying the obligation to observation makes it actionable by the one party certain to be
present, the one looking at the red now. Gates and floors catch new breakage; transitive
ownership keeps inherited breakage from becoming background noise that trains everyone to
ignore red. The opening baseline exists to force the observation early, so the choice is made
deliberately at the start rather than discovered at the close.

## The gate

Nothing lands through the land path until a fixed, ordered set of checks passes. The same
checks run when a session opens and before it closes, so a failure is seen early; in between,
commits are as frequent as the work needs. The gate is where the standing invariants are
enforced on every land through the land path, and its strength is that it is non-optional
and uniform: the same checks, in the same order, on every land.

A representative triad, cheapest first so the fastest feedback comes first:

| Check | What it defends | Why this order |
|---|---|---|
| **Lint** (the project's linter) | style, common-bug patterns, the layer boundaries below | fastest; fix these first |
| **Type check** (the project's type checker) | interface contracts, null-safety, signature drift | slower than lint, faster than tests |
| **Tests** (the project's test runner) | behavioural correctness, the coverage floors below | slowest; run last |

The cheapest check runs first because a lint error is often the cause of a later type error,
and fixing it first avoids chasing a phantom.

### Strict by default, disabled by exception

The type checker and the linter run in their strictest mode: full strict-type flags and
type-aware lint rules, not syntax checks alone. Loose settings let whole categories of bug
commit cleanly. A suppression (an inline disable directive) is permitted only for a genuine
false positive or an irreducible test-mock case, always with a comment stating why, and never
file-wide. A suppression without a reason is itself a violation the reviewer rejects. The
structural rules are the ones no suppression may dodge: a layer-boundary violation is fixed
by restructuring, not silenced.

### Two ways a rule believed enforced is not

Both end with a project describing a gate that no longer fires, and neither shows a symptom:
a rule that has gone inert reports nothing, which looks the same as a rule finding nothing.

- **A stale suppression arms the next violation.** A disable directive whose underlying
  problem was fixed does not become harmless; it suppresses whatever lands at that site next.
  Linters can report unused directives, but the common default is a warning with a zero exit
  code, so a project that believes it enforces this does not. The setting goes to error
  explicitly, and when it fires the directive is deleted rather than the option relaxed. This
  class recurred after a full cleanup pass, because the cleanup removed the instances while
  the default let the next ones accumulate.
- **Tightening the compiler can disarm the lint rule covering the same ground.** When a
  compiler flag promotes a pattern to a type error, a lint rule written to catch that pattern
  may detect the flag and go inert across the whole project. That is correct behaviour on the
  linter's part, and it turns a gated obligation into a human one with nothing in the diff to
  show for it. It happened with a strict optional-property flag. The flag made "present but
  undefined" illegal, which was the point, but the one-token widening that defeats it,
  declaring the property optional-or-undefined, was what the now-inert rule existed to flag,
  so the widening became review-only. The fix is at the call site (a conditional spread,
  omitting the key, or destructuring it away), and not all of those fixes are semantically
  neutral: dropping a key can re-inherit a default. Both the type checker and the linter are
  blind to that difference, which puts it back on a human a second time.

The general rule: after tightening any gate, verify that the adjacent gates still fire. Add a
known-positive probe, a deliberately bad line the rule must reject, and keep it, so the rule's
silence is evidence rather than an assumption. Reverting the fix and watching the probe fail
is the stronger form, which [measurement discipline](measurement-discipline.md) sets out.

### Landing a new strict rule on a dirty codebase

Turning a rule to its strictest setting is easy on a clean tree and infeasible on a dirty
one. A new rule pointed at existing code typically lights up hundreds of old violations, and
one big refactor to clear them is the unreviewable mega-change the gate exists to prevent. The
move that adopts strictness without a flag day is a warn-to-error ratchet, the lint cousin of
the coverage ratchet below.

1. **Land the rule as a non-blocking `warn`.** The tooling merges at once with no refactor
   attached, and the warn channel makes the latent debt visible and countable without
   reddening the build. A rule with a small, all-genuine violation count, often a correctness
   or security rule, can go straight to `error`; landing it as `warn` teaches people to
   ignore the warn channel. The exception is a rule whose first hits are mostly false
   positives: it goes through `warn` for a triage pass, then flips to `error` once each hit
   has a disposition. Otherwise the warn stage is for the high-count complexity and
   duplication rules.
2. **Burn the warn set down to zero.** This is a coverage-add sweep in the backlog sense: its
   cost is the area's latent debt, so it is enumerated when the work is groomed and split from
   any point fix (see the companion backlog chapter).
3. **Flip the rule `warn → error`, gated at zero.** Once a rule is zero across the codebase
   it becomes a blocking error, so its count can stay flat or shrink and no more: a new
   violation fails at the source. A rule gated across the whole codebase cannot flip until
   it is zero everywhere; a partial cleanup leaves it stuck at `warn` and the debt able to
   grow back.

A genuine false positive found after a flip is disabled inline at that one site, with a
stated reason. The rule is never relaxed back to `warn` across the codebase, which would
reopen the ratchet.

A cached linter run right after a change to the rule configuration can report a near-empty
result instead of the true count, because the stale cache cuts the run short. When measuring
violation counts or verifying a `warn → error` flip, the cache is cleared or the run is
uncached; a cached number under-reports the debt and mis-sizes the sweep.

### Two layers, and the one a bypass does not reach

The gate works as two layers, so that neither a forgetful contributor nor a misconfigured
local hook can land unchecked code through the land path. A session that pushes the trunk
directly goes around the land, the gap the second layer's entry below states.

- **A local pre-commit or pre-push hook** gives fast feedback and blocks the obvious case.
  Hooks are fragile: an editor can unset one, it can lose its exec bit, or it can be bypassed
  on purpose. So a hook is necessary and not sufficient. Automated lifecycle commits may carry
  an explicit, auditable bypass for this layer, so tooling is not blocked by an interactive
  check.
- **The second layer** is the one a local bypass does not reach: a server-side run of the same
  checks, or the land step itself, which runs the checks the trunk declares on the exact
  commit it lands. It never honours the local bypass. Either form is a mechanism against a
  careless agent. A session whose credential can push the trunk directly can still go around
  the land, a gap [promises versus mechanisms](../principles/promises-and-mechanisms.md)
  states openly.

When the work is editing the gate's own checks, and that editing is itself substantial, a
batch of small, same-layer fixes may run the gate once for the batch rather than once per fix,
but only when the changes are mechanical, within one or two layers, and touch no shared
contract. Feature work and any change to a shared type get no batch exemption.

### What the fast checks leave out

The triad is the fast part of the gate. Heavy end-to-end tests (browser-driven, slow, flaky
under parallel contention) are deliberately kept out of the commit loop: they run apart from
it, in a slower run where a project has one, often as a subset, and on demand. That keeps the
loop fast, and it opens a blind spot. A change that alters UI selectors, navigation flow or
render order can pass lint, types and unit tests while reddening the full end-to-end suite, and
because nothing in the commit loop runs that suite, the regression reaches the trunk and
resurfaces later as an undated "pre-existing red".

The mitigation is a gate at the merge rather than a habit. The end-to-end suite is fused into
the step that merges a branch to the trunk, so the merge itself runs it, against the
production-shaped build, and refuses on failure. The merge is the right place for two reasons:
the commit-loop checks have to stay fast, so the suite stays out of the commit loop; and a run
after the merge comes too late to block a merge that already happened, so the branch going in
is the last moment the regression can be stopped. Changes that touch no UI (docs, config) skip
the suite, so it costs nothing where it would find nothing, and the production-release boundary
is gated the same way. An earlier version of this was a habit, "remember to run the affected
specs before merging", and that is how a UI regression reached the trunk.

A sharper form of the same trap is a dev server diverging from the production bundle.
End-to-end specs run against a dev server behave differently from the same specs run against
a production-shaped bundle, because build-time flag elimination differs between the two. A
test-only affordance gated on a dev-only build flag renders under the dev server, so the spec
passes locally, and is stripped from the production bundle, so the same spec times out against
that bundle. Two consequences follow. An
affordance end-to-end tests reach is gated on the same condition the test harness runs
under: the dev flag or a dedicated test-hooks flag (`dev-flag || test-hooks-flag`), not a
bare dev-only flag; the test-hooks flag is the one the production-shaped bundle sets, so it is
added beside the dev flag, not in place of it. And a local dev-server run cannot catch this
class of failure: the production-bundle path is the one that exercises it, so it runs before
a change to a test-reachable affordance merges.

### Measure the gate before changing it

A gate's false-block and bypass rates are measured before the gate is changed. In the system
this chapter draws on, a run of six gate fixes once shipped with neither rate measured. The
measurement is a promise the author of the change keeps, as
[promises versus mechanisms](../principles/promises-and-mechanisms.md) grades it.

### Why it holds

The gate is the one place every land through the land path passes, so an invariant enforced
there is enforced on every such land, whoever wrote it and however much pressure they were
under. Ordering the checks by cost gives the fastest feedback first. The second layer exists because the first can be
skipped, and the merge-time suite exists because a check after the merge arrives too late.

### What it gives up

A gate that refuses can wedge the trunk, as
[the gate is the product](../principles/gate-is-the-product.md) describes.

### When it does not apply

Where the human reviews every merge and is the gate, the checks support that reader rather than
carry the weight alone, the case [the gate is the product](../principles/gate-is-the-product.md)
names.

## The second-platform test

A project that runs on more than one platform declares checks that cover each one as far as a
single host can, such as compiling and static analysis for every target. Tests that need the
platform itself run there before each land: the tests of the parts the change touches run on
the second platform at the branch head, and are compared with the trunk's last run there. A
test that passed on the trunk and fails on the branch stops the land. One that disappears or
is newly skipped stops it too, unless it is named with a reason. When the second platform
cannot answer, the human decides whether to land without it, and the land message records the
answer. Nothing in the land reads this comparison, so it is a promise the lead keeps.

### Why it holds

Compiling and static analysis for every target can run on one host, so they belong among the
declared checks. A test that needs the platform's own behaviour does not run there, so a break
that only the second platform's own tests would show passes every check the first host runs.
Comparing with the trunk's last run there separates a test the branch broke from one that was
already failing, which transitive ownership handles.

### What it gives up

Each land waits on a second host, which may be offline. A comparison limited to the parts a
change touches can miss a break the change causes elsewhere.

### When it does not apply

A project that targets one platform, or a change that touches no code the second platform
runs, has nothing to compare.

## Layered import boundaries

Dependencies flow in one direction, and a layer never reaches upward or sideways. A project
picks a small number of layers with a strict order (a common shape is
`UI → application → domain ← content`, with persistence depending on the domain alone) and
forbids every import that runs against the arrows. Each layer then stays testable and
replaceable on its own: the domain core has no dependencies and runs in isolation, the UI
swaps without touching domain logic, and content loads without booting the app.

The boundary is enforced as a blocking lint error, through an import-boundary lint rule that
is part of the gate, and not as a review convention. A commit across the boundary fails.

When an import across a boundary looks necessary, the import is the symptom, and the cause is
a missing abstraction at the correct layer. The fix has a fixed shape:

1. Identify what is missing, usually a method on a lower-layer service or a shared type.
2. Add that abstraction at the layer allowed to provide it.
3. Import the abstraction, not the implementation.

A worked instance: a UI component needs catalogue data that lives in the content layer, which
the UI may not import. The wrong fix imports the content file directly. The right fix adds a
typed accessor to the application-layer service that already loads that content, calls it at
the composition root, and passes the result down as data. The UI receives typed values, and
the boundary holds. The same move resolves "domain needs content": content data flows into
domain functions as plain arguments the application layer passes, because the domain imports
nothing.

### Why it holds

An upward or sideways import creates coupling that compounds. Once one exists the next is
easier to justify, until the layers are a ball of mud. A lint error stops the first one, where
a review convention relies on someone noticing it.

## Every other dependency is an admission

The standard library is the default, and every other dependency is an admission: one reviewed
change that moves the manifest, the lockfile, the vendored copy and an allowlist together. In
the implementation this chapter draws on, as of December 2026, a check step every land runs
checks that the four move together, a mechanism as
[promises versus mechanisms](../principles/promises-and-mechanisms.md) grades it; the review of
an admission is a promise the land review keeps. How the vendored code itself is treated is in
[the threat model](../principles/careless-agent-threat-model.md).

## Coverage floors as regression floors

Coverage floors are a choice a project makes where its stack has a coverage tool; what one
implementation does here is in [`implementations.md`](../implementations.md). Where a project
keeps them, test coverage is enforced as a floor per area that the gate fails below, set
deliberately below current levels. A floor set at the current number turns every percent of
noise into a red build and trains people to game it. A floor set a few points under current
absorbs measurement noise and still catches a real regression, a meaningful drop in covered
code. The floor is a ratchet against backsliding, not an aspiration to chase.

Coverage is enforced per area (per layer or module glob), because a single number for the
whole repository lets a well-tested core hide an untested edge. Pure-logic areas, such as a
domain core or persistence, carry the highest floors, because they are cheap to test and
expensive to get wrong. Presentation areas are often better served by end-to-end or
integration tests, and may be left out of the unit-coverage rollup rather than gamed into it.

Two numbers are kept apart.

- **The enforced floor** sits a few points below current and fails the gate. When current
  values clear the next breakpoint comfortably, the floor is raised and the new number
  recorded, so the ratchet tightens and never loosens.
- **The aspirational target** is where the area should end up. It is documented and not
  gated, so it pulls effort without failing builds on the way.

A coverage run that instruments zero tests, because a filter excluded them all, can report a
vacuous green. The gate fails loudly on "ran but measured nothing" rather than passing.

### When a test is owed

Whether or not a project keeps floors, new tests are tied to events, not to a vague "add
coverage" backlog:

- Every new unit of domain logic gets at least one happy-path test and one edge-case test.
- Every change to the shape of persisted data gets a round-trip test (see the migration idea
  below).
- Every bug fix gets a regression test that proves the fix holds. This is the one that
  compounds, because it turns each bug into permanent protection against its own recurrence.

Now and then, or before a major release, a dedicated hardening pass targets the
under-covered complexity that these tests and any floors do not force: the
parameter-combination explosions and state-transition matrices where bugs hide.

### Why it holds

A floor turns "keep the tests up" from a norm into a check. Setting it below current lets it
absorb measurement noise and still catch a real regression, where a floor at the current
number turns noise into a red build and trains people to game it. A ratchet that moves one
way records each gain.

### When it does not apply

A presentation area better served by end-to-end or integration tests may be left out of the
unit rollup, as above.

## A time-threshold test gets a margin or an injected clock

A test that compares a wall-clock time with a threshold gets a margin, or an injected clock it
controls. When such a test is flaky and passes when run alone, the clock is suspected before
the load. Both are promises the test's author keeps, as
[promises versus mechanisms](../principles/promises-and-mechanisms.md) grades them.

## Forward-migrate, never wipe

Every change to the shape of persisted data ships a migration that carries old data forward;
saved data is never wiped to make room for a schema change. Persisted data outlives the code
that wrote it: a returning user loads a record written by a version months old. That old shape
is an input contract, not an inconvenience. A migration step that turns the previous shape
into the new one is appended, the full chain of steps runs on load, and the user keeps
everything.

The procedure for adding a field is fixed: add it to the type, give it a default at the
construction site, append a migration step that backfills it on old data, and write a
round-trip test (old shape in, new shape out). A single version counter records the last
migration applied; on load, every step from that counter forward runs in order. New records
start fully migrated.

### The coverage census, and its blind spot

A migration chain needs its own coverage guarantee: every step is exercised by a round-trip
test. The trap is keeping that guarantee honest. A naive approach, scraping the test source
for calls that reference each step, counts a test that exists and never runs (skipped, or
filtered out) as covered. That is the blind spot a structural gate has to close.

The robust form is coverage the reporter attributes. A test declares at run time which step it
covers, with a stamp set from inside the test body, and a custom reporter aggregates those
stamps across the full suite and fails the build on any step that is neither exercised nor
explicitly grandfathered. Because the stamp is set when the test actually executes, a deleted
or skipped test drops its coverage, which is the failure the gate now catches instead of
masking. Two guard rails: the census is enforced on a full suite run alone (a filtered run
skips it cleanly), and a full run that stamps zero steps fails loudly as a mis-wire rather
than passing vacuously, the same defence as the coverage run that measured nothing.

### The backfill ban

A corollary that catches people: a missing field is never papered over with an inline default
at read time (`field ?? default` inside a service method). When the load path re-reads raw
persisted data, as a periodic reload does, an in-memory default never persists and reappears
as a crash or a `NaN` on the next read. The field is backfilled by a migration, so it is
actually written to storage. The ban holds independently of the migration policy: the
migration is the one correct place to introduce a default for a new field. A read-time `?? 0`
for a genuine map lookup or search fallback is fine; a `?? default` standing in for a new
schema field is the banned case, and a diff-scanning check can catch it.

The wipe is the break-glass of last resort, kept for catastrophic corruption, documented in
place, and never the easy way out of writing a migration.

### Why it holds

Old data is an input the code does not control, so the code has to accept every shape it ever
wrote. A census attributed at run time is the form that leaves a test that never ran uncounted,
and the backfill ban keeps a default from living in memory, where the next reload loses it.

### When it does not apply

Catastrophic corruption is the one case for the wipe, as above.

## No single-tenant assumptions in the data model

The data model and the storage layer are aware of more than one tenant from day one, even
when the product ships for one. Baking a singleton assumption into the data model costs
nothing today and forces a rewrite the day a second tenant arrives. The rule is not "build
multi-tenancy"; it is "don't foreclose it". The tenant is whatever the axis of multiplicity
is: user, account, workspace or organisation.

The constraints are mechanical and checkable:

- **No global "current entity" and no singleton state object.** Every piece of state is
  scoped by an explicit id.
- **Every operation that touches state takes that id as its first parameter**: `getState(id)`,
  never `getState()`.
- **Storage keys are always namespaced by the id**, as a structured key like
  `<namespace>:<id>`, never a bare global key.
- **No cache crosses the id boundary.** Two different ids never share or overwrite each
  other's state; write-through caching on one id for performance is fine as long as it keeps
  read-after-write per id.

### The swap contract

The payoff is a swap contract: one storage interface, with a simple local implementation now,
replaceable later by a networked or shared one without changing the interface or any call
site. The contract is what makes "one tenant now, many later" a swap rather than a rewrite.
Any data-model decision that would break the swap is flagged in place with an explicit
swap-risk marker that names why, so the cost is visible when it is incurred rather than found
at migration time.

What this does not demand: shared state, conflict resolution, real-time sync, or any actual
multi-tenant feature. The whole burden is to bake in no assumption that would force a rewrite
when multiplicity arrives. It is a data-modelling discipline, not a feature.

### Why it holds

This is the cheapest-now, most-expensive-later invariant in the set. An id parameter and a
namespaced key cost a few characters while the model is young; retrofitting them means
touching every operation and every stored key.

## The speculative pass for shared-type changes

Before a plan to widen or weaken a shared type with a high blast radius is committed (making
a non-null field nullable, making an interface field optional, generalising a discriminator),
the real blast radius is measured. The one-line type change is made, the type checker runs,
the errors and the number of distinct files they span are counted, and the change is
reverted. Then the work is scoped.

The measured count drives the decision:

| Blast radius | Action |
|---|---|
| Small (a few errors, a handful of files) | Fix the call sites inline during the session |
| Medium (tens of errors, tens of files) | Fan out to an agent team, one agent per affected area |
| Large (hundreds of errors, many files) | **Decompose**: introduce a narrowing accessor first, migrate consumers through it with no type change, then widen; by then the call sites where a null can occur are the only ones left to handle |

On a large blast radius the wrong move is to widen the type first and fix the call sites one
by one. The right move introduces a require-accessor helper (such as `requireX(state): X`,
which asserts non-null and throws at the one legitimate null site), migrates every consumer to
it with no type change, so the build stays green, and widens the type last. The blast radius
is then the handful of call sites that cannot hold the accessor.

No shared type is widened to be safe, or in case the width is needed later. Every
make-nullable or make-optional change to the shared type module is a blast-radius event. A
type is widened only when a concrete requirement in hand forces it, and only after the
speculative pass has measured the cost. "This might be needed later" is not a concrete
requirement; it is the preamble to an undocumented, unmeasured type change the next session
inherits as background red.

A prep session that introduces the narrowing accessor does not by itself make the downstream
widening cheap. The speculative pass runs again on the downstream branch before its first
substantive commit: prep sessions routinely miss adjacent layers outside their declared scope
(tests, fixtures, harness tooling), and a "prep is done" claim that has not been re-measured
is a plan assumption, not a measurement.

### Why it holds

Estimating a type-widening blast radius by hand under-counts it systematically. The missed
sites sit in the indirect layer: test fixtures that spread the narrowed shape, service methods
that accept a derived sub-shape and see the narrowing collapse through the call graph, and
pure helpers that read several fields off the type. A grep on the field name alone sees none
of them.

## What a project supplies

Every project-specific noun in this chapter, in one place.
[`start/overview.md`](../start/overview.md)'s worked example already supplies the gate for one
stack; the rest, such as the linter and the tracker, can go to the same agent pass its prompt
describes.

| What a project supplies | What it is, and how to choose it |
|---|---|
| The tracker | Wherever captured-failure work items land with their evidence (e.g. the companion backlog system). |
| The baseline check | The opening step that forces early observation of inherited failures (e.g. the session lifecycle's opening baseline). |
| The linter, type checker and test runner | The three gate checks, run cheapest first (e.g. ESLint, `tsc` and a unit runner). |
| The disable directive | The inline suppression syntax: permitted by exception, with a reason, never file-wide. |
| The hook bypass | The auditable signal automated commits set to skip the local layer of the gate, and nothing else. |
| The second layer | A server-side run of the same checks, or a land step that runs the checks the trunk declares on the exact commit. |
| The second platform | Where a project runs on more than one platform: the host its touched tests run on before each land, and where the trunk's last run there is kept. |
| The layer set and ordering | The layers and their one-directional dependency arrows (e.g. `UI → app → domain ← content`, with persistence depending on the domain alone). |
| The import-boundary lint | The lint rule that makes a cross-boundary import a build error (e.g. a restricted-import rule per layer). |
| The coverage tool and floors | Where a project keeps floors: its coverage measurement and the floors per area, set below current, per glob. |
| The migration list and version field | The ordered forward-migration chain and its last-applied counter. |
| The coverage stamp and reporter | The runtime stamp a test sets and the custom reporter that aggregates it: the migration-coverage census that fails on a gap. |
| The backfill check | The guard against read-time defaults standing in for schema fields (e.g. a diff scan for new `?? default` reads). |
| The multiplicity axis and its id | The tenant, user or account id that scopes all state (e.g. `accountId`). |
| The namespace | The namespaced storage-key scheme (e.g. `<prefix>:<id>`). |
| The storage interface | The swappable storage contract held stable across implementations (e.g. the persistence adapter interface). |
| The swap-risk marker | The in-code flag for a decision that would break the storage swap (e.g. a `SWAP-RISK` comment). |
| The shared type module | The shared-type file with a high blast radius, owned by the lead; widening it needs a speculative-pass measurement first. |
| The require-accessor | The non-null assertion helper that lets consumers migrate away from a widened type without touching the type itself. |

Every chapter's decisions, gathered in one place, are in [`adapting.md`](../adapting.md).

## Related

- [The gate is the product](../principles/gate-is-the-product.md): why the gate is the part
  being built, and what it gives up.
- [Promises versus mechanisms](../principles/promises-and-mechanisms.md): the grades this
  chapter uses, and the gap around the land.
- [Session lifecycle](./session-lifecycle.md): when the gate runs.
- [Measurement discipline](measurement-discipline.md): the known-positive probe in its
  stronger form, and the instrument that reports health while it is dead.
- [Debugging discipline](debugging-discipline.md): what a session does with a failure once
  it owns it.
