# Cost hygiene: measure every session's spend, budget the standing context

> **In one line.** Make every session leave a cost record attributed to its work, and keep the
> standing context every session re-reads on a budget, so spend is explained and the context tax
> cannot grow unnoticed.

**TL;DR**
- One capture point records every session's cost, tagged with its work item and branch, and every
  exit path routes through it.
- Attribution comes from the most authoritative source still alive when the record is written.
- A value ledger records what the spend produced, with absent, zero and deliberately suppressed as
  three different values, and a way to retract an entry so the ledger cannot drift toward
  "everything ran".
- A flat log is the floor; richer monitoring waits for a measured trigger.
- A ceiling on shared usage, set by the human, sizes how many agents run at once.
- A budget on each always-loaded surface, and a ceiling over all of them, keep the standing context
  from creeping.
- Path-scoped rules load only when a matching file is read: a third mode between resident and read
  on demand.
- A warning at session start, and a shed paired with every add, keep the standing set bounded.
- Mid-session, the prompt cache is kept intact, compaction runs at named points, effort matches the
  work, and bulk output stays out of the lead's context.

**Read this when** spend is unexplained and is to be measured, not guessed.
**Big ideas:** [measured, attributed cost](../start/overview.md#6-measured-attributed-cost)
**Depends on:** [review stances](review-stances.md) (what the value ledger measures, and the self-graded metric it must avoid) · [measurement discipline](measurement-discipline.md) (the denominator rules every ledger rate inherits)

---

Terms used here: a **session** is one person or agent doing one piece of work, from entry to close;
a **work item** is the tracked unit of work a session is attributed to; the **harness** is the
program an agent runs inside; the **standing context** is what the harness reads into every
session at its start (instructions, rule files, a memory index, agent briefs); a surface is
**resident**, or always-loaded, when it is part of that set; the **close ceremony** is the
session's deliberate last steps, which end in the land; the **lead** is the agent session that
dispatches the other agents and runs the lands; the **gate** is the set of checks a change must
pass to land; the **operator** is the one human who owns the project and its design decisions.

This chapter covers two disciplines: making a fleet of agent sessions leave a measured cost
record, and keeping the context every session re-reads on a budget. With both, "what did that work
cost?" and "which work is expensive?" have answers, and the standing context cannot grow without
someone noticing. The chapter is drawn from a working implementation and meant for any project. A
project supplies its own values, such as its cost tool and its hook names; the section *What a
project supplies* near the end collects them. What hidwid-tools, one implementation of this method,
does for this chapter is mapped in [`implementations.md`](../implementations.md).

It is the cost and context companion to [the session lifecycle](session-lifecycle.md). That
chapter owns a session's open and close and names two opt-in modules it does not specify: an
instrumentation module (cost capture at session exit) and a context-discipline concern (budgets,
compaction checkpoints). This chapter is those modules. A project can adopt the lifecycle without
them; this is what it adopts when it wants them.

## Why this shape

An agent harness spends money per session and re-reads its standing context every turn, and both
are invisible by default: a session ends and its spend leaves view; a rule file grows by ten lines
and nobody feels it until every later session is slower. The answer to each has one shape:
instrument the thing, attribute it to the work that caused it, and shed through a structure rather
than through good intentions.

### Cost: the measurement makes the method falsifiable

A team gathers ways of working: "use cheaper models for mechanical work", "fan out only when the
task is parallel", "this kind of ticket is heavy". Each is a cost hypothesis, and without a
measurement per session none can be tested: whether a practice paid off, whether a category of
work is expensive by its nature, whether a change of model mix helped. The cost record turns
assertion into evidence. The design follows from one requirement: every session leaves a record,
attributed to the work it was doing, captured when it is written, because the upstream cost data
ages out and a later re-join would lose the attribution.

### Context: the auto-loaded surface is a tax on every turn

A harness reads its standing context at the start of every session, and that set is paid for on
every turn of every session. Unbounded growth there is the costliest kind of creep, because it is
silent and compounding: each added line is cheap once and costly a million times. So each
auto-loaded surface has a budget, a warning fires when it is over, and every addition is paired
with a shed, so the standing set stays curated.

## One capture point, deduped by session

Cost capture lives in exactly one place, the capture script, and every path by which a session
exits routes through it rather than re-implementing capture. A new exit path then cannot skip
instrumentation without anyone seeing: there is one place to call, and a new path that does not
call it shows in the review of that path. Which exit paths call it in hidwid-tools is in
[`implementations.md`](../implementations.md).

Each caller names itself in the record, so a record shows which path wrote it, and attributes the
work (next section). Dedup is by session id: before appending, the script checks whether the
session is already logged, by a fixed-string match on the log. Whichever caller fires first wins,
and any later one, another path or a re-run, does nothing. That is what makes it safe to wire many
callers without counting twice, and it leaves the set of caller labels open: a new exit path adds
its own caller and label without changing the record's shape.

Not every exit path is equally reliable. A hook on the harness's clean-shutdown event is the
obvious capture point and the wrong one to rely on: any setup where a session can be killed hard
(a remote session archived from another client, a crashed terminal, a process killed for memory)
never emits the clean-shutdown event, so the hook never fires. A deliberate close step runs to
completion before the session is torn down. A project wires both, and relies on the close.

The record carries the detail as well as the headline: the cost and token split for each model
used. That detail is captured when the record is written, though it could in principle be derived
later, because the upstream cost tool rotates old transcripts, and a later re-join by session id
would lose the breakdown for any session whose transcript has aged out. The record's shape carries
a version, so the append-only log stays self-describing as fields are added, and the upstream keys
are renamed into the project's own names, so the record does not depend on the cost tool's format.
The breakdown can hold rows for models of another provider, run in the same session window, so a
consumer does not assume every row is from one.

Capture fails open. It is instrumentation, not a gate: an error anywhere in the capture path exits
successfully and silently, so a failed capture never blocks a session from ending. A missing record
is a tolerable loss; a session that cannot exit because its accountant crashed is not.

### The lifecycle matrix

What keeps the one capture point complete is an audit table: every way a session can start and
end, and for each, whether cost is captured, how it is attributed and by what mechanism. Entry
paths carry no record, since capture happens at exit. A new lifecycle path lands a row in the
matrix and routes through the shared capture point, which is how the audit stays complete. Its
value is that it makes each gap explicit and classifies it as a bug to fix or a gap by design:
aborted work is not attributable to its item, spend by a sub-agent rolls into its parent session's
total, and a hard kill or crash fires no exit path and is a documented limit. Running the audit is
what surfaced the one gap that needed fixing in the implementation this came from: a pause path
that captured nothing until it was wired in. A later gap the matrix shows is filed as its own work
item, so the table stays a standing invariant rather than a one-time pass.

### Why it holds

With one place to capture, the record's completeness is a property of the code, checked when a new
exit path is reviewed, rather than of every exit path's author remembering. Dedup is what lets every
path call it safely.

### What it gives up

The record for a session killed hard is lost, and a session that exits by a path not yet wired
leaves no record until the matrix shows the gap.

### When it does not apply

A project that runs a session or two, with no claim about which work is expensive, has no
hypothesis for the record to test, and the capture point is overhead until it does.

## Attribution from the most authoritative source still alive

The record says which work item the cost belongs to; cost per item is the lever. The trap: the
obvious source of the item's id, such as an active claim or a current-item marker, is often
deleted by the close step before cost capture runs, so a lookup with one source writes an empty
attribution for every closed session, exactly the sessions most worth measuring.

The fix is a chain of sources, most authoritative first.

1. **An explicit hand-off variable**, the session's item id, set by the close ceremony from the
   live claim while it still exists, before the close deletes it. This is the fix for the path the
   project relies on, and it depends on no ref the close may have removed.
2. **The live claim or marker** that points at the current commit. It covers a session that has not
   yet closed, and a shutdown hook that fires before any close.
3. **A fallback to the terminal record**: the closed work item matched by branch in the store of
   closed items. It covers a shutdown after a close, with neither the variable nor the claim in
   scope. The match is read deterministically, such as an exact match on the branch line, with no
   sort by modification time, because a sync step touches sibling files and would poison "newest
   first".

A session that closes nothing correctly leaves the attribution empty.

### Why it holds

The source most likely to be right is the one most likely to be gone by capture time, so the chain
asks the most authoritative source still alive and falls back explicitly, rather than assuming the
obvious source outlives the work.

### What it gives up

The chain is three lookups to keep working rather than one, and the last of them can match the
wrong item if two closed items ever share a branch name.

### When it does not apply

A project whose close step keeps the claim until after capture has its one source alive at capture
time, and needs no chain.

## The value ledger: what the spend produced

A cost record says what a session spent, not what that spend produced. An optional field on each
record, the value signal, says whether the session's review, critic or refuter pass caught
anything: a high-severity issue, noise or minor findings, or nothing.

Two principles govern it.

- **Zero is the signal, not a failure to hide.** A critic pass that catches nothing is recorded as
  zero. The ledger's purpose is to show a sustained zero rate on one type of ceremony, which is the
  prune trigger, not to justify one session's spend after the fact.
- **Aggregate, don't grade.** A single zero does not indict a ceremony. A ceremony whose last N
  sessions all returned zero, across a variety of item types, is a candidate for removal or a
  smaller scope. That judgement belongs to a human reading the ledger, not to an automated
  threshold that fires per session.

A session that runs no critic pass leaves the field absent rather than inventing a value, so a
query that keeps the records with the field and groups them by ceremony type answers "which
disciplines pay for themselves?"

### Emit when the ceremony ends, not at the close

The field is captured when the pass ends, as a marker in the session's own output that a hook
persists, never reconstructed during the close. Anything reconstructed at the close is
reconstructed by someone who has already decided the session went well.

The lead emits it, not the reviewer. Fields such as "findings that changed the design" or "did this
flip the verdict" are defined as a disposition taken after the reviewer exits, and the reviewer
cannot know them. A subagent that reports its own impact is the self-graded metric problem
[review stances](review-stances.md) describes, one layer down.

### Three values, because "did not run" and "chose not to run" differ

Absence means the pass did not run. Zero means it ran and caught nothing: the prune signal. A third
value earns its complexity: suppressed, with a reason, meaning the pass was deliberately not run,
and why. It separates a trivial item from a skipped ceremony, which a bare absence cannot, and it
makes disclosure the cheaper path: a recorded suppression quiets the nag about a missing value, and
a silent skip does not. That incentive turns the skip rate from invisible into measured. The reason
is held to a short slug the parser accepts, since a malformed suppression that coerces to absence
recreates the silent cell the value exists to remove.

### A way to retract an entry

An append-only instrument where a field can only be added drifts one way: toward "everything ran".
For an instrument whose job is deciding which ceremonies to prune, that bias points the wrong way,
since it overstates the load it is meant to help cut. So the ledger has an explicit retraction that
resolves to absence, not to zero, and cascades across groups of fields that stand or fall together,
so a partial retraction cannot leave an invalid half-record. It is allowed until the first capture
at the session's end; after that the row is banked and the log is append-only. A retraction of a
retraction is not needed: a spurious retraction reads a ceremony as not run, which is the safe
direction. When an instrument cannot be exact, its error points at "less may have been done than
recorded", never at "all of this was certainly done".

### Why it holds

Cost alone cannot say whether a ceremony is worth what it costs. A value recorded at the moment the
pass ends, by the lead, with absence, zero and suppression kept apart, lets a human prune a
ceremony on evidence.

### What it gives up

Every reviewed session pays a field the lead has to emit at the right moment, and the
suppression reasons are a vocabulary to keep.

### When it does not apply

A project that runs no review, critic or refuter passes has nothing to record, and one that never
prunes a ceremony has no use for the prune signal.

## Read the log, and escalate on a measured trigger

The log is append-only, one JSON record per line, kept at a location that survives short-lived
workspaces, such as the base repository's root rather than a worktree's own directory, so it
gathers records from parallel sessions. Each record is flat and self-describing, so the common
questions are one query each: the total per work item (group by the item field); the mix of models
per item, which is the model-mix lever (the same group, after fanning each record out across its
nested breakdown, since the cost per model lives inside it); or a live view of the burn from the
cost tool itself. The headline figures (total cost, token split) stay flat at the top of the record,
so a human can read a line by eye.

A flat log is the floor. Live monitoring or richer telemetry comes only on a measured trigger, such
as a single session that regularly passes a cost threshold, or routinely spends most of a rate
window. The data already being captured says when the cheap instrument is no longer enough;
dashboards built ahead of it are speculation. A cost that is explained, a known floor of model
spend plus a known tail from one large project, needs no more instrumentation; an unexplained
departure from a known driver does.

### A second log for the merge window

Session cost answers "what did that work spend?" A sibling question earns a log of its own: "how
long does the merge take?" The merge window is dominated by the end-to-end check before the merge
(see [engineering discipline](engineering-discipline.md)), and that check grows with the test suite,
so its curve is worth watching as a trend. A second append-only log, kept beside the cost log,
holds one record per merge event rather than per session, since a pause or a shutdown never
merges. Each record carries two figures: the seconds the end-to-end check ran, with its outcome,
and the seconds the merge-lock was held. Both are differences of timestamps taken when the record
is written, so the hot path pays nothing, and both fail open. Kept apart, they make the trend
readable: the first follows the suite's growth, the second whether the window of contention is
widening on its own. A periodic query with a rolling average, not a look after every merge, turns
"why is this taking so long?" into "which tests were added?"

### Why it holds

The record already in hand is the cheapest evidence for whether more instrumentation is needed, and
a trend that is logged can be read before it becomes friction.

### What it gives up

A flat log answers questions after the fact: a session that runs away is seen at its end, not while
it runs.

### When it does not apply

A setup that already runs live cost monitoring for other reasons can read it directly, and a
project whose merges are rare or fast has no window to watch.

## A ceiling on shared usage

Money per session is one cost. The other is a shared usage limit that every session draws on, such
as a weekly allowance on the harness's subscription. The human sets a ceiling on that usage, and
the lead sizes how many agents run in parallel to it, and starts no new agent once usage nears the
ceiling. In the system this chapter draws on, a hook prints where usage stands at the start of each
session, so the lead reads the figure rather than guessing it. The hook only prints: nothing refuses
a new agent past the ceiling, so the ceiling is a promise the lead keeps. How many agents a team
holds is the [multi-agent chapter](multi-agent-coordination.md)'s subject; this chapter adds only
that the shared limit is one of its inputs.

### Why it holds

A shared allowance is spent by every session that draws on it, and part of it may be meant for
other work. A burst of parallel agents can spend it before anyone sees the total, and a ceiling the
human sets keeps that spend inside what the human chose.

### What it gives up

Work queues behind the ceiling, so a backlog that could run in parallel takes longer to clear.

### When it does not apply

A setup with no shared limit, paying only for what it uses, or one that runs one agent at a time,
has no ceiling to size against; the cost record above still applies.

## Budget every standing surface, and cap the total

Each surface read into context at session start, every session, has a budget: the standing
instructions, each rule file, the memory index, the shared agent brief. The budget is in the unit
the writer feels when editing: lines, not bytes.

| Surface | Budget unit | Enforcement |
|---|---|---|
| Standing instruction file(s) | lines | a warning at session start when exceeded |
| Each rule or policy file | lines | a warning at session start when exceeded |
| Memory or knowledge **index** | the **loader's own limit**, in the loader's own units (its lines and its size), never an entry count | a warning at session start as the index nears that limit (e.g. from 80% of it); **no automatic shed**, see below |
| Shared agent brief | lines | a warning; its cost is multiplied by the size of the team |

The numbers come from a calibration datum, the largest file that earns every line, with the budget
set a little above it. Too tight, and the warning fires on healthy files and trains everyone to
ignore it; too loose, and it never fires. A file over budget has probably absorbed content that
belongs somewhere loaded on demand.

Two corrections were learned in use, and each reversed an earlier version of this advice.

- **The index budget is size, not entry count, and going over it drops the tail silently.** A
  harness that caps the surface it injects does not fail loudly when a file passes the cap: it
  loads part of the file (Claude Code's memory index, not re-measured). Every entry past the cutoff
  is absent, and nothing in the session says so; the reader sees a well-formed index with no way to
  know it was cut. So the budget is the unit the loader enforces (its lines and its size, or tokens;
  a loader can cap more than one, and stops at whichever it reaches first), with no number of the
  project's own: a warning while the index sits near the loader's limit, from about 80% of it, and
  a statement that the tail is dropped past it. An entry count measures the wrong thing, and a
  second number beside the loader's fires every session and trains the reader to skip it.
- **An over-budget index does not trigger an automatic shed.** Evicting the least-used entries is
  the wrong repair, and a dangerous one: the entries evicted first are by construction the ones
  least recently useful, which correlates with "hard-won and rarely needed" at least as strongly as
  with "obsolete". An automatic shed quietly deletes the knowledge that cost the most. The repair is
  to shorten the index lines, one line per item with the hook alone, and push detail into the
  linked file; that keeps every entry reachable while cutting the bytes. Shedding is a deliberate
  human act, and an index over its limit is answered with a de-list, which keeps the file and
  removes its index line, rather than a delete. What to de-list is picked by judgement about what a
  session would miss, not by read counts: a good index line is one nobody needs to open, so usage
  ranks it last.

### An aggregate ceiling over the rule files

Per-file budgets bound each file and leave the total uncapped: a team that adds a rule file every
few sessions still grows the tax on every session, even if each file stays in budget. So an
aggregate ceiling caps the total size of the always-loaded rule files, in the same unit, lines, for
the same reason. Passing it is a prune trigger, not an automatic block:

- verbose design rationale moves to a location loaded on demand, such as a design-doc directory a
  session reads only when the work needs it;
- a rule file collapses to a pointer stub that names its rationale's new home;
- only then is a new file neutral to the total.

The ceiling sits a little above the measured baseline, with enough headroom to absorb a run of new
rules before the signal fires. Adding a rule file without pruning as much elsewhere is what trips
it. The session-start warning checks the total beside each file: one script, one run, two signals.

### Why it holds

A budget turns silent growth into a visible number at the moment it happens, and the total's
ceiling closes the gap that budgets per file leave open.

### What it gives up

A budget is a picked number, and picking it is a judgement that can be wrong both ways; each warning
also costs a look, even when the right answer is to leave the file alone.

### When it does not apply

A project whose standing context is a single short file, edited by one person, can see its size by
reading it, and needs no budget.

## Path-scope the situational rules

The budget and the ceiling bound the always-loaded surface's size; path-scoping changes its
membership. A rule that applies only when a session touches one surface, such as a deploy rule when
the deploy config is edited, or a migration rule when the persistence layer is, can be tagged with
the file globs it governs and loaded automatically but conditionally: only when the session, the
lead or a subagent, reads a matching file. That is a third mode beside the other two.

- **Always loaded (resident).** In the context every turn, paying the full tax; the surface the
  budget and the ceiling bound.
- **Loaded on demand (rehomed).** Moved somewhere a reader opens deliberately; no standing cost, and
  it arrives only if someone remembers to fetch it.
- **Path-scoped (conditional auto-load).** It keeps the automatic delivery of the resident mode,
  arriving without anyone remembering, and sheds the standing cost, since it is absent when the work
  does not touch its surface.

Two properties hold. The budget and the ceiling are measured against the resident set alone: a
path-scoped rule is not always present, so counting it would re-inflate the number it was moved out
of. And the resident set is read once at session start (Claude Code, not re-measured), so a rule
re-scoped mid-session takes effect in the next one. The question that decides a rule's mode: must
it hold whichever file is open? If so, it is resident; if it governs one surface, it is
path-scoped.

### Why it holds

The resident set can then shrink to the rules that cross every surface, without exiling the
situational ones to a directory nobody reads.

### What it gives up

A path-scoped rule is absent from any session that never reads a matching file, including one that
should have followed it while editing the surface by another route.

### When it does not apply

A harness with no conditional loading has the two other modes alone, and a rule that must hold
whatever file is open stays resident.

## Warn at orientation; shed with the add

Two enforcement points, deliberately different in force.

- **A warning at session start**, the budget check, measures every surface and prints a visible,
  non-blocking notice when one is over budget. Non-blocking is the point: a blocking budget check
  invites workarounds, and a visible signal at the moment the operator is orienting creates the right
  incentive without becoming a gate to route around.
- **A shed paired with the add** is the structural counterpart, enforced when an entry is written.
  Before a new standing entry is written, the writer checks whether an existing one is now stale or
  redundant, and removes it in the same change: the add does not ship without the shed. While the
  index warning fires, index lines are de-listed (the files stay) before a new entry is admitted,
  and a file is archived, to a dated archive file and never a rolling one, only when it is wrong or
  retired. The shed is a deliberate act of the writer, never an automatic one, and it is paired with
  the add wherever the add happens.

The warning is the signal anyone can see; the paired shed is the structural gate. Neither holds the
line alone, since the warning can be ignored and the shed fires only when someone adds, but
together they keep the surface bounded.

### A load-on-demand catalog needs its own check

A full catalog kept on demand beside the curated index drifts on its own: nothing forces it to stay
complete. A second non-blocking check at session start, the catalog check, compares the catalog with
the real files and warns on missing rows (a file with no entry) and stale ones (an entry whose file
is gone), and the drift is reconciled in the session the warning fires.

### A write protocol that stops creep at the source

The cheapest enforcement is at authoring time. Each new rule or policy file opens with two short
stanzas: a Purpose, one sentence on what it governs, and an Out of scope, what looks as if it
belongs and does not. The stanzas force the decision whose absence causes creep: is this a rule, or
rationale that belongs in a design doc?

### Why it holds

A blocking check invites routes around it, and a shed left to good intentions does not happen. A
visible warning plus a shed tied to the add keeps the line with neither cost.

### What it gives up

Every add costs a look at the existing entries, and the warning is ignorable, so the line holds only
as well as the writers keep the pairing.

### When it does not apply

A standing set that nobody adds to needs no paired shed, and a project with no curated index has no
de-list to make.

## Mid-session: the cache, compaction, effort and bulk output

These disciplines govern the live context of a running session rather than the standing surfaces.

- **Keep the prompt cache intact.** Where the harness caches the conversation's prefix with a short
  time-to-live, some mid-session actions invalidate the cached prefix and force a full re-read of
  the context, paying for the whole conversation again. The costly ones are typically adding or
  removing tool providers (e.g. MCP servers), switching the model, and adding or removing plugins
  (Claude Code, not re-measured). These are fixed at session start rather than toggled mid-flight.
  An override for an agent in a separate context, such as a sub-agent on a cheaper model, does not
  invalidate the parent's cache, since it runs in its own context; the rule is about mutating the
  lead session's prefix. Where the cache has a fixed time-to-live, a deliberate wait that crosses it
  pays one full re-read on the next turn, so a session that must idle stays inside the window or
  commits to a wait long enough to amortize the re-read, and does not land just past the boundary
  again and again.
- **Compact at named points, not only on a usage threshold.** The compaction verb runs at
  structural boundaries: after a design is fixed and before implementation, after integration and
  before verification, after the tests pass and before the close. Automatic compaction is a safety
  net. Compacting at a named point drops the exploration context exactly when it has gone cold,
  which is cheaper and cleaner than letting a threshold force a worse-timed compaction. The cheaper
  resets fit beside it: a clear when switching to unrelated work, a rewind to drop a bad turn rather
  than correcting on top of it.
- **Match effort to the work.** Where the harness exposes a tunable effort or reasoning level, it is
  a cost lever with a floor. Multi-file, cross-layer, design and planning work has a minimum level
  below which the model under-thinks, and the symptom, shallow reasoning, is fixed by raising the
  effort, not by prompting around it; the low levels are for single-concern, well-specified,
  latency-sensitive tasks. Some models honour a low setting literally, scoping the work to exactly
  what was asked and no further (not re-measured), which makes a low or medium default a hard limit
  on scope rather than a neutral middle. Where that holds, a moderately complex task at a low setting
  is mis-set, and the fix is to match the level to the work.
- **Keep bulk and research spend out of the lead's context.** The lead's context is the costliest
  place to do work, since it lives longest and is cached most. Work handed to another agent runs in
  that agent's own context, so a large research result does not land in the lead's window; which
  model each kind of agent runs on is the [multi-agent chapter](multi-agent-coordination.md)'s
  subject. A single bulk command beats a long chain of separate tool calls when the operation is
  mechanical and verifiable, and verbose tool output goes to a scratch file that is searched for the
  part that matters rather than read whole.

### Why it holds

The lead's live context is paid for on every turn, so anything that re-reads it, bloats it or
reasons at the wrong level of effort multiplies across the rest of the session.

### What it gives up

Fixing the tools and model at session start means a session that needs a new tool mid-way either
pays the re-read or restarts, and compacting at named points costs the session the detail it drops.

### When it does not apply

A harness with no prompt cache, no compaction verb or no effort dial has nothing here to manage, and
a short session that ends before its context grows needs none of it.

## What a project supplies

Matching the capture script and the cost tool to what a project runs is work an agent can do from
the project's scripts, with the prompt in [`start/overview.md`](../start/overview.md).

| What a project supplies | What it is, and how to choose it |
|---|---|
| The **capture script** | The one shared cost-capture entry point every exit path routes through. |
| The exit paths | Whichever ways a session ends that call the capture script, with the deliberate close relied on and a shutdown hook, if the harness has one, as a fallback. |
| The self-naming label | A label each caller stamps into the record, so a record names the path that wrote it. |
| The **session-ticket** hand-off variable | The explicit work-item id the close ceremony sets from the live claim before the close deletes it. |
| The cost tool | Whatever reports per-session cost offline (e.g. a CLI that aggregates per-session cost from the local session transcripts); sessions matched by a stable id. |
| The usage reading | Where the shared usage limit's current level is read, if the harness or its subscription has one. |
| The budget check | The non-blocking start-of-session budget warning over the auto-loaded surfaces. |
| The catalog check | The non-blocking start-of-session check that a load-on-demand catalog matches the real file set. |
| The value signal | The optional per-session categorical (caught / noise / nothing) that powers the ceremony-value ledger. |
| The merge-timings log | The append-only per-merge-event timing log (seconds of the end-to-end check, seconds the lock was held), kept beside the session cost log and separate from it. |
| The aggregate ceiling | The cap, in lines, over all auto-loaded rule files; a prune trigger when exceeded. |
| The path scope | The mechanism for loading a situational rule only when a matching file is read, by the lead or a subagent (e.g. a `paths:` field in a rule file's frontmatter); measured against the resident set, not always on. |
| The context-management verbs | The harness's compact, reset and drop-last-turn operations. |
| The effort lever | The harness's reasoning or effort dial, if it has one: a cost lever with a floor. |
| The escalation trigger | The measured per-session cost threshold for moving from a flat log to live monitoring. |

Every chapter's decisions, gathered in one place, are in [`adapting.md`](../adapting.md).

## When to adopt this

The cost half pays off the moment a claim about what a way of working costs is to be tested with
evidence rather than asserted, which is as soon as there are more than a couple of sessions and
any practice about how to run them. The context half pays off the moment a standing surface is read
into every session and more than one person, or one model over time, edits it. The usage ceiling
pays off the moment several agents draw on one shared allowance.

The core, if nothing else is adopted: one shared capture point every exit routes through,
attribution from the most authoritative source still alive at capture time, a matrix that makes
every gap in capture explicit, and, on the context side, a budget per auto-loaded surface with a
shed paired to every add. Those four make cost falsifiable and context bounded. The prompt-cache
rules, the effort floor and the value ledger are leverage on top, adopted as the measured data shows
they are needed.

## Related

- [The session lifecycle](session-lifecycle.md): the close ceremony these modules plug into.
- [Review stances](review-stances.md): what the value ledger measures, and the self-graded metric
  trap.
- [Measurement discipline](measurement-discipline.md): the rules every rate from the ledger
  inherits.
- [Multi-agent coordination](multi-agent-coordination.md): the model each role runs on, and how many
  agents a team holds.
- [Working with the harness](claude-code-harness.md): the hygiene sweep that prunes stale standing
  context.
