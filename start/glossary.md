# Glossary

The shared vocabulary of the chapters. Each term is defined in full in the chapter that relies
on it; this is the quick reference.

- **Method**: what this repository sets down, how one person directs AI coding agents on a
  software project and why each mechanism earns its place. It is made of chapters.
- **Chapter**: one page of the method under `practice/` or `domains/`. Each carries the four
  header elements the check reads: the one-line summary, the TL;DR block, the read-this-when line
  and the big-ideas line.
- **Session**: one person or agent doing one piece of work, from entry to close. The unit the
  lifecycle operates on.
- **The gate**: the checks a change must pass to land. A project declares them in one
  place, and they are read from the trunk, not from the branch under judgement. The same
  checks also run early, when a session opens and before it closes. Called the merge gate
  at its first use in a chapter. Other communities call it required checks or a quality
  gate. Defined in [the gate is the product](../principles/gate-is-the-product.md).
- **Pre-check**: a session's own early run of the gate before it lands. It can pass while the
  land fails, and it does not replace the land.
- **Lane**: one dispatched agent doing one piece of work, in its own worktree and on its
  own branch. It reports to the lead seat, which lands the work.
- **Lead**: the seat, the agent session that dispatches the other agents and runs the lands.
  Defined in the bounded-autonomy chapter.
- **Brief**: the instructions a lane is dispatched with: its piece of work and the files it may
  edit. It stacks on the rule file every lane inherits, and where the two conflict the brief
  wins.
- **Hand-back**: the report a lane returns to the lead when it finishes.
- **Ruling**: a decision the human made and recorded, which sessions then follow rather
  than decide again.
- **Operator**: the one human who owns the project and its design decisions.
- **Director**: the operator in the director's seat, the human the agents report to. Defined
  in the directing-craft chapter.
- **Board**: where the work items live and are claimed. A board has one writer: a host
  whose board lives on another host sends its board work there as a request. Some setups
  keep the items in the project tree instead; the backlog chapter covers both.
- **Refinement**: turning a one-line work item into one ready to build: an intent and a
  spec, the questions only the operator can answer, a review by an agent that did not
  write the spec, and the step that marks it ready. Defined in the chapter on refining a work
  item.
- **Hold**: a claim on one item for the length of its refinement, so that two refiners do not
  work the same item.
- **Coverage pass**: a review that asks what a spec fails to consider. Defined in the
  review-stances chapter.
- **Disprove pass**: a review that tries to show a spec or a change wrong. Defined in the
  review-stances chapter.
- **Mark ready**: the last step of refinement, done by the mark-ready step, which re-derives
  every readiness condition from the item as committed, then moves it to *ready* or refuses
  and names what is missing.
- **Ready**: the stage at which an item may be claimed. A claim refuses an item that is not
  at ready, a mechanism. It does not check how the item got there: a weaker route to ready
  skips refinement's checks, and only a promise, that refiners mark ready through the
  mark-ready step and no other way, closes that route.
- **Epic**: a parent item that groups child tickets under one outcome. It is never claimed
  or worked itself. Once every child ticket is closed, a delivered epic closes as done
  through its close check, and one that delivered nothing is retired instead. Defined in
  the backlog chapter.
- **Close check**: an epic's own condition for closing: a stanza that re-reads the epic's
  intent against its roster of child tickets and says whether anything went unowned. Not
  the session's close gate, which runs the gate at the end of a session.
- **Coverage-add item**: a work item that applies an instrument to an area for the first time,
  such as a lint rule newly pointed at a directory. Its real cost is the area's latent debt,
  unknown until the instrument runs.
- **Claim**: a record that exactly one session owns a work item, implemented as an
  exclusive-create git ref so two sessions can't both win it.
- **Worktree**: an isolated working copy of the repo sharing one `.git` database; one
  per concurrent session.
- **Trunk / base branch**: the shared branch sessions sync from and merge back into
  (e.g. `main`).
- **Land**: reach the trunk under the merge-lock, either as a branch merged back once the
  gate has passed, or, where work items live in the project tree, as a newly filed work
  item on its own commit.
  Elsewhere this is a merge, a land or a submit.
- **Land review**: the review a change gets before it lands, by an agent that did not
  write it, told to disprove it. A promise, not a mechanism: nothing records or checks
  that it ran.
- **Close** (of a work item): the step that moves a finished item to its terminal record.
  It is made on the branch before the land, so the trunk does not receive an item still in
  progress. Not the close of a session.
- **Merge-lock**: the single-holder lock that lets one land run at a time, the one moment
  concurrency is funnelled to one writer.
- **Second layer**: the run of the checks a local bypass does not reach: a server-side run of
  the same checks, or the land step itself, which runs the checks the trunk declares on the
  exact commit it lands. Defined in the engineering-discipline chapter.
- **Second-platform test**: in a project that runs on more than one platform, the tests of the
  parts a change touches, run on the second platform at the branch head before each land and
  compared with the trunk's last run there. A promise the lead keeps.
- **Admission**: the one reviewed change that brings in a dependency beyond the standard
  library, moving the manifest, the lockfile, the vendored copy and an allowlist together.
- **Liveness**: the probe that tells a dead session's abandoned claim from a live
  session's held one, so stale work can be reclaimed safely.
- **Ready-check**: the ordered pre-work check a session passes before touching code.
  It is not the stage *ready*, which an item reaches when it is marked ready.
- **Release-on-pause**: ending a session mid-work by dropping the claim but keeping the
  branch, so a fresh session can adopt and continue from durable state.
- **Reaping**: reclaiming what dead or finished sessions left behind, behind guards against
  losing data.
- **Persona reviewer**: a read-only agent that reacts to an artifact as a specific user
  archetype would, beside the craft reviewers.
- **Seat**: a role in the work or in a review, held by the human or by an agent: the
  director's seat the human sits in, a persona reviewer's seat, the adversarial seat whose
  job is to disprove the work. Unqualified, "the seat" is the lead role, held by the agent
  session that dispatches the other agents and runs the lands.
- **Guard**: a check that screens one action of an agent before it runs, and can refuse
  it. A guard that reads only a command's text is a tripwire, not a containment boundary.
- **Finding**: one issue a review reports. Each gets one disposition on its work item:
  absorbed into the work, cut, accepted with a reason, or moved to an item of its own. A
  low finding goes on a list, not into another fix round.
- **Constitutional floor**: the short list of prohibitions that hold for every session, which
  neither the agent nor any process that amends its permissions may grant away, and which a
  human changes. Defined in the bounded-autonomy chapter.
- **Unattended / autonomous session**: a session of a retired kind, which took a work item,
  built and tested it, and tried to land it with no human watching, confined by a
  permission scope and the floor.
- **Liveness is progress, not presence**: the rule that a session is "alive" only if its
  transcript is still advancing, not merely because its process runs or its claim is held;
  the signal that distinguishes a working session from a hung one.
- **Stop at a safe line**: the retired orchestrator's default that an unattended session
  committed and paused rather than merging to the shared trunk itself; reaching the trunk
  needed an explicit authorization the session could not grant itself. A lane's pushed branch
  is today's form of that line.
- **Reap-and-resume**: how the retired supervisor recovered a stuck unattended session. It
  killed the session and released its claim, then resumed the committed branch in a fresh
  session, and never took the work over in place.

