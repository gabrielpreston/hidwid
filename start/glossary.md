# Glossary

The shared vocabulary you'll meet across the chapters. Each term is defined fully where
it's load-bearing; this is the quick reference.

- **Session** — one bounded unit of agent work, from entry-router to close-gate. The
  atom the lifecycle operates on.
- **The gate**: the checks a change must pass to land. A project declares them in one
  place, and they are read from the trunk, not from the branch under judgement. The same
  checks also run early, when a session opens and before it closes. Called the merge gate
  at its first use in a chapter. Other communities call it required checks or a quality
  gate. Defined in [the gate is the product](../principles/gate-is-the-product.md).
- **Lane**: one dispatched agent doing one piece of work, in its own worktree and on its
  own branch. It reports to the lead seat, which lands the work.
- **Ruling** — a decision the human made and recorded, which sessions then follow rather
  than decide again.
- **Operator**: the one human who owns the project and its design decisions.
- **Board**: where the work items live and are claimed. A board has one writer: a host
  whose board lives on another host sends its board work there as a request. Some setups
  keep the items in the project tree instead; the backlog chapter covers both.
- **Refinement**: turning a one-line work item into one ready to build: an intent and a
  spec, the questions only the operator can answer, a review by an agent that did not
  write the spec, and the step that marks it ready. Defined in the work-item refinement
  chapter.
- **Mark ready**: the last step of refinement. A verb re-derives every readiness
  condition from the item as committed, then moves it to *ready* or refuses and names what
  is missing.
- **Ready**: the stage at which an item may be claimed. A claim refuses an item that is not
  at ready, a mechanism. It does not check how the item got there: a weaker route to ready
  skips refinement's checks, and only a promise, that refiners mark ready through the
  mark-ready step and no other way, closes that route.
- **Epic** — a parent item that groups child tickets under one outcome. It is never claimed
  or worked itself. Once every child ticket is closed, a delivered epic closes as done
  through its close check, and one that delivered nothing is retired instead. Defined in
  the backlog chapter.
- **Close check** — an epic's own condition for closing: a stanza that re-reads the epic's
  intent against its roster of child tickets and says whether anything went unowned. Not
  the session's close gate, which runs the gate at the end of a session.
- **Claim** — a record that exactly one session owns a work item, implemented as an
  exclusive-create git ref so two sessions can't both win it.
- **Worktree** — an isolated working copy of the repo sharing one `.git` database; one
  per concurrent session.
- **Trunk / base branch** — the shared branch sessions sync from and merge back into
  (e.g. `main`).
- **Land** — reach the trunk under the merge-lock, either as a branch merged back once the
  gate has passed, or, where work items live in the project tree, as a newly filed work
  item cherry-picked there on its own commit.
  Elsewhere this is a merge, a land or a submit.
- **Land review**: the review a change gets before it lands, by an agent that did not
  write it, told to disprove it. A promise, not a mechanism: nothing records or checks
  that it ran.
- **Close** (of a work item): the step that moves a finished item to its terminal record.
  It is made on the branch before the land, so the trunk does not receive an item still in
  progress. Not the close of a session.
- **Merge-lock** — the single-holder lock that serializes the merge-back-to-trunk step,
  the one moment concurrency must be funnelled to one writer.
- **Liveness** — the probe that tells a dead session's abandoned claim from a live
  session's held one, so stale work can be reclaimed safely.
- **Ready-check** — the ordered pre-work check a session passes before touching code.
  It is not the stage *ready*, which an item reaches when it is marked ready.
- **Release-on-pause** — ending a session mid-work by dropping the claim but keeping the
  branch, so a fresh session can adopt and continue from durable state.
- **Persona reviewer** — a read-only agent that reacts to an artifact as a specific user
  archetype would, beside the craft reviewers.
- **Seat** — a role in the work or in a review, held by the human or by an agent: the
  director's seat the human sits in, a persona reviewer's seat, the adversarial seat whose
  job is to disprove the work. Unqualified, "the seat" is the lead role, held by the agent
  session that dispatches the other agents and runs the lands.
- **Guard**: a check that screens one action of an agent before it runs, and can refuse
  it. A guard that reads only a command's text is a tripwire, not a containment boundary.
- **Finding**: one issue a review reports. Each gets one disposition on its work item:
  absorbed into the work, cut, accepted with a reason, or moved to an item of its own. A
  low finding goes on a list, not into another fix round.
- **Constitutional floor** — the small set of human-only prohibitions an unattended agent,
  and any process that amends its permissions, can never grant away; changed only by a human
  in a reviewed commit. Defined in the bounded-autonomy chapter.
- **Unattended / autonomous session**: a session of a retired kind, which took a work item,
  built and tested it, and tried to land it with no human watching, confined by a
  permission scope and the floor.
- **Liveness is progress, not presence** — the rule that a session is "alive" only if its
  transcript is still advancing, not merely because its process runs or its claim is held —
  the signal that distinguishes a working session from a hung one.
- **Stop at a safe line** — the default that an unattended session commits and pauses rather
  than merging to the shared trunk itself; reaching the trunk needs an explicit, un-self-
  grantable authorization.
- **Reap-and-resume** — recovering a stuck unattended session by killing it and releasing its
  claim, then resuming its committed branch in a fresh session — never by the supervisor
  taking the work over in place.

