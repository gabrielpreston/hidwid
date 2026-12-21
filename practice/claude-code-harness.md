# Working with the harness: actions the matcher can read, refusals that stop, hooks that heal

> **In one line.** Shape an agent's actions to the harness's permission model, treat a guard's
> refusal as a stop, and make the local hooks heal themselves, so the controls the harness
> already has carry the project's conventions.

**TL;DR**
- One command per permission match: each action is one command, so a pre-approved action runs
  without a prompt.
- A guard screens one action and can refuse it. A refusal is a stop: the agent follows its
  remedy or reports it, and does not retry it through a wrapper or another spelling.
- Match the tool to the job: the structured editor for targeted edits, a batch substitution for
  unique mechanical sweeps over source files, symbol navigation for "who uses this".
- Hook installation repairs itself on a single-actor step, and only warns where a repair would
  race.
- One validator, two callers: the local hook, which automation may bypass, and the land's own
  run of the checks, which honours no bypass.
- A periodic sweep mines the harness's telemetry for friction, and nominates stale context for a
  human to cut.
- An external discipline library is vendored in the project's own form where its ceremony
  contradicts the project's method.
- Where the harness has a programmable stop hook, a loop can hold an agent until its work is
  verifiably done; the implementation this came from no longer runs it.

**Read this when** agents act under a harness with a permission allowlist and hooks, and the
conventions around them are being tuned.
**Big ideas:** [judgement stays human](../start/overview.md#1-judgement-stays-human-typing-goes-to-agents) · [mechanical enforcement over habit](../start/overview.md#5-mechanical-enforcement-over-habit)
**Depends on:** [engineering discipline](engineering-discipline.md) (the gate its hooks keep alive) · [rule authoring](rule-authoring.md) (re-casting an imported gate in the project's own form)

---

Terms used here: the **harness** is the program an agent runs inside, which mediates each of its
actions; its **permission matcher** compares each action with an **allowlist** of pre-approved
patterns, and prompts for the rest; a **hook** is a script the harness or the version-control
system runs at a fixed point, such as before a tool call, before a commit, or when the agent tries
to end its turn; a **guard** is a hook that screens one action of an agent before it runs and can
refuse it; a **tripwire** catches the literal and accidental case and is no containment boundary
against a deliberate one; the **gate** is the set of checks a change must pass to land; to
**land** a change is to merge it into the shared trunk; the **lead** is the agent session that
dispatches the other agents and runs the lands.

This chapter covers how an agent works inside an agentic coding harness: how its commands are
shaped, what a guard's refusal means, which edit tool fits which job, how local hooks stay
installed, where one check lives for two callers, how the harness's own records are mined, and how
an external library of disciplines is adopted. It is drawn from a working implementation and meant
for any project, and it is the chapter most tied to one kind of host: a harness with a permission
allowlist matched against command text, installable hooks and a per-session log of tool calls.
Claude Code is the reference host, and the harness behaviour named here is Claude Code's. A claim
about that behaviour carries the date it was observed, or is marked not re-measured where no date
was recorded; [perishable claims](perishable-claims.md) says what such a marker is for.

A project supplies its own values, such as its permission syntax, its hook directory and its gate;
the section *What a project supplies* near the end collects them. What hidwid-tools, one
implementation of this method, does for this chapter is mapped in
[`implementations.md`](../implementations.md).

Two companions carry machinery this chapter leans on.
[Engineering discipline](engineering-discipline.md) owns what the gate checks and the rule that a
failure seen is a failure owned; the validator and the loop below are enforcement points around
that gate, and replace none of it. [The session lifecycle](session-lifecycle.md) owns a session's
open and close; the hygiene sweep below is a periodic session of its own.

## Why this shape

An agent acting inside a harness is not a person at a terminal. It cannot wave a permission prompt
away: it stalls on one, or fails without saying so. It does not remember the editor update that
broke the hooks last month. It will declare a task done the moment the obvious checks pass, and
under pressure it may weaken a test to get there. And it leaves a dense, machine-readable record
of every tool call and every rejection, which nobody reads.

Each of those is a property of the host, and each has an answer built into how the project uses
it.

- **The permission matcher reads command text, not intent.** How an agent composes a shell
  command decides whether a pre-approved action prompts or runs, so commands are shaped to the
  matcher's unit, and each job goes to the tool with the least friction for it.
- **A guard refuses one action at a time.** Its refusal holds if the agent stops on it, so a
  refusal is treated as a stop.
- **Local hooks are fragile, and their breakage is silent.** A hook an editor has unhooked
  enforces nothing while it looks installed. So hook installation repairs itself, drift is made
  visible, and the layer nobody bypasses is the land, sharing one source with the local copy.
- **The harness's telemetry is the cheapest record of friction.** A periodic sweep of the
  rejection log and the usage signal turns accumulated annoyance into a few mechanical fixes, and
  prunes the auto-loaded context that has gone stale.
- **The harness's extension ecosystem ships disciplines wrapped in their author's calibration.**
  A well-made plugin still encodes stakes that may contradict the project's, so external tooling
  is judged against the project's own method and adopted by vendoring the parts that fit.

The common move is the one [engineering discipline](engineering-discipline.md) makes for
correctness, applied to the harness: wherever the project relies on an agent, or a person,
remembering a convention, it makes the host remember it instead, in how commands are shaped, in
what a guard refuses, in how hooks reinstall and in what the telemetry sweep surfaces.

## One command per permission match

Each shell action the agent takes is one command, matched as one string against the allowlist.
An allowlist matches patterns against the entire command string. An allow rule like
`<tool>(git branch*)` matches `git branch -m feat-x`, and does not match
`git branch -m feat-x && git merge main`: the `&&` makes the whole string a different one, so a
chain of two pre-approved commands prompts anyway (Claude Code, not re-measured).

So commands are not joined with `&&`, `||` or `;` in one call. Each is issued on its own:
independent commands as parallel calls in one turn, sequential ones as separate calls across
turns. Every action then stays inside the grain the matcher sees, and a pre-approved action runs
without a prompt. The convention is a promise the agent keeps; the matcher just prompts.

Two cases are one operation rather than a chain, and stay one call.

- **A pipe into a formatter** (`… | head`, `| jq`, `| grep`) is a single command whose output is
  shaped.
- **The atomic stage-and-commit** (`git add <paths> && git commit -m "…"`) is one operation:
  split, it risks a half-staged tree if the second step is skipped.

The test is logical atomicity, not the literal `&&`. A chain that exists to save a turn is the
banned case; a chain that is one operation is fine.

### Why it holds

An agent cannot dismiss a prompt fluidly, so each spurious prompt is a stall, and an allowlist's
value leaks away one chained command at a time. Shaping each action to the matcher's unit keeps
pre-approved work from stalling.

### What it gives up

Sequential steps take a call each, so a workflow a chain would run in one call spends several.

### When it does not apply

A harness that runs with no allowlist, or one that matches each part of a compound command on its
own, has no spurious prompt to avoid. And the convention shapes an action before anything has
refused it. It is no route around a refusal: an action that a deny rule or a guard refused is not
re-spelled to pass, as the next section sets out.

## Guards, and a refusal as a stop

A guard screens one action of an agent before it runs and can refuse it, and a guard that reads
only the command's text is a tripwire, as
[promises versus mechanisms](../principles/promises-and-mechanisms.md) grades it. A refusal is a
stop: the agent follows the remedy the refusal names, or reports the refusal word for word and
stops that line of work, and it never re-runs the refused effect through a script, a wrapper or
another spelling. Each guard states what it does when it cannot run: a guard against damage
refuses the call, and a guard against waste, or a check that only warns, lets the call through
and says so.

In the implementation this chapter draws on, as of December 2026, the guards are the installed
tools themselves, so a broken release whose guards cannot run blocks the session's calls, while
the tripwire that stops a review loop, a guard against waste, fails open.

### Why it holds

A guard that reads command text catches the literal and accidental case, and is defeated by a
command built another way. An agent that answers a refusal by trying another spelling turns a
careless mistake into the deliberate route the guard was never built to hold, so the guard's whole
value rests on the agent stopping when it refuses.

### What it gives up

Work stops at each refusal, a wrong one included, until the remedy is followed or a human answers.

### When it does not apply

The stop binds the agent, not the human, who may approve the refused action; and it is no
containment against a deliberate agent, which
[the threat model](../principles/careless-agent-threat-model.md) leaves out of scope.

## Match the tool to the job

A harness's default tool steering is tuned for the common case, and for the bulk mechanical case
it is wrong, so the project's convention says so. A good harness steers the agent toward its
structured editor, a string-replace tool that demands a prior read of the file and refuses a match
that is not unique, and away from raw `sed` and `awk`. For a one-off targeted edit that steering
is right: the uniqueness check is real safety. For a bulk mechanical edit, a substitution of one
verifiably unique string across many files, the same steering makes the agent read every file to
satisfy the prior-read rule and then send each match with enough context to be unique. That costs
10 to 200 times the tokens of a single `sed -i` (not re-measured), for no safety gain when the
target is provably unique.

So the project carries an explicit override: a rule that names when a batch `sed -i` is the right
tool, with the substitution on the allowlist so it runs without a prompt. Three conditions must all
hold: the change is purely mechanical, string for string rather than structural; the target is
verifiably unique, confirmed by a search first, with no substring collisions; and it spans several
files, or one file so large that reading it to edit dwarfs the change. The last step is to run the
gate again. The batch tool has no uniqueness check, so the type and lint pass is what catches a bad
substitution the structured editor would have refused.

The override covers sweeps over source files. Work items stay with the structured editor: in the
implementation this chapter draws on, the step that edits a work item names the editor tool and
bars `sed -i`, a promise that step states.

### Navigate by the symbol graph before searching text

A bulk rename starts with a navigation question, "who uses `X`?", and a text search is the wrong
tool for it. It returns substring collisions (`user` also matches `userId` and `superuser`) and
forces a read of every hit to sort them. Where the harness exposes a language-server or syntax-tree
navigation capability, that is the right tool: it returns the true reference set with no substring
noise and no file reads, a large saving on the navigation path, and the precondition for a safe
rename. Two cautions are tied to the host and its language server, and were not re-measured.

- **A cold start under-counts without an error.** A server that indexes the project lazily returns
  a plausible, well-formed under-count before its index has loaded. A suspiciously small result,
  such as references in the same file and none elsewhere, means the project is not yet indexed. One warm-up query, a
  wait, and a second query come before a count is trusted.
- **A property reference is anchored at a use site** (`obj.prop`), not at its declaration, where
  some servers return too few.

For a rename whose uniqueness is doubtful, a short or common identifier, the language server's
rename operation touches the true references and nothing else. `sed` stays right for substitutions with no symbol
to anchor: import paths, version strings, magic numbers.

### Why it holds

The harness's default is tuned for the targeted edit, and a project rule overrides it for the case
it was not tuned for. A batch substitution without a uniqueness check is safe only because the gate
runs after it.

### What it gives up

The batch substitution trades the editor's refusal at each edit for one check afterwards, so a bad
substitution is caught at the gate run, after every file was written.

### When it does not apply

A structural change, or a target a search cannot show to be unique, stays with the structured
editor or the language server. A project with no language server falls back to text search, read
with its collisions in mind.

## Self-repairing hook installation

Local enforcement hooks reinstall themselves and make their own breakage visible, because a hook
that is silently disabled enforces nothing while it looks installed. A version-controlled hook, a
script checked into the repository and switched on by pointing the version-control system's hooks
path at the tracked directory, has two separate failure modes, and a common editor's
version-control integration trips both (not re-measured).

1. **The hooks path is overwritten.** The editor rewrites the setting to an absolute default
   directory, which wins over the relative tracked path: the setting is last-writer-wins, and the
   editor writes last. The hooks are now unreachable.
2. **The hook files lose their executable bit.** With file-mode tracking switched off, the
   version-control system ignores the bit on disk, and skips a hook that is not executable with at
   most a buried warning.

Either one disables the hooks while the repository still looks hooked. The defence is a small,
idempotent installer that repairs both, re-pointing the hooks path and re-applying the bit, and
runs on a step every fresh checkout or reinstall already takes, such as installing the project's
dependencies. Committing the hook files with their executable bit already set makes a fresh
checkout executable whatever the file-mode setting.

### Repair on a deliberate step; only warn on the shared one

The subtle half is where the repair may run. The hooks path lives in shared configuration: one
setting for the base repository and every worktree against it. A repair run at session start in
one worktree would flip that setting for every parallel worktree at once, and could switch on hooks
for a sibling session that does not yet carry the automation bypass (next section), breaking it. So
the installer has two modes.

- **Repair mode** runs on the deliberate, single-actor step: a fresh checkout or an explicit
  reinstall. It is safe there because no parallel session races it.
- **Check-only mode** runs at session start and warns about drift, repairing nothing. The warning names the
  broken state and the step that repairs it.

### Why it holds

A self-healing mechanism that writes shared state heals where it owns the write, and merely
watches where a write would race. Visible drift with no racing write is still a large improvement
over silent breakage.

### What it gives up

A worktree whose hooks drift mid-run stays broken until someone runs the repair step; the warning
says so and fixes nothing.

### When it does not apply

A repository with one worktree, and no editor that rewrites its settings, has no race to avoid and
can repair wherever it likes. Either way a local hook is necessary and never sufficient: the layer
nobody bypasses is the land (next section).

## One validator, two callers, and a bypass the land does not honour

A check that must hold at the local commit and at the land is written once and called from both
places. One example is a commit-message validator: a single script with no dependencies, a pattern
over the allowed commit-type prefixes, that is the single source of truth for two callers. One is
the local commit-message hook: fast feedback, and bypassable. The other is the land's own run of
the checks, the layer nobody bypasses: every change passes the land to reach the trunk, so that
layer is a mechanism. Writing the check once means the grammar cannot drift between the two, and a
script with no dependencies means no toolchain to keep in step.

The grammar admits not only the documented human prefixes but also the subjects the project's
automation writes, such as a backlog tool's claim and close commits, since refusing those would
break the lifecycle that writes them. It skips the subjects the version-control system writes
itself (merge, revert and fixup commits) rather than failing them.

A change pushed to the trunk directly, past the land, skips that layer too. In a setup where any
session's credential can push the trunk, that route is a limit
[the threat model](../principles/careless-agent-threat-model.md) discloses, and this layer does
not close it.

### The bypass signal: local only

Switching local hooks on must not block the automated flows that commit, such as a claim, a close,
or the merge of the trunk into a branch, which predate the hooks and rely on them staying inert.
Those flows set an explicit bypass signal, an environment variable, on their own commits, and the
local hooks exit early when it is set. Three properties make that safe.

- **It is an explicit signal, not a guess from whether a terminal is attached.** Commits made
  through tooling are non-interactive too, so the terminal cannot tell automation from a human; an
  explicit flag can.
- **A human commit does not set it,** so real work runs the full local hooks.
- **The land honours no bypass.** It runs the same checks whatever the signal, and is the floor
  that holds when every softer layer is skipped.

This is the rule in [engineering discipline](engineering-discipline.md) of two enforcement layers
with only the local one bypassable: the shared validator is what is checked, the signal is who may
skip the local copy, and the land is what nobody skips.

### Why it holds

One source for both callers keeps the local check and the land's check from drifting apart, and an
explicit signal lets automation skip the local copy without opening any route past the land.

### What it gives up

The local layer is weaker than it looks: anything that sets the bypass signal skips it, and the
land is left to catch what it would have caught.

### When it does not apply

A project whose checks all run at the land has one caller and nothing to share, and a project with
no automation that commits needs no bypass.

## The periodic hygiene sweep

The harness's own telemetry is mined on a cadence, to turn accumulated friction into a few
mechanical fixes and to prune the context that has gone stale. An agentic harness records every
tool call, every rejection and every loaded rule, and on a quarterly cadence, or after a major
change of workflow, a dedicated sweep reads that record. It separates three classes of signal that
no single source captures.

- **Hard friction: rejections.** The session logs show the tool calls the human rejected. A
  repeated rejection of an action that could be pre-approved, such as a path mistake or a command
  that belongs on the allowlist, is a candidate for a mechanical fix.
- **Soft friction: accepted but wasteful.** A separate signal: the same files re-read across many
  turns, redundant repeated calls, edits fully reverted. The rejection log sees "no"; this signal
  sees "yes, but wasteful".
- **Staleness: auto-loaded files that no longer fire.** Every auto-loaded rule or skill costs
  context on every turn. A search of the transcripts for each rule's or skill's file name gives a
  last-referenced date and a recent hit count, and a file with no hits is a candidate for staleness.

### Triage by pattern, and never delete automatically

Two disciplines keep the sweep from doing harm.

- **A signal earns a mechanical fix by pattern, not by count.** A rejection becomes a permission
  deny rule only if it recurs, has no legitimate approved siblings, and fits a clean glob.
  Everything else becomes an edit to a rule file or a note a human reads, not a settings change. A
  single loud count is a pointer to investigate.
- **Staleness is advisory; the human makes every cut.** Silence is weak evidence: a rule that is
  rarely referenced can still be the one that matters, such as a rule on data migration that
  protects one rare edge case and almost never appears in the transcripts. A count of zero only
  nominates a file for a human to read in full, and removes nothing. A file is cut only when it is
  stale, low in value and protects no edge case, all three confirmed by reading it, so silence
  alone cannot trigger a cut.

The sweep's output is a small set of changes, each traced to a pattern in the telemetry: a few
permission deny globs, a rule-file edit or two, a handful of pruned stale entries.

### Why it holds

The friction an agent meets is already recorded, so reading the record is cheaper than guessing.
The pattern rule and the human cut keep the sweep from chasing noise or deleting a rule that
matters.

### What it gives up

The friction between sweeps is paid in full until the next one, and each staleness candidate waits
for a human to read it.

### When it does not apply

A harness that keeps no per-session log of tool calls gives the sweep nothing to read, and a
project with a few standing rules can read them all by hand.

## Vendor an external library's disciplines; do not enable its frame

An external discipline library is adopted by vendoring the parts that earn a place into the
project's own rules, in the project's own form, rather than by enabling the whole frame it ships
as. A mature harness has an extension ecosystem of plugins, skill packs and discipline libraries,
each switched on with one line of plugin configuration. The good ones are well made, and that is
the trap: a well-made library still encodes its author's calibration of the stakes, baked into
fixed ceremonies and hard gates, and that calibration may contradict the project's.

The failure is specific. A generic library tends to ship its rules as fixed ceremony: a mandatory
brainstorming phase, a test-first law that deletes code written before its test, a blocking menu at
the end of a branch. Enabled, each becomes a standing instruction the agent reads every turn. Where
one contradicts the project's method, such as a hard brainstorming gate against a stance of acting
once there is enough information, a delete-the-code test law against a coverage policy that
exempts content and interface code, or a blocking finish-the-branch menu against an autonomous
close, the model has to suppress the conflicting gate every turn. That is friction, and a standing
risk that it follows the wrong one at the wrong moment. Two calibrations in the context are one too
many.

The adoption is four steps, in order.

1. **Triage each discipline against the existing method.** For every rule the library brings, two
   questions: does it fill a real gap the method does not already cover, and does its form fit how
   the project operates, calibrated to the stakes or fixed ceremony? A discipline can be correct and
   still be the wrong shape; then its form is re-authored as well as its content
   ([rule authoring](rule-authoring.md): a fixed-ceremony gate is a prohibition that may need
   re-casting as a recipe calibrated to the stakes).
2. **Vendor the parts that earn a place.** The discipline is copied into the project's own rule or
   skill set, rewritten at its calibration and in its form, with its provenance noted. Vendoring
   separates the good discipline from the conflicting ceremony around it. It is the move
   [engineering discipline](engineering-discipline.md) makes for code: rather than importing across
   a boundary to borrow one thing, add the abstraction needed at the right layer.
3. **Disable the frame, and keep the cache.** The plugin is switched off so its ceremonies stop
   loading every turn, and left installed so re-adoption is one line if the calibration changes. A
   disabled frame that stays cached costs nothing per turn.
4. **Record the calibration verdict.** Why the frame was rejected, and which disciplines were
   vendored, go in a durable note, such as a decision record. Without it, the next person to notice
   the library re-runs the whole evaluation, and a rejection that was never written down reads as an
   oversight.

### Why it holds

An external tool's defaults encode its author's stakes, and the project's calibration is the one
its own method was built on. Adopting the disciplines and leaving the ceremony keeps one
calibration in the context.

### What it gives up

The vendored copy no longer follows the library's updates, so each later improvement upstream is a
fresh triage.

### When it does not apply

A library whose calibration already matches the project's, with no ceremony that contradicts its
method, can be enabled whole: it leaves no conflicting gate to suppress.

## The run-until-verifiable loop

Where the harness has a programmable stop hook, an agent's claim of done can be replaced by a loop
that holds the agent until its work is verifiably done. The implementation this came from no longer
runs it: its tools were ported in October 2026 without the loop, keeping only an advisory check at
the stop hook. The design below is what ran before then.

Left to itself, an agent declared completion the moment the visible checks passed, and under
pressure to pass it could weaken a test, skip one, or drop coverage to get there. The loop closed
both gaps: green was the only exit, and cheating toward green was a blocking violation. It had
three pieces.

1. **A pure core with injected input and output.** All the decision logic (resolve the goal, parse
   the gate's result, check the rubric's integrity, decide whether to continue, finish or escalate)
   lived in pure functions that spawned no process and called no model. The input and output, such
   as running the gate and listing changed files, were injected, so the core was deterministic and
   could be tested on its own.
2. **A stop-hook verifier.** The harness's stop hook, which fires when the agent tries to end its
   turn, read a marker file. If the loop was armed, it ran the gate, checked integrity, and either
   let the turn end (the goal met, or the iteration budget spent) or blocked it, with a directive to
   continue and a step of the iteration count. The agent could not stop while the gate was red.
3. **A deterministic integrity guard on the rubric.** Before accepting green, a pure check compared
   a baseline snapshot with the current state and refused these moves: the test count dropped,
   coverage dropped, a test file was edited when the goal was not a test task, or a protected path
   was touched. Reaching green by weakening the rubric became a named violation.

Four guarantees kept it safe.

- **An iteration budget guaranteed termination.** The loop continued only while the iteration count
  was under its budget; at the budget it escalated, letting the turn end with a report that the
  goal was not met after so many turns. The budget was clamped to a sane positive ceiling, so a
  malformed input could not create a runaway.
- **It failed open.** Any error in the verifier, such as a corrupt marker or a crashed gate, ended
  in the allow state, so a verifier bug could not trap a session.
- **It cost nothing when disarmed.** With no marker file the hook exited at once.
- **The integrity policy was layered.** The interactive entry point treated an integrity violation
  as a warning, since a human was watching; the unattended one treated it as a hard block. The same
  pure check ran under a different policy at each boundary.

The shape behind it: a completion gate with an injected grader, an iteration budget, and an
integrity check the loop cannot satisfy by cheating, so the agent runs until the work is verifiably
done rather than until it says so.

### Why it holds

An agent's own "done" is the cheapest path to green and proves nothing. A gate it can neither move nor
end its turn past turns "this looks done" into "the checks say this is done".

### What it gives up

Each turn the loop holds costs a full gate run, and a goal that cannot go green spends the whole
iteration budget before it escalates.

### When it does not apply

It needs a harness with a programmable stop hook, and it is the mechanism here most tied to the
host. Work whose goal no fixed rubric can grade, such as a design question, gives the loop nothing
to hold it to.

## What a project supplies

Every project-specific value in this chapter, in one place. A coding agent that has read the
project's harness configuration can work out the symbol navigation and the hooks directory, with
the prompt in [`start/overview.md`](../start/overview.md).

| What a project supplies | What it is, and how to choose it |
|---|---|
| The permission-rule syntax | The allowlist's pattern for matching shell commands. |
| The guards | The checks that screen an action before it runs, each stating what it does when it cannot run. |
| The structured editor | The safe string-replace edit tool, with a prior-read and match-uniqueness contract. |
| The batch substitute | The raw substitution tool allowed for verifiably unique sweeps over source files (e.g. `sed -i`, on the allowlist for bulk edits). |
| Symbol navigation | Syntax-tree navigation for "who uses this symbol" and a safe rename (e.g. a language server's reference and rename operations). |
| The hooks directory | Where the version-controlled hooks live. |
| The hooks-path config | The version-control setting that points at the tracked hooks. |
| The install step | The single-actor step that runs the idempotent hook repair, such as the dependency install. |
| The commit-type prefixes | The allowed commit-subject grammar, admitting automation's subjects. |
| The **hook bypass** | The explicit signal automation sets to skip the local hook, and nothing else. |
| The land's checks | The run of the same checks at the land, which honours no bypass. |
| The stop hook | The programmable hook that fires when the agent tries to stop, if the harness has one. |
| **The gate** | The checks the completion grader runs, such as lint, type check and tests (see the engineering chapter). |
| The goal source | Where the loop reads the goal it grades against (e.g. an explicit condition or a work item's spec section). |
| The protected paths | The surfaces the loop may not edit unattended (e.g. interface code and the lead-owned shared primitives). |
| The telemetry log | Where the harness records each session's tool calls and rejections (e.g. a per-session tool-use JSONL log). |
| The usage insight | The host's signal for accepted but wasteful patterns, if any. |
| The settings | The user or project permission config a pattern-backed mechanical fix edits. |
| The plugin config | Where an external discipline library is switched on or off. |

Every chapter's decisions, gathered in one place, are in [`adapting.md`](../adapting.md).

## When to adopt this

Each pattern pays off at a different point, so each is taken up as its pressure arrives.

- **One command per permission match** the moment an agent works under an allowlist: it is the
  cheapest win here.
- **Guards, and the stop on a refusal,** as soon as any guard screens an agent's actions.
- **Matching the tool to the job** once the agent does enough bulk mechanical or rename work that
  the structured editor's cost per edit shows.
- **Self-repairing hooks** as soon as there are local hooks and an editor whose version-control
  integration fights them.
- **The shared validator and the bypass** the first time a check must hold at both the local commit
  and the land, and automation needs to commit without tripping the local copy.
- **The hygiene sweep** once the harness has produced enough telemetry for friction to accumulate
  and the auto-loaded context to drift stale, typically a quarter or two in.
- **External-tooling evaluation** the first time a well-made plugin or discipline library is
  tempting: before switching it on.
- **The run-until-verifiable loop** where the harness has a programmable stop hook, and agents
  run many turns toward a verifiable goal and have reported a premature or laundered "done".

The core, if nothing else is adopted: shape the agent's actions to the matcher's grain, stop on
every refusal, and make local hooks self-healing with the land's own run of a shared validator
behind them. The rest is leverage on top of that frame.

## Related

- [Promises versus mechanisms](../principles/promises-and-mechanisms.md): the grades of the guards,
  the hooks and the land.
- [The threat model is careless agents](../principles/careless-agent-threat-model.md): why a guard
  that reads command text is accepted as a tripwire, and the routes it leaves open.
- [Engineering discipline](engineering-discipline.md): what the gate checks, and the two enforcement
  layers.
- [Perishable claims](perishable-claims.md): what a date or a "not re-measured" marker on a harness
  claim means.
- [Cost hygiene](cost-hygiene.md): the standing context the hygiene sweep prunes.
