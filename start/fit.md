# When this fits, and when it doesn't

This method is one person's answer to "how do I run a fleet of coding agents without it
turning into chaos," written down so the moving parts are visible and what works can be
taken. It is not a standard to conform to. Before a mechanism is adopted, it is checked
against the setup the whole thing assumes, because some of the defenses are welded to that
setup and quietly stop working outside it. A mechanism that silently half-works is worse than
one knowingly skipped.

The setup it was built for: a single developer, running the Claude Code CLI on a local
machine, with agents coordinating through one shared git checkout and using git worktrees
for parallelism. Each line below is a way another situation might differ: what still
transfers, what doesn't, and why.

- **Concurrency: worktrees on a shared filesystem.** Fits when every session is a git
  worktree under one `.git` on one machine. The isolation, the merge-lock, and the
  stale-claim cleanup are single-machine, single-filesystem mechanisms (an OS file lock,
  a local ref). Agents spread across machines, or a cloud fleet with no shared disk, need
  different primitives for all three. The ideas (isolate work, serialize the merge, probe
  liveness) carry; the implementations don't.
  The method has run across several hosts by keeping one writer: one host owns the board,
  the others send it board work as requests, and each machine's merge-lock covers only its
  own checkout.
- **Version control: git, and its atomic ref-creation.** Claiming a work item leans on
  git's exclusive-create (`O_CREAT|O_EXCL`) ref semantics on a local filesystem, so
  exactly one session wins a race for the same ticket. A different VCS, or git reached
  over a network backend, needs its own atomic primitive, verified before the claim model
  is trusted not to hand the same work to two agents.
- **Harness: a permission-gated CLI whose sessions can be seen to progress.** Liveness rides
  a signal of each session's progress: whether its transcript still advances, as the
  glossary's entry on liveness states. Where the implementation reads whether a session is
  running, it reads the harness's own session registry, as
  [`implementations.md`](../implementations.md) records. Porting to a different agent (or a
  raw API loop) is the harder half: swapping the filesystem is easy, supplying a
  compatible liveness signal is not.
- **One human in the loop.** Every design decision routes to one human, the operator, who
  is the last word; design questions wait for that human. On a team, "ask the operator"
  turns into a bottleneck and "who owns the trunk" becomes a real question this method
  doesn't answer: the coordination model assumes exactly one arbiter.
- **Trust: broad local permissions, a layered merge.** Agents here run with wide local
  tool access. Each merge passes the declared checks and a review by an agent that did not
  write the change, and the human rules on design. Least-privilege agent permissions,
  mandatory multi-reviewer sign-off, or compliance that gates every AI-written change all
  break that assumption. The mechanics still run; the trust posture
  is a solo-developer tradeoff, not a team-safe one.
- **Cost: one wallet, one ledger.** The spend discipline assumes one person can see the
  bill and judge whether a session paid for itself. A shared key across a team, or spend
  routed through procurement with no per-session visibility, removes the signal the whole
  cost-hygiene chapter feeds on.
- **Merge: direct to the trunk, not gated by pull request.** Branches merge straight to the
  trunk, and the checks and the agent review happen before that merge, not in a pull
  request. Where pull requests are required (enforced branch protection, required
  reviewers), the merge mechanics do not apply as written; that is a structural mismatch,
  not a tuning knob. Where pull requests are a habit and not a rule, it is an adaptation:
  add the pull request as one more step before the land.

These limits also show up in the chapters, at the mechanism level: the merge-lock chapter
notes its single-machine assumption, and the liveness section of the backlog chapter notes
its single-filesystem one. This is the aggregated version, the place to decide go or no-go
before descending.

One framing note: this is built for agents rooted on a local machine. The cloud cases above
are not fringe cases to ignore: the local-rooted mechanisms here need cloud-native
equivalents there, and those are not in this method yet. Worktree isolation, the merge-lock
and the liveness probe are the three that would need them first.

## Where to begin

The chapters do not have to be adopted at once. The overview's reading path gives
the order: the session lifecycle, then the backlog, then the worktree workflow. Most chapters
start to pay at a point of their own:

- **The session lifecycle and the worktree workflow**: once two or more sessions work one
  repository in parallel and merge into a shared branch.
- **The backlog**: once two or more agents or people work the same repository at once and a
  shared index would conflict, or once work routinely spans several sessions and needs a
  durable handoff.
- **Refinement**: once someone other than an item's author works it, and the board is large
  enough for a badly shaped item to hide in.
- **Coordinating agents**: once a single task is too big for one context and splits into
  parallel pieces, each scoped on its own.
- **Directing craft**: once the safety machinery works and more concurrent work runs than one
  person can read line by line.
- **Debugging discipline**: the first time an agent fixes a bug by changing what the error
  pointed at, the symptom moves, and the real defect comes back later.
- **Perishable claims**: once documentation about a tool has outlived a
  version change of that tool, and reading it does not show which parts survived.
- **Cost hygiene**: its cost half once a claim about what a workflow costs is to be tested
  with evidence; its context half once a standing surface is read into every session and more
  than one person, or one model over time, edits it.
- **The harness**: one command per permission match as soon as an agent has an allowlist to
  maintain; self-repairing hooks once there are local hooks and an editor whose
  version-control integration fights them.
- **Rule authoring**: once a rule set is big enough to feel like overhead, the first time a
  "don't do X" rule reads as sound and changes nothing, or when a rule is being written a
  second time because the first was ignored.
- **The two anti-slop chapters**: the moment a model produces any user-facing interface or
  prose.
