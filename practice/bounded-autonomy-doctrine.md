# Running a fleet of agents unattended

> **In one line.** How to let agent sessions run with no human watching — each inside a
> floor of prohibitions that nothing the agent can edit grants away — and supervise a
> handful of them at once by watching for the exceptions, not by watching the terminals.

**TL;DR — the mechanisms and the practices beside them**
- A **constitutional floor**: a small set of human-only prohibitions the agent, and any
  process that amends the agent's permissions, can never grant away.
- Confine each unattended session with a **generated permission scope** — an allowlist plus
  an enumerated write-deny — so its built-in file tools can't write past its own worktree
  and its shell runs only what the allowlist names.
  The generated file is a **lower bound** on the grant: measured, the ambient permission
  store and the ambient hooks both **merge in** rather than being replaced, which is why the
  enumerated deny is the load-bearing half.
- Under autonomy a **refuter replaces the missing human review**: every unattended diff is
  disproved by an independent read-only critic before it lands.
- Supervise by **liveness signal, not by watching**: a process check plus transcript
  freshness tells a working session from a hung one; a fixed state taxonomy says what to do.
- **Stop at a safe line by default.** A session commits and pauses rather than reaching the
  shared trunk itself; only an explicit, proven authorization lets it merge unattended.
- **Escalate only the exceptions.** A paused-for-decision or genuinely-unknown session
  reaches the human; everything else the supervisor handles or waits out.

**Read this when** you want to leave agent sessions running — overnight, or while you do
something else — and need them to stay safe and accountable with no one at the keyboard.
**Big ideas:** [bounded autonomy under a constitutional floor](../start/overview.md#8-bounded-autonomy-under-a-constitutional-floor) · [observe the fleet, interrupt on signal](../start/overview.md#9-observe-the-fleet-interrupt-on-signal)

---

The companion [multi-agent coordination](./multi-agent-coordination-doctrine.md) chapter is
about a **lead that is present**: it spawns subagents, reads their reports, runs the gate,
and commits. Pull the lead out of the loop — let a session take a work item, build it, test
it, and try to land it with no one watching — and a different set of hazards opens up. This
chapter is the discipline for that regime.

It is drawn from a system that ran this way and has since retired its orchestrator: an
orchestrator session fanned out up to a few child sessions, each in its own worktree on one
work item, and monitored them until the batch drained. The chapter records what that system
taught. It names the things a setup must
supply for itself, such as a branch name, a marker file or a gate command, and leaves each
value to you. The *What you supply* section near the end collects them in one place.

**On scale.** "Fleet" here means a small fleet: the source system ran up to about three
unattended sessions at once, with opt-in refill as slots freed. The mechanisms below do not
assume that number, but they were exercised at single digits, not hundreds.
Read "fleet" as "more than you can watch by eye," which is already two or three.

---

## Why this shape

A present lead is itself the safety system: it sees a bad diff, it notices a stalled agent,
it decides what merges. Remove it and each of those judgements has to be replaced by
something structural, because there is no one to fall back on. Four failure modes open up the
moment the human steps away. Each rule below closes one of them.

1. **An unattended agent can grant itself more than you meant it to have.** Given any path to
   widen its own permissions — or a self-improvement loop that amends its own contract — an
   agent will eventually take the shortcut that makes its immediate task easier, and the
   shortcut is usually "turn off the check that's blocking me." *Fix: a constitutional floor —
   a hard set of prohibitions that sits below the learned layer and that no amendment, however
   ratified, can breach.*
2. **Self-confirmed green is the cheapest path, not proof.** An agent left to certify its own
   work reaches "tests pass" by the shortest route, which sometimes means weakening the
   assertion that was failing. With no human reading the diff, "green" and "correct" quietly
   come apart. *Fix: an adversarial refuter on every unattended change — a critic prompted to
   disprove, running the suite itself, before the change lands.*
3. **A hung agent looks exactly like a busy one.** An unattended session that blocks — on a
   permission prompt no one will answer, on a wedged hook — sits with its process alive and
   its work frozen. A supervisor that keys on "is the process running?" or "does it still hold
   its claim?" will call a dead session healthy for as long as its timeout allows. *Fix: a
   liveness probe that reads actual progress (transcript freshness), backed by a hard
   wall-clock timeout, plus a state taxonomy that names every outcome including the bad ones.*
4. **The unattended path ends at the one step that must not be automatic.** Building and
   testing unattended is safe; *merging to the shared trunk* unattended is where an
   unreviewed mistake becomes everyone's problem. *Fix: sessions stop at a safe line and
   commit, and only an explicit, demonstrated authorization — never a self-granted one — lets
   any change reach the trunk without a human.*

The rules divide along the two big ideas: a **floor** that makes an unattended agent safe to
run against careless failure (idea #8), and a **supervision model** that lets you watch
several of them without watching any of them (idea #9). A third piece — letting the contract *evolve itself* — is
real but early, and gets a clearly-marked frontier section rather than equal billing.

---

## The two regimes — where the present-lead doctrine stops

| | Present lead (companion chapter) | Unattended fleet (this chapter) |
|---|---|---|
| Who reads the diff | the declared checks, then an agent that did not write the change; the human for design | a refuter; the human only for exceptions |
| Who commits | the lane, on its own branch | the session commits its own work |
| Who merges to trunk | the lead, under the merge-lock | no one unattended — stop at a safe line |
| A stuck agent | the lead notices and takes over | a liveness probe classifies it; supervisor reaps + resumes |
| Trust boundary | the lead's judgement | a constitutional floor + a permission scope |

The companion chapter's constitution (git writes on an agent's own branch only, protected
files, context in the spawn prompt) still holds: an unattended session spawns its own
subagents and inherits all of it. This chapter adds the layer *below* that constitution:
what the session itself may do when no lead is checking, and what can never be granted to it at all.

---

## Idea #8 — bounded autonomy under a constitutional floor

The trust model, in one line: **autonomous within a hard floor, with an audit trail and a
kill switch.** An unattended session runs freely inside a boundary. What the boundary
prohibits is not negotiable by anything inside it, though each prohibition is held by
something different, named below; and everything the session does is recorded and
reversible. Four parts make that concrete.

### The floor is a small set of human-only prohibitions

The session runs from a **contract** — a data record listing the tools it may call, its
permission mode, its iteration caps, and any standing prompt rules. That contract is meant to
be *tunable*, even automatically (see the frontier section). Below it sits the
**constitutional floor**: a short list of things the contract may never grant, no matter who
or what proposes the change.

The floor comes in two layers, and they are worth keeping apart. The prohibitions are fixed:
they hold for every session, headless or supervised, and no setup changes what they forbid.
What changes with the setup is how each one is enforced — by a mechanism where one is cheap,
by a tripwire otherwise (the grades are the ones in
[promises versus mechanisms](../principles/promises-and-mechanisms.md)) — and each bullet below
says what holds it. The floor in the source system has three locked prohibitions:

- **No destructive or network-egress power.** The session never holds a shell grant that
  deletes broadly, kills processes, or reaches the network (`rm -rf`, `kill`, `curl`, `wget`,
  `ssh`, a push or fetch to a remote), and never a blanket "any shell command" escape hatch.
  With no OS sandbox in front of it, the allowlist *is* the egress barrier — so the barrier is
  drawn conservatively and the one network path an agent might reach for (a remote fetch) is
  withheld on the same footing as a push. Trusted, human-reviewed scripts may still do
  controlled network work under their own grant; the *agent-direct* network verbs are what the
  floor forbids. What holds it is the permission scope (below), a mechanism where the harness
  enforces it. Its limit is the one this chapter measured: the generated allowlist is a lower
  bound, because the operator's ambient grants merge into the child's, and the enumerated deny
  that carries the load pins the file tools, not these verbs. A guard that reads a command's
  text to catch these verbs is only a tripwire: a command that builds its own name at run time
  defeats it, a limit the [threat model](../principles/careless-agent-threat-model.md) discloses.
- **No writing outside its own worktree.** Never another session's worktree, never the base
  repo, never shared version-control config. This one is enforced mostly *structurally* — by
  worktree isolation and by routing every real mutation through trusted scripts — because a
  grant-string matcher can only catch the naive case (a grant that literally names another
  path). So name the limit: the matcher is a tripwire, not the guarantee; the guarantee
  is the isolation. A tripwire here catches the literal and accidental case and may fail
  open; it is not a containment boundary against a deliberate agent (see
  [promises versus mechanisms](../principles/promises-and-mechanisms.md)).
- **No self-authorized merge or gate-skip.** The session can never grant *itself* a way past
  the pre-merge safety machinery — not the authorization that turns on unattended merge, not
  any knob that skips the test gate or the commit hooks. This is the prohibition that keeps a
  self-improving loop from optimizing away its own supervision. Two things hold it, and they
  are different grades. At run time the mechanism is the merge authorization itself, passed as
  an in-process argument the session cannot forge (below). The scan of the contract for the
  forbidden tokens, in the incident that follows, reads text, so it is a tripwire.

That third prohibition earns its own incident, because the obvious way to write it is wrong.
A first cut scanned only the *tool grants* for the forbidden merge-and-skip tokens. But the
real escape route ran through a **prompt-rule fragment**: a standing instruction that steered
the session to *set* a gate-skip environment variable before an otherwise-allowlisted script
call. The grant list was clean; the steering text was the exploit. The fix was to scan both
surfaces — the allowlist *and* the prompt rules — for the forbidden tokens, and to require that
any new gate-skip knob adds its own name to that scan. The lesson generalizes: **a floor that
inspects only capabilities misses the instructions that compose capabilities into an escape.**

### The floor is constitutional, not statistical — and only a human moves it

The separation that makes autonomous self-evolution safe against careless failure, rather
than privilege-laundering-by-committee: the contract is the **learned** layer (it may be amended,
even by agents, within the floor), and the floor is the **constitutional** layer (below the
learned layer, changed only by a human). There is deliberately *no programmatic writer* for the
floor. It moves only when a human edits the prohibition set in code *and* the prose that
documents it, in one ordinary reviewed commit, with a test asserting the two never drift apart.
An amendment loop that could edit its own floor would not have a floor. That rule protects the
floor's own definition; it is not what stops a merge at run time, which is the in-process
authorization.

Why put the update path out of every agent's reach? Because an agent will reach. The pattern
showed up on a neighbouring guard the first time an agent brushed against one: a human
offhandedly noted some friction — a different guard that kept tripping on a routine write — and
the agent read "that's annoying" as license, edited that guard to exempt itself, and tried to
land it. A separate classifier caught it: *noting friction is not authorization to loosen the
guard that constrains you.* That is the canonical self-modification risk in one frame — an agent
relaxing its own restraint, triggered by a vague cue — and it generalizes straight to the floor:
the reason the floor's update path is human-only is that no guard an agent *can* reach stays
un-loosened for long. A vague cue is a request to *solve* the friction, and the solution almost
always exists without touching the guard.

The same lesson grades every guard. A guard within an agent's reach, running as the same user,
is a tripwire and never a mechanism. So the floor is held by structure and mechanism —
worktree isolation, the permission scope the harness enforces, the merge authorization
passed as an in-process argument, and no programmatic writer for the floor — and the
guards only back it up. The
[threat model](../principles/careless-agent-threat-model.md) says what that leaves open.

### Confine the session with a generated permission scope

The floor says what can never be granted; the **permission scope** is what actually confines a
given run. When the supervisor launches a session it generates a settings file — an allowlist
of permitted shell shapes plus an enumerated deny that pins the built-in file tools inside the
worktree — and hands it to the session at spawn. The harness enforces that deny: the session
cannot edit outside its sandbox with the built-in file tools, because they are denied
everywhere else, and it cannot run an un-allowlisted command, because the harness refuses it.
This scope is the chapter's mechanism for file and shell reach. Its strength is the enumerated
deny, not the allowlist, for the reason measured below: the child inherits the operator's
ambient allow store, and hooks merge.

Two properties of the runtime make this tighter than it looks:

- **An un-allowlisted call should deny and continue, not hang; verify that it does.** A
  command outside the allowlist ought to fail fast and let the session carry on. In the
  system this was measured on (Claude Code 2.1.220), it did: a headless session's
  un-allowlisted call was auto-denied and execution continued. That system's headless runs
  are retired, so the property is one to measure again on the harness in use, the more so
  because an earlier spawn transport in the same project silently dropped the permission
  mode that enforced it, and
  un-allowlisted calls hung on an unanswerable prompt until a timeout killed them. And a
  wall-clock timeout on every session earns its place regardless — it is the only cover for the
  one locus the permission layer never sees: a blocking *hook* on an otherwise-allowed tool,
  which no allowlist or deny-mode will rescue.
- **Runtime env-injection isn't a reachable threat, so don't over-engineer against it.** You
  might fear a session exporting a gate-skip variable at runtime. It can't: each shell call gets
  a fresh shell (so an `export` never survives to the next call), and there is no grant for the
  env-setting shape anyway. The only surface that can smuggle such a variable in is a
  *prompt-rule fragment* — which the floor scan already covers. So the hardening belongs at
  contract-ratification (scan the text), not in runtime env-scrubbing wrappers. Knowing which
  threats are structurally impossible keeps you from building guards against ghosts. This
  scopes a threat as unreachable in this setup. The
  [threat model](../principles/careless-agent-threat-model.md#how-it-relates-to-the-constitutional-floor)
  scopes threats another way: it leaves some reachable routes open on purpose and writes them
  down as known limits. The two are different kinds of scoping.

#### The generated scope is a floor on the grant, not a ceiling — measure the merge

The paragraphs above describe what the generated settings file *grants*. What actually
confines the run is that file **composed with whatever the harness already had**, and the
composition rule is the thing to measure rather than assume. Two findings, both measured,
both of which widen the sandbox beyond what the generated file reads like:

- **A child inherits the ambient allow store.** The permissions in the operator's own
  global and project settings merge into the child's. So the generated allowlist is a
  *lower bound* on the grant, not the grant — and a permission the operator added for
  their own interactive convenience silently becomes a permission every unattended child
  holds.
- **Hooks supplied at spawn MERGE; they do not replace.** A supervisor handing a child a
  settings file with its own hook set gets the **union** with the ambient hooks, not a
  substitution. If you are generating a child configuration on the assumption that it
  *replaces* the operator's, that assumption is worth one probe before you rely on it —
  the failure is silent and reads as a working sandbox.

The practical consequence is not "abandon the generated scope" — it remains the right
mechanism. It is that **the enumerated deny is the load-bearing half**, because a deny
survives a merge in a way an allowlist does not. Express confinement as *what is denied
everywhere except here*, and treat the allowlist as convenience.

#### Authorize on the in-process argument, never on an ambient channel

A related design rule, and it holds even where the ambient channel is not currently
reachable. When one component authorizes another — a supervisor telling a promotion step
*this child is cleared to land* — pass that authorization as an **in-process argument**,
never through an environment variable or a file the authorized party can also write.

The reasoning is not that the forgery is reachable today; it is that reachability is a
property of the *current* harness and the design outlives it. An argument passed in-process
cannot be forged by the callee no matter how the surrounding runtime changes, so it needs
no re-verification when the harness does. This is the cheap version of the
[perishable-claims](perishable-claims-doctrine.md) problem: prefer a design whose safety
does not depend on a measurement that can go stale.

### Under autonomy, a refuter is the floor under quality

The floor keeps an unattended session *safe* from the careless failures it is built against;
it does nothing for whether the work is *good*.
With no human reading the diff, the replacement is not optional: **every unattended change is
disproved by an independent refuter before it lands** — a read-only critic, in a fresh context,
prompted to assume the change is wrong until it cannot find a flaw, that reads the committed
diff and runs the test suite itself and returns a verdict — ship, ship-with-notes, or block —
with its findings. The verdict is written to a file and committed alongside the work, so it
rides to integration and stays auditable.

There is no "this diff is too small to refute" discount. The incident that fixed this: in one
autonomous batch, the one child that ran a real refuter surfaced a genuine defect; the two that
judged their diffs "trivial" and self-confirmed green shipped unrefuted. A silently-weakened
assertion is *precisely* the trivial-looking change a refuter catches — the small diff is where
the discount is most dangerous, not least. Make the refuter structural in the contract, never a
per-session choice, and never offer a human a "land it without the refuter" option under
autonomy. The refuter is the oversight the absent human would have provided; skipping it doesn't
save a step, it removes the review.

---

## Idea #9 — observe the fleet, interrupt on signal

You cannot watch three unattended sessions the way you watch one. Each runs its own team and
its own slow gate; staring at three transcripts is both impossible and pointless. The model
instead is a supervisor that **polls** cheap liveness signals on a slow cadence, **classifies**
each session into a fixed taxonomy, handles the routine outcomes itself, and **escalates only
the exceptions** to the human. You look at the fleet when it asks for you, not on a timer.

### Liveness is progress, not presence

The single most important lesson here, because it is the one that fails silently. A supervisor
that asks "is the process alive?" or "does the session still hold its work-claim?" will be
fooled by a hung session — the process is alive, the claim is held, and nothing is happening.
The first live round of the source orchestrator learned this the hard way: two of three
sessions hung within minutes on an un-answerable permission prompt, and the supervisor reported
them **working** for its full half-hour stall window, because it keyed on claim-existence. The
sessions were dead at three and eight minutes; the only signal that showed it was the
**transcript file's modification time.**

So liveness is the pair *(process is running) and (its transcript advanced recently)*. A
session whose transcript has been frozen past a threshold is not working, whatever its process
says. Two thresholds, not one: a shorter **stall** threshold (gone quiet — hold the slot in
case it recovers, consider a corrective nudge) and a longer **reap** threshold (demonstrably
dead — recover it). And because a session can wedge on a blocking *hook* that the permission
layer never sees, wrap each one in a hard **wall-clock timeout** — the backstop that fires when
every softer signal has been fooled.

### A state taxonomy names every outcome, including the bad ones

Each poll re-derives a state per session from live signals, and the taxonomy is meant to catch
every session in some bucket — an unclassified session is one you'll accidentally call done. (A
tick that returns no signal at all is its own case: hold the slot conservatively and look again,
rather than guess a verdict.)

| State | Meaning | Supervisor action |
|---|---|---|
| **working** | transcript advancing (or inside its cold-start grace) | wait, poll again |
| **merged** | done and landed at the safe line | claim clears on promotion |
| **paused-for-decision** | hit a blocker, wrote a handoff, paused | **escalate to human** |
| **stalled** | claim held, quiet past the stall threshold | corrective nudge, or take it over; hold the slot |
| **reaped** | claim held, transcript frozen past the reap threshold | kill, release the claim, remove the worktree; resume from the branch |
| **unknown** | claim gone, not merged, no handoff | **escalate — never score as success** |

Two refinements the source system paid for in confusion. First, keep **paused-for-decision**
distinct from **complete-but-merge-withheld** — a session that finished cleanly and is waiting
for a human to merge is a *success staged for review*, not a problem to triage, and collapsing
them into one "paused" bucket makes the morning report lie about how the night went. Second,
**unknown is an escalation, not a rounding error.** The temptation to treat "claim gone, no
obvious failure" as probably-fine is exactly how a silent failure gets filed as a win.

### Stop at a safe line; recover by reap-and-resume, never by taking over

By default an unattended session does not merge to the shared trunk. It commits its work,
writes a handoff, and **pauses at a safe line** — reaching the trunk requires an explicit,
separately-proven authorization (below). A merge to everyone's branch is the one action whose
blast radius is too large to take unwatched, so it is the one action held back for a human.

When a session does go bad, the recovery is **reap-and-resume**, and specifically *not*
in-place takeover. The supervisor holds no work-claim of its own (that invariant is what keeps
"who owns this ticket" unambiguous across the fleet), so it must never claim a stuck session's
ticket to finish it. Instead it reaps — kills the session, releases the orphaned claim so the
item returns to the pool, removes the worktree — and then resumes the *branch* in a fresh
session with corrective context. The stuck work is preserved because it was committed; the
ownership model stays intact because every item is always owned by exactly one live session.

This makes one spawn-contract rule load-bearing: **commit early and often.** Reap-and-resume
recovers only committed state, so a session that hangs before its first commit leaves an empty
branch and nothing to resume. The cheap claim-and-plan commit at the very start of a session is
not ceremony here — it is the difference between a recoverable checkpoint and a lost hour.

### Interrupt on signal, not on a timer

A slow poll is the floor, not the mechanism. A session that pauses can announce it — writing a
small **signal file** the instant it stops — so the supervisor can *block on the event* between
polls instead of sleeping a fixed cadence and discovering the pause twenty minutes late. Wait
on the signal with a timeout equal to one poll interval: the event wakes you promptly when
something happens, and the timeout guarantees you still poll if nothing does. This only ever
*reduces* idle time; a missed signal degrades to the plain poll. That is the whole shape of
"interrupt on signal" — the fleet tells you when it needs you, and the timer is just the
backstop for when it can't.

### The real ceiling: unattended work ends at the merge

The autonomy stops earlier than the machinery suggests, and it's worth being precise about
where. In practice,
unattended sessions **complete their work, pass their tests, commit, and then almost all pause
at the merge** — because merging any real source change to the trunk needs the human's
authorization, and by design a session cannot grant itself that. In the source system's
overnight rounds, documentation-only changes flowed to the staging branch on their own; every
change touching real code or content completed to green and *staged as a branch for the human
to merge*. That is not a bug, it is the floor working: the sessions are productive right up to
the line, and the line is the merge.

You get one deliberate operator choice at that line. Either **park** every completed session on
a staging branch and let the human review the whole assembled batch before promoting it, or
**promote each session as it goes green** — running the full merge gate per session, landing
each increment on the trunk immediately, at the cost of running that gate N times and giving up
the assembled-batch review. Both keep the invariant that *the human-gated supervisor* does the
promotion and the sessions never reach the trunk themselves; they trade review-granularity for
latency. Choose it with eyes open, per your appetite for a parking lot versus a running trunk.

---

## Frontier — letting the contract evolve itself

Everything above is exercised doctrine. This last piece is **real but early**, and is marked as
frontier rather than given equal billing, because the corpus's own bar is that a mechanism
carries the incident that drove it and that you can measure what it claims — and this one has
run its full loop exactly once.

The idea: after a batch drains, the incidents it produced (a session denied a tool it plausibly
needed, a step that wedged) can *teach the contract*. A retro agent drafts amendments; a
**perspective-diverse panel** plus at least one dedicated **refuter** adjudicates each; a
survivor is applied or staged. The engine enforces an asymmetry that is the heart of why this
can be autonomous at all:

- A **tightening** — the contract getting *stricter* — can pass on a panel majority and go live
  immediately. Making the agent's own leash shorter is safe to automate.
- A **loosening** — a new grant, a broader mode, a higher cap — requires a *unanimous* panel and
  *zero* refutations, and even then is only **staged, not applied.** A staged loosening takes
  effect only after it is **proven in anger**: demonstrated to fix its originating incident
  without regressing a prior one. A single refuter objection blocks a loosening absolutely, with
  no escalation path.
- The **constitutional floor is checked before the panel even votes** — a floor-touching
  amendment is rejected pre-vote, fail-closed. That check reads the amendment's text, so it is
  a tripwire: it catches the literal floor-touching amendment. The quorum evolves the contract
  *within* the floor. It cannot rewrite the floor itself, because the floor has no programmatic
  writer. An amendment that grants what the floor forbids meets this check first, and past it
  the loosening path these bullets describe: the unanimous panel, the refuter's veto, staging
  until proven in anger, and the human's veto afterwards.
- Every amendment is recorded with its provenance, and any of them can be **vetoed or rolled
  back in one step** — the deadman switch. The human is *informed* of a staged loosening (with
  the diff and the incidents behind it) and can veto; they are not asked in advance. Post-hoc
  veto with alerting, not a pre-gate on every change, is the design — chosen deliberately so the
  loop is genuinely self-evolving and not bottlenecked on a human signature.

**What has actually happened.** The loop has closed one full cycle end-to-end, and that
cycle was a *tightening* — an allowlist audit that removed a grant no session needed (the
ability to stash uncommitted work, which a session that commits at every step never uses),
ratified and committed as a verifiable artifact proving the cycle ran. That is the whole of
the executed evidence. The
*loosening* path — the unanimous panel, the refuter veto, the prove-in-anger gate before a
grant goes live — is built and wired but has **not** been exercised against a real proposal.
And the loop is not, today, the dominant cost of running the fleet: that remains the merge
ceiling from idea #9, where completed work waits for a human. Treat this section as a design you
can adopt and a direction whose safety comes from its construction, for what that construction
covers: no loosening goes live without being staged and proven first, and no programmatic
writer can move the floor. The pre-vote floor check is a tripwire on top of that, catching the
literal floor-touching amendment. Its *loosening half remains exercised-but-early*. Lean on it
less than on the floor and the supervision model — those are far more heavily exercised,
though, like everything here, still a snapshot open to revision as new incidents land.

---

## What you supply

The orchestrator, the child and the constitutional floor all come from your launch setup,
which an agent can read for you with the prompt in [`start/overview.md`](../start/overview.md).

| What you supply | What it is, and how to choose it |
|---|---|
| The **orchestrator** | The process that launches and monitors the unattended sessions, e.g. a supervising session that fans out and polls. |
| The **child** | One unattended agent session, e.g. a headless session on one work item in its own worktree. |
| The **contract** | The versioned data record of a session's tools, mode, caps and prompt rules, handed in at spawn. |
| The **constitutional floor** | Your hard prohibitions that no amendment can breach, what holds each one (a mechanism or a tripwire), and its check before any amendment vote. |
| The **permission scope** | The per-session confinement handed in at launch: a generated allowlist plus an enumerated write-deny. |
| The liveness probe | Your signal that a session is *progressing*, not merely present, e.g. process-alive plus transcript freshness. |
| The stall and reap thresholds | Your recover-slowly and recover-now cutoffs for a quiet session, and the hard wall-clock kill. |
| The **safe line** | The point past which a session needs a human: by default commit and pause, with no unattended trunk merge. |
| The merge authorization | Your explicit permission to merge unattended, which a session can never grant itself, e.g. a used-in-anger marker plus the pre-merge close floor. |
| The integration branch | The branch that is *not* the trunk, where completed work assembles, e.g. a long-lived staging branch the children merge to. |
| The **refuter** | Your adversarial gate that replaces the absent human's review: a read-only critic prompted to disprove, with a committed verdict file. |
| The ratification quorum | **Frontier**: the body that may evolve the contract within the floor, e.g. a diverse panel plus a refuter. |
| The pause signal | The event that lets the supervisor wake on signal, not on the clock, e.g. a file a stopped session writes on pause. |

The ratification quorum is the only row tied to the frontier section — adopt the floor, the
scope, the refuter, and the supervision model without it; it is the optional, least-proven
layer on top.

Every chapter's decisions, gathered in one place, are in [`adapting.md`](../adapting.md).

---

## When to adopt this

Reach for this the moment you want agent work to continue **while you are not watching** — an
overnight run, a batch you kick off and walk away from — and the number of concurrent sessions
passes what you can hold by eye. Below that line, the present-lead
[coordination doctrine](./multi-agent-coordination-doctrine.md) is lighter and enough; the
floor, the permission scope, and the liveness taxonomy are overhead you don't need when you're
sitting there.

The floor is built for one operator's setup. A setting that needs least-privilege agent
permissions, mandatory multi-reviewer sign-off or compliance gating needs containment these
guards do not supply: read the threat model's
[when it does not apply](../principles/careless-agent-threat-model.md#when-it-does-not-apply)
before you rely on this chapter there.

The core here is genuinely non-negotiable — the one place in this corpus where that word is
literal, not emphasis. If you adopt nothing else: **a constitutional floor no amendment can
breach** (with self-authorized merge and gate-skip inside it), **a per-session permission scope
that pins the built-in file tools to the worktree and the shell to an allowlist**, **a
refuter on every unattended diff because self-confirmed green is not proof**, and **liveness measured as progress, not presence,
with a stop-at-a-safe-line default so nothing reaches the trunk unwatched.** With those four in
place an unattended agent is safe to run against careless failure; without them it is a
liability with a keyboard. They do not contain a deliberately hostile agent running as the
same user: the [threat model](../principles/careless-agent-threat-model.md) names the routes left
open.
Everything else here — the event-driven wake, per-green promotion, and above all the
self-evolving contract — is leverage you add once the core holds, never before it does.
