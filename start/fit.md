# When this fits, and when it doesn't

This corpus is one person's answer to "how do I run a fleet of coding agents without it
turning into chaos," written down so you can see the moving parts and take what works for
you. It is not a standard to conform to. Before you adopt a mechanism, check it against
the setup the whole thing assumes — because some of the defenses are welded to that setup
and quietly stop working outside it. A mechanism that silently half-works is worse than
one you knowingly skipped.

The setup it was built for: a **single developer**, running the **Claude Code CLI on a
local machine**, with agents coordinating through **one shared git checkout** and using
**git worktrees** for parallelism. Each line below is a way your situation might differ —
what still transfers, what doesn't, and why.

- **Concurrency — worktrees on a shared filesystem.** Fits when every session is a git
  worktree under one `.git` on one machine. The isolation, the merge-lock, and the
  stale-claim cleanup are single-machine, single-filesystem mechanisms (an OS file lock,
  a local ref). Agents spread across machines, or a cloud fleet with no shared disk, need
  different primitives for all three. The *ideas* — isolate work, serialize the merge,
  probe liveness — carry; the *implementations* don't.
  The method has run across several hosts by keeping one writer: one host owns the board,
  the others send it board work as requests, and each machine's merge-lock covers only its
  own checkout.
- **Version control — git, and its atomic ref-creation.** Claiming a work item leans on
  git's exclusive-create (`O_CREAT|O_EXCL`) ref semantics on a local filesystem, so
  exactly one session wins a race for the same ticket. A different VCS, or git reached
  over a network backend, needs its own atomic primitive — verify it before you trust the
  claim model not to hand the same work to two agents.
- **Harness — a permission-gated CLI with a heartbeat.** Pause/resume and liveness ride a
  session heartbeat the Claude Code harness exports. Porting to a different agent (or a
  raw API loop) is the harder half: swapping the filesystem is easy, supplying a
  compatible liveness signal is not.
- **One human in the loop.** Every design call, type-system lock, and integration
  decision routes to a single, continuously-available lead who is the last word. On a
  team, "ask the lead" turns into a bottleneck and "who owns the trunk" becomes a real
  question this doctrine doesn't answer — the coordination model assumes exactly one
  arbiter.
- **Trust — broad local permissions, a layered merge.** Agents here run with wide local
  tool access. Each merge passes the declared checks and a review by an agent that did not
  write the change, and the human rules on design. Least-privilege agent permissions,
  mandatory multi-reviewer sign-off, or compliance that gates every AI-written change all
  break that assumption. The mechanics still run; the trust posture
  is a solo-developer tradeoff, not a team-safe one.
- **Cost — one wallet, one ledger.** The spend discipline assumes one person can see the
  bill and judge whether a session paid for itself. A shared key across a team, or spend
  routed through procurement with no per-session visibility, removes the signal the whole
  cost-hygiene chapter feeds on.
- **Merge: direct to the trunk, not gated by pull request.** Branches merge straight to the
  trunk, and the checks and the agent review happen before that merge, not in a pull
  request. Where pull requests are required (enforced branch protection, required
  reviewers), the merge mechanics do not apply as written; that is a structural mismatch,
  not a tuning knob. Where pull requests are a habit and not a rule, it is an adaptation:
  add the pull request as one more step before the land.

These limits also show up in the chapters, at the mechanism level — the merge-lock chapter
notes its single-machine assumption, the claim-liveness section notes its single-
filesystem one. This is the aggregated version: the place to decide go/no-go before you
descend.

One framing note, because the ground is moving: this is built for **local-machine-rooted**
agents, and cloud-run agents are fast becoming the norm. Read the cloud cases above not as
"fringe, ignore them" but as "the local-rooted mechanisms here will need cloud-native
equivalents, and those aren't in this corpus yet." Worktree isolation, the merge-lock, and
the liveness probe are the three that will need them first.

