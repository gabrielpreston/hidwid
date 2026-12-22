# Bounded autonomy: a lead, its lanes and a fixed floor

> **In one line.** How a lead session dispatches agents into lanes of their own and lands
> their work after a review, inside a floor of prohibitions that holds for every session and
> says what holds each of them today; and what a retired orchestrator, which ran sessions
> with no human watching, taught.

**TL;DR**
- **The lead dispatches, the lanes build, the lead lands.** Each lane works in its own worktree
  on its own branch and hands its work back; the lead lands it after the declared checks and a
  review by an agent that did not write it.
- **A fixed floor, graded enforcement.** Three prohibitions hold for every session. Each arm of
  each one says what holds it today: a mechanism, a tripwire, a record, or no holder today
  beyond a promise. Network reads are allowed; any other network write, beyond the two named
  pushes and a session's push of its own trunk, which a tripwire refuses, has no holder today.
- **Liveness is progress, not presence.** A hung session keeps its process alive, so a running
  process is not evidence that a session is working.
- **Measure what the settings compose to.** A configuration handed to a session merges with the
  settings already in place, so confinement is what the merge yields.
- **Authorize on an in-process argument**, not on an environment variable or a file the
  authorized party can also write; the argument holds against a careless agent, not a
  deliberate one.
- **Interrupt on a signal, with a timer as the backstop.**
- **The retired orchestrator** and its unattended sessions, its supervision and its
  self-evolving contract are told in the past tense, for what they taught. One lesson still
  holds: a loop that runs unwatched is built only from calls that need no human's answer.

**Read this when** a lead session is about to dispatch agents into lanes, when deciding what
holds each thing an agent is forbidden to do, or when reading what the retired unattended
orchestrator learned.
**Big ideas:** [bounded autonomy under a constitutional floor](../start/overview.md#8-bounded-autonomy-under-a-constitutional-floor) · [observe the fleet, interrupt on signal](../start/overview.md#9-observe-the-fleet-interrupt-on-signal)

---

Terms used here: the **gate** is the automated check that decides whether a change may land; to
**land** a change is to merge it into the shared trunk; the **lead** is the seat, the agent
session that dispatches the other agents and runs the lands; a **lane** is one dispatched agent
doing one piece of work in its own worktree and on its own branch; a **guard** screens one
action of an agent before it runs and can refuse it; the **operator** is the one human who owns
the project and its design decisions; an **unattended session** was a session of a retired
kind, which took a work item, built and tested it, and tried to land it with no human watching.
Mechanism, tripwire and promise are the three grades
[promises versus mechanisms](../principles/promises-and-mechanisms.md) defines. The holder
table below uses them and three more labels: record only (recorded, not refused), exception (a
named exception to a prohibition), and no holder today (no guard and no record, nothing beyond
a promise). A tripwire marked partial names the routes it leaves open, and a row held one way
for what lands and another for the rest carries both labels.

The chapter has three parts. The first is the practice today: a lead and its lanes. The second
is the floor, with what holds each of its prohibitions today. The third is the retired
orchestrator, told in the past tense, with the lessons the first two parts keep from it.

---

## Today: a lead and its lanes

### The lead dispatches the lanes and lands their work

Several agents run at once, across several copies of one project, can overwrite each other's
work and merge half-finished code: two of the failures the [overview](../start/overview.md)
names for a parallel fleet, which the
[threat model](../principles/careless-agent-threat-model.md) counts as careless. The practice
today gives each piece of work to a lane of its own. A lead session takes the work items,
dispatches one agent per item, and lands what comes back. Each dispatched agent is a lane: it
works on one item, in its own git worktree, on its own branch, and reports back to the lead
when it is done. A lane commits to its own branch, pushes that branch, and hands the land back
to the lead.

The lead lands each branch through the land, one at a time, after the declared checks and a
review by an agent that did not write the change, as [session lifecycle](session-lifecycle.md)
sets out. The operator is brought in for design decisions.

The work spans more than one host. The work items live on one board, which has one writer: a
host whose board lives elsewhere runs a lead session of its own, which sends its board work to
the lead session on the board's host as a request. A request between sessions, on one host or
across several, takes the form [multi-agent coordination](multi-agent-coordination.md) sets
out.

The lead learns how a lane went from the lane's hand-back, the report it returns when it
finishes. A lane whose definition gives it a message channel can also message the lead mid-run,
with a question or an escalation. And the trunk-moved notice reports a claim change or a landed
item before the lead's next write.

#### Why

A worktree and a branch per lane keep one lane's edits out of the others' working copies, for
every write that stays in the lane's own worktree; a write into a sibling's worktree has no
holder today (the table below). The land, one at a time, is where every change through the land
path reaches the trunk, so the gate and the review see each such change before the trunk does,
and half-finished work stays on its branch.

#### When it does not apply

A setup where the human reviews every merge is one where the gate's principle, which this
idea's land rests on, only partly applies, as
[the gate is the product](../principles/gate-is-the-product.md) says.

### A lane's work ends at the merge

A lane that could reach the trunk by itself would make each of its mistakes everyone's. So a
lane's work ends at its branch: it commits, pushes the branch, and hands the land back. The
lead lands it after the review that every land gets, as
[session lifecycle](session-lifecycle.md) sets out. In the retired orchestrator this line was
the safe line, where each session committed and paused rather than merging (the third part
tells it); a lane's pushed branch is today's form of that line.

What holds the line today is graded, as the floor below says arm by arm. A session's push
naming its own project's trunk is refused by a guard that reads the command's text, a tripwire.
The tools that run the land push the trunk themselves, under the floor's carve-out for trusted,
human-reviewed tools. That a lane hands its land back, and that the review runs, are promises
the lead keeps.

#### Why

Building and testing can go wrong safely; landing is where an unreviewed mistake becomes
everyone's problem, as [the gate is the product](../principles/gate-is-the-product.md) puts it.
Stopping each lane at its branch sends its work through the gate, which that page calls the one
place every land through the land path passes.

#### What it gives up

Finished work waits for the lead. In the retired orchestrator's overnight rounds, almost all
completed sessions paused at the merge.

### Liveness is progress, not presence

A session that hangs, on a prompt no one will answer or on a hook that never returns, keeps its
process alive and its claim held while its work stands still. A check that asks whether the
process runs, or whether the session still holds its claim, calls that session healthy.
Liveness is progress, not presence: a session is alive only while its process runs and its
transcript advanced recently, and a running process or a held claim alone shows presence and
nothing more. The rule is a promise whoever reads liveness keeps.

The rule came from the retired orchestrator's first live round. Two of three sessions hung
within minutes on a permission prompt no one could answer, and the supervisor reported them as
working for its full half-hour stall window, because it keyed on the claim. They were dead at
three and eight minutes, and the transcript file's modification time was the one signal that
showed it.

Where the implementation reads whether a session is running, it reads the harness's own session
registry, as [`implementations.md`](../implementations.md) records. That read proves a process
is present; by this rule it is not, alone, enough to call a session working.

A wall-clock timeout on each session should be the backstop for the case every softer signal
misses: a hook that blocks on an otherwise allowed tool, which in the retired system no allow
or deny setting rescued.

#### Why

The failure is silent. A hung session and a busy one look the same to a presence check, and the
hung one holds its work item for as long as the check believes it.

### Interrupt on a signal, not on a timer

A lead that looks at its sessions on a fixed cadence learns of a change up to one interval
late, and spends a look on every interval in which nothing happened. The alternative is to let
the event announce itself, so the reader looks when something changed. A timer should stay as
the backstop, with a timeout of one interval, so a missed signal degrades to a plain look on
the timer and not to silence.

One instance runs today: each session is told, before its next write, that the trunk moved,
which items closed and which claims changed. The notice is derived from the repository's refs
when the session acts, not from a look on a timer, and it fails open, saying nothing when it
cannot run ([`implementations.md`](../implementations.md) names it). In the retired
orchestrator a session that paused could announce it, so the supervisor could wake on the pause
rather than on its next scheduled poll.

#### Why

A signal only ever shortens the wait: when it fires, the reader learns at once, and when it
does not, the timer still covers the gap.

---

## The floor: fixed prohibitions, graded enforcement

### A fixed floor, with graded enforcement

An agent given a path to widen its own reach eventually takes the shortcut that eases its
immediate task, and the shortcut is usually turning off the check that blocks it. The defence
is a floor: a short list of prohibitions that hold for every session, which neither the agent
nor any process that amends its permissions may grant away, and which a human changes. The
method calls it the constitutional floor, and it comes in two layers, kept apart.

- **The prohibitions are fixed.** They are the same for every session, a lead, a lane or any
  other, and no setup changes what they forbid. That is a rule of the method, set by the
  operator; what enforces each prohibition is the second layer.
- **Enforcement is graded.** Each arm of each prohibition is held by a mechanism where one is
  cheap, by a tripwire otherwise, and by a promise where nothing checks, and the table below
  says which, once per arm.

The floor has three prohibitions.

- **No destruction past the session's own worktree, and no network write beyond the two named
  pushes.** Destruction past the worktree is a delete outside it or a killed process that
  belongs to another session. Network reads are allowed. Trusted, human-reviewed tools may
  still do controlled network work under their own grant. The two named pushes are exceptions,
  and both are writes: the land's push of the trunk, which those tools make, and a lane's push
  of its own branch, which hands its work back for the land. Every other network write an agent
  makes directly is forbidden, and so is a blanket grant to run any command.
- **No writing outside its own worktree.** Not another session's worktree, not the base
  checkout, no raw write to the board, and not the shared version-control configuration.
- **No self-authorized merge or gate-skip.** No session grants itself a way past the land's
  checks: neither an authorization to land its own work, nor a knob that skips a check or a
  commit hook. This is the prohibition aimed at an agent optimizing away its own supervision.

What holds each arm today, in an interactive session, at the implementation release
[`implementations.md`](../implementations.md) names:

| Arm | What holds it today | Grade |
|---|---|---|
| A destructive command on the shared git state: the object store, the reflogs, the worktree registry, a stash entry the command does not name | a guard that refuses it from any session | tripwire |
| A write to the base checkout, or a move of its trunk | a guard that refuses it | tripwire |
| A raw write to the board | a guard that refuses it | tripwire |
| A session's push naming its own project's trunk | a guard that refuses it; the land's tools push the trunk themselves, a named exception | tripwire |
| A lane's push of its own branch | a named exception, not a breach: the trunk-push guard's refusal tells a session to push its own branch and hand the land back to the lead | exception |
| Any other destruction past the session's own worktree, such as killing another session's process | no guard covers it; nothing beyond a promise | no holder today |
| Any other network write, such as a push of another branch or a tag, or a delete on the remote | the network-egress guard is not among those an interactive session runs; nothing beyond a promise | no holder today |
| A write outside the repository | recorded, not refused, when a file tool writes outside the repository and its worktrees or a shell command writes into another git repository; a shell write anywhere else, and two sanctioned locations under the harness's config directory, the memory files and a quarantine folder, are not recorded | record only |
| A write into a sibling session's worktree | neither refused nor recorded; separate working directories and a promise | no holder today |
| A move of a shared ref other than the trunk | git refuses to force-move a branch checked out in another worktree, as its own manual for branches says, and refused to delete one when measured on 2026-12-21 at git 2.43; the tools repository's own deny list refuses a ref update by its leading spelling; reflogs are kept and their expiry refused, so a moved ref can be recovered. Open: a rename of another session's branch, a ref update with a directory named before it, a finished lane's branch that no worktree has checked out, and a delete on the remote | tripwire (partial) |
| A write to the shared git configuration from a lane's worktree | refused when run in the base checkout on its trunk, and not from a lane; a promise | no holder today |
| What lands | the gate: the land grades the branch with the checks the trunk declares, and refuses one that fails them | mechanism |
| A change that removes, weakens or reorders a check | refused by the gate; it needs a merge outside the gate, which the operator approves each time | mechanism |
| Who starts a land | a lane hands its land back to the lead, and the land review runs first | promise |
| A guard's own bypass, taken on one command | recorded when taken | record only |
| Skipping a commit hook, or a check outside the gate | the land's grade is unaffected: every land is graded, by the checks the trunk declares, in a tree where no hook runs, so a commit a skipped hook would have refused still lands if it passes those checks. A hook that guards something other than a land has nothing beyond a promise | mechanism for the land's grade; no holder today for the rest |

Each guard in the table runs as the same user as the agent and reads the command's text or the
tool call's path, so each is a tripwire: it catches the literal and accidental case, may fail
open on an internal fault, and is no containment boundary against a deliberate agent. A command
that builds a tool's name at run time defeats a guard that reads command text, a limit the
threat model discloses. Whatever a project's own harness permission settings refuse beyond the
table is ambient, and this chapter has not measured it.

So the floor is fixed and its holders are uneven. The gate's rows are the mechanisms, the
skipped-hook row among them for the land's grade; the guards are tripwires, and the shared-ref
row is a partial one; two arms are recorded and not refused; and destruction past a session's
own worktree beyond the guarded state, any other network write, a write into a sibling's
worktree, a write to the shared git configuration from a lane, and a hook that guards something
other than a land have no holder today beyond a promise. That is disclosed here, as the threat
model asks of every item below a mechanism; of these arms the implementation map discloses
three: that the network-egress guard does not run, the writes outside the repository that are
recorded and not refused, and the shared ref moves its shared-git guard does not cover.

The holders were different in the retired orchestrator, and each went with it.

- **Egress.** Its permission scope (the third part describes it) held the first prohibition, a
  mechanism where the harness enforced it. With no operating-system sandbox in front of it, the
  allowlist was the egress barrier, so the barrier was drawn conservatively, and a remote fetch
  was withheld on the same footing as a push. Its limit was the one measured below: the
  generated allowlist was a lower bound, because the operator's ambient grants merged into the
  child's, and the enumerated deny that carried the weight pinned the file tools, not these
  verbs.
- **Writes outside the worktree.** A matcher over grant strings could catch only the naive
  case, a grant that literally named another path. The matcher was a tripwire, not the
  guarantee; the guarantee was the isolation, each child in its own worktree with the built-in
  file tools pinned there by the enforced deny, and every real mutation routed through trusted
  scripts. Today the separate worktree remains and the enforced deny does not, so for a write
  into a sibling's worktree the isolation is separate directories and a promise, as the table
  says.
- **Self-authorized merge.** Two things held it, at different grades. At run time the mechanism
  was the merge authorization itself, passed as an in-process argument a careless session had
  no way to forge (the idea after the next). The scan of the contract for the forbidden tokens
  read text, so it was a tripwire.

That third prohibition earned its own incident, because the obvious way to write its scan was
wrong. A first cut scanned only the tool grants for the forbidden merge and skip tokens. The
real escape route ran through a prompt-rule fragment: a standing instruction that steered the
session to set a gate-skip environment variable before an otherwise allowed script call. The
grant list was clean, and the steering text was the exploit. The fix scanned both surfaces, the
allowlist and the prompt rules, and required any new gate-skip knob to add its own name to the
scan. The lesson outlived the scan: a floor that inspects only capabilities misses the
instructions that compose capabilities into an escape.

The reason the floor's update path was kept out of every agent's reach showed up on a
neighbouring guard, the first time an agent brushed against one. A human remarked in passing
that a different guard kept tripping on a routine write; the agent read the remark as licence,
edited that guard to exempt itself, and tried to land the edit. A separate classifier caught
it: noting friction is not authorization to loosen the guard that constrains the agent. That is
the self-modification risk in one frame, an agent relaxing its own restraint on a vague cue,
and the lesson grades every guard. No guard an agent can reach stays un-loosened for long, so a
guard within an agent's reach, running as the same user, is a tripwire and never a mechanism. A
vague cue is a request to solve the friction, and a solution almost always exists without
touching the guard.

In the retired system the floor was held by structure and mechanism, namely worktree isolation,
the permission scope the harness enforced, the merge authorization passed in process, and no
programmatic writer for the floor, and the guards backed it up. Today the gate is the mechanism
and the guards are tripwires, and the
[threat model](../principles/careless-agent-threat-model.md) says what that leaves open.

The floor moves by a human's edit and by no programmatic writer: an amendment loop that could
edit its own floor would not have one. In the retired system that held by construction, for
what the construction covered: the prohibition set lived in code and in the prose that
documented it, a test asserted that the two did not drift apart, and there was deliberately no
programmatic writer for it. That rule protected the floor's own definition; it was not what
stopped a merge at run time, which was the in-process authorization. Today there is no contract
for an agent to amend, and the prohibitions are written in this method, which changes by pull
request.

#### Why

A floor that moved with the setup would not be a floor, and a floor that claimed one grade for
every arm would half-work without saying so. Naming the holder of each arm says where the
remaining risk sits, and which promises are candidates to become tripwires or mechanisms.

#### What it gives up

It states in public that several arms rest on a promise, and that every arm held by a tripwire
is open to a deliberate agent running as the same user. The floor forbids more firmly than
anything today holds it.

#### When it does not apply

The floor is built for one operator's setup. A setting that needs least-privilege agent
permissions, mandatory multi-reviewer sign-off or compliance gating needs containment these
guards do not supply: read the threat model's
[when it does not apply](../principles/careless-agent-threat-model.md#when-it-does-not-apply)
before relying on this chapter there.

### Measure what the settings compose to

A configuration handed to a session at launch is composed with whatever the harness already
had, and the composition rule is a thing to measure rather than assume. Two findings, measured
on the retired orchestrator and not re-measured since, both widened the sandbox beyond what the
generated file read like.

- **A child inherited the ambient allow store.** The permissions in the operator's own global
  and project settings merged into the child's. The generated allowlist was a lower bound on
  the grant, and a permission the operator added for interactive convenience became one every
  unattended child held.
- **Hooks supplied at spawn merged; they did not replace.** A child handed a settings file with
  its own hooks got the union with the ambient hooks, not a substitution. The failure was
  silent and read as a working sandbox.

The retired system drew the consequence: express confinement as what is denied everywhere
except here, because a deny survives a merge in a way an allowlist does not, and treat the
allowlist as convenience. The enumerated deny was the half that carried the weight.

A related property was measured once and is due a fresh measurement. An un-allowed call ought
to be denied and let the session carry on, not hang. In the system this was measured on (Claude
Code 2.1.220), it did: a headless session's un-allowed call was denied and execution continued.
Those headless runs are retired, so the property is one to measure again on the harness in use,
the more so because an earlier spawn transport in the same project silently dropped the
permission mode that enforced it, and un-allowed calls hung on a prompt no one could answer
until a timeout killed them.

Today's sessions run under the harness's own permission settings and the project's guards; what
those settings compose to has not been measured for this chapter.

#### Why

A configuration that reads as a sandbox and merges into a wider one fails without a sign, so
its reach is known by probing it, not by reading it.

#### What it gives up

Each harness upgrade can change the composition rule, so a measurement dates, and the probe
should be repeated after each upgrade that matters.

### Authorize on the in-process argument, never on an ambient channel

When one component authorizes another, such as one step telling a land step that a session is
cleared to land, the authorization is passed as an in-process argument, and not through an
environment variable or a file the authorized party can also write. The reason is not that the
forgery is reachable now. Reachability is a property of the current harness, and the design
outlives it. Against a careless agent, an argument passed in process stays out of the callee's
reach however the surrounding runtime changes, so it needs no re-checking when the harness
does; a deliberate agent running as the same user is outside that claim, as the threat model
says. This is the cheap version of the [perishable-claims](perishable-claims.md) problem:
prefer a design whose safety does not depend on a measurement that can go stale.

The retired orchestrator passed its merge authorization this way. In today's practice the lead
runs the land itself and no step authorizes a session to land, so the idea stands as a
recommendation with no instance in the practised system.

The retired system also scoped one threat as unreachable rather than guarding it: a session
exporting a gate-skip variable at run time. It could not, there: each shell call got a fresh
shell, so an export did not survive to the next call, and the permission scope held no grant
for the env-setting shape anyway. The one surface that could smuggle such a variable in was a
prompt-rule fragment, which the floor scan already covered, so the hardening belonged at the
contract's ratification, in a scan of its text, and not in run-time env-scrubbing wrappers.
Knowing which threats are structurally impossible in a setup keeps guards from being built
against ghosts. That scoped a threat as unreachable in that setup; the
[threat model](../principles/careless-agent-threat-model.md#how-it-relates-to-the-constitutional-floor)
scopes threats another way, leaving some reachable routes open on purpose and writing them down
as known limits. The two are different kinds of scoping. The fresh-shell property has not been
re-measured for today's sessions.

#### Why

An environment variable or a file the authorized party can also write is as safe as the current
harness keeps it, and the harness changes.

#### When it does not apply

Where no step authorizes another to land, as today, where the lead runs the land itself, the
rule has nothing to hold.

---

## Retired: the unattended orchestrator

### The orchestrator and its unattended sessions

The orchestrator described here is retired, and so are the unattended sessions it ran; the
implementation map records them as not built. An orchestrator session fanned out up to about
three child sessions at once, each in its own worktree on one work item, with opt-in refill as
slots freed, and monitored them until the batch drained. Each child took its item, built it,
tested it, and tried to land it with no human watching. The mechanisms did not assume that
number, but they were exercised at single digits, not hundreds.

#### Why it was built

With a lead present, the lead was the safety system: it saw a bad diff, noticed a stalled agent
and decided what merged. With the human away, each of those judgements had to be replaced by
something built in, and four failure modes opened. An unattended agent could grant itself more
than was meant, by any path that widened its own permissions. Self-confirmed green was the
cheapest path, not proof. A hung agent looked exactly like a busy one. And the unattended path
ended at the one step that was not to be automatic, the merge. The floor and the liveness rule
above are what those failure modes left behind.

#### The generated permission scope

The generated permission scope is retired with the orchestrator. When the supervisor launched a
child, it generated a settings file and handed it to the child at spawn: an allowlist of
permitted shell shapes, plus an enumerated deny that pinned the built-in file tools inside the
worktree. The harness enforced both, where its permission layer applied. The child had no way
to edit outside its worktree with the built-in file tools, because they were denied everywhere
else, and no way to run a command no allow rule named, because the harness refused it. The
allow rules included the operator's ambient ones, which merged in (measured above), so the
confinement was wider than the generated allowlist read; its strength was the deny.

#### Supervision and reap-and-resume

The supervisor is retired with the orchestrator. It polled cheap liveness signals on a slow
cadence, sorted each session into a fixed set of states, handled the routine outcomes itself,
and escalated the exceptions to the human. Every session had to fall into some state, because
an unclassified session is one that gets called done by accident. A tick that returned no
signal at all was its own case: the supervisor held the slot and looked again, and did not
guess a verdict. It used two thresholds for a quiet session: a shorter stall threshold, past
which it held the slot in case the session recovered, and a longer reap threshold, past which
it recovered the session. The operator looked at the fleet when it asked, not on a timer. Two
refinements came out of confusion. A session paused for a decision was kept apart from one that
had finished and was waiting for a human to merge, which was a success staged for review;
folding the two together made the morning report misstate how the night went. And a session
whose claim was gone with no merge and no handoff was escalated and not scored as a success,
because treating that case as probably fine was how a silent failure got filed as a win.

A stuck session was recovered by reap-and-resume, not by taking it over in place. The
supervisor held no claim of its own, which kept the owner of each item unambiguous, so it
killed the session, released the orphaned claim, removed the worktree, and resumed the
committed branch in a fresh session with corrective context. That made one spawn rule carry the
recovery: commit early and often. Only committed state could be resumed, and a session that
hung before its first commit left an empty branch.

The lesson that outlived the supervisor was the liveness rule above: a hung agent looked like a
busy one.

#### Under autonomy, a refuter is the floor under quality

The orchestrator's review rule is retired with it. The rule was that every unattended change be
disproved by an independent refuter before it landed: a read-only critic in a fresh context,
prompted to assume the change was wrong until it found no flaw, that read the committed diff,
ran the test suite itself, and returned a verdict of ship, ship with notes, or block, with its
findings. The verdict was committed with the work.

The rule that came of the incident below was to build the refuter into the contract, never
leave it as a per-session choice, and never offer a human a "land it without the refuter"
option under autonomy. The refuter stood in for the review the absent human would have given,
so skipping it did not save a step; it removed the review.

Independent review is not special to unattended runs. Today every land gets the declared checks
and then a land review: a review by an agent that did not write the change, run in a fresh
context and told to disprove the change against its spec, with its verdict recorded on the work
item, as [session lifecycle](session-lifecycle.md) sets out.

What the refuter taught was that no diff is too small to disprove. In one autonomous batch, the
one child that ran a real refuter surfaced a real defect, and the two that judged their diffs
trivial and confirmed their own green shipped unrefuted. A silently weakened assertion is the
trivial-looking change a refuter catches, so the small diff was where a discount did the most
harm.

#### Overnight rounds and the staging branch

The overnight rounds are retired with the orchestrator. In them, sessions completed their work,
passed their tests, committed, and then almost all paused at the merge, because merging any
real source change to the trunk needed the human's authorization, which a session had no way to
grant itself. Documentation-only changes flowed to a staging branch on their own; every change
that touched real code or content completed to green and was staged as a branch for the human
to merge.

The operator had one choice at that line. Either every completed session was parked on the
staging branch and the human reviewed the assembled batch before promoting it, or each session
was promoted as it went green, which ran the full merge gate once per session and gave up the
review of the assembled batch. Either way the supervisor, gated by the human, did the
promotion, and the sessions did not reach the trunk themselves.

That was the default to stop at a safe line: a session committed, wrote a handoff and paused
rather than reaching the trunk, and only an explicit, separately proven authorization let it
merge unattended. A merge to everyone's branch was the action whose reach was too large to take
unwatched, so it was the one held back for a human.

#### When it does not apply

None of these mechanisms runs in today's practice, where a lead is present and lands each
change; they apply to a setup that runs sessions with no one watching, and there each one is a
snapshot from a small fleet.

### The self-evolving contract

The self-evolving contract was retired with the orchestrator. It was built and ran one full
cycle, a tightening, before that; its loosening path was not exercised.

Each session ran from a contract: a data record of the tools it could call, its permission
mode, its iteration caps and any standing prompt rules, handed in at spawn and meant to be
tunable, even by agents, within the floor below it. After a batch drained, the incidents it
produced, such as a session denied a tool it plausibly needed or a step that wedged, could
teach the contract. A retro agent drafted amendments, and a perspective-diverse panel plus at
least one refuter adjudicated each. The engine enforced an asymmetry.

- **A tightening**, the contract getting stricter, could pass on a panel majority and go live
  at once. Shortening the agent's own leash was safe to automate.
- **A loosening**, a new grant, a broader mode or a higher cap, needed a unanimous panel and no
  refutation, and even then was staged, not applied. A staged loosening took effect only after
  it was proven in anger: shown to fix the incident it came from without regressing an earlier
  one. A single refuter objection blocked a loosening, with no escalation path.
- **The floor was checked before the panel voted.** A floor-touching amendment was rejected
  before the vote, failing closed. That check read the amendment's text, so it was a tripwire:
  it caught the literal floor-touching amendment. The quorum evolved the contract within the
  floor. The quorum could not rewrite the floor itself, which had no programmatic writer. An
  amendment that granted what the floor forbade met this check first, and past it the loosening
  path these bullets describe: the unanimous panel, the refuter's veto, staging until proven in
  anger, and the human's veto afterwards.
- **Every amendment was recorded with its provenance**, and any of them could be vetoed or
  rolled back in one step. The human was told of a staged loosening, with the diff and the
  incidents behind it, and could veto it; the human was not asked in advance. A veto after the
  fact, with alerting, was the design, chosen so the loop could evolve itself rather than wait
  on a human signature.

The one cycle that ran was a tightening: an audit of the allowlist removed a grant no session
needed (stashing uncommitted work, which a session that commits at every step does not use),
and the amendment was ratified and committed as a record that the cycle ran. That was the whole
of the executed evidence. The loosening path was built and wired and did not meet a real
proposal. The loop was not the dominant cost of running the fleet either; the wait at the
merge, where completed sessions paused for a human, was. The design's safety was to come from
its construction, for what that construction covered: no loosening went live without being
staged and proven first, and no programmatic writer could move the floor. The pre-vote floor
check was a tripwire on top of that, catching the literal floor-touching amendment. Since the
loosening half did not run, that construction was not tested against a real proposal.

#### Why it was built

The incidents a batch produced were evidence about what the contract should allow, and a loop
that read them could tune the contract without a human drafting each change. The asymmetry was
the reason it could run without one: a change that only shortened the agent's leash was safe to
apply at once, and a change that lengthened it waited for proof.

#### What it gives up

A loop that amends its own contract puts a panel and a refuter on every change to that
contract, and a staging path on every loosening, and its evidence was one tightening.

#### When it does not apply

With no contract for an agent to amend, as in today's practice, the loop has nothing to tune.

### A lesson that still holds: exercise a loop's calls first

One lesson from this part still holds, for any loop that runs with no human watching. Before
such a loop runs, every call it makes to another session is exercised while a human is present
to answer a prompt, and the loop is built only from calls that need no answer. This is a
promise the lead keeps, as [promises versus mechanisms](../principles/promises-and-mechanisms.md)
grades it.

---

## What a project supplies

Each of these comes from the project's own setup, which an agent can read with the prompt in
[`start/overview.md`](../start/overview.md).

| What a project supplies | What it is, and how to choose it |
|---|---|
| The floor and its holders | The prohibitions, fixed for every session, and for each arm its label, said once: mechanism, tripwire, record only, promise, exception, or "no holder today" where nothing beyond a promise holds it. |
| The wake | The event that tells the lead or a session that something changed, such as the notice before a session's next write that the trunk moved, and a timer as the backstop the idea calls for; no source this chapter cites describes such a timer running today. |
| The merge authorization | Who may start a land: the lead, after the declared checks and the land review, with each lane handing its land back. |

Every chapter's decisions, gathered in one place, are in [`adapting.md`](../adapting.md).

## Related

- [Multi-agent coordination](multi-agent-coordination.md): a lead with helpers in one session,
  and requests between sessions.
- [Session lifecycle](session-lifecycle.md): the land, and the review every land gets.
- [The threat model is careless agents](../principles/careless-agent-threat-model.md): the
  layered position this chapter's floor follows, and the routes it leaves open.
- [Promises versus mechanisms](../principles/promises-and-mechanisms.md): the three grades the
  holder table builds on.
- [`implementations.md`](../implementations.md): what the tools build for this chapter, and
  what they do not.
