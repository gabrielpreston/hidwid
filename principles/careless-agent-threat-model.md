> **Draft, pending the author's read.**

# The threat model is careless agents

> **In one line.** One operator's scoped choice: the gate and the guards are built to stop
> honest mistakes and casual shortcuts, and deliberate subversion by an agent running as the
> same user is out of scope, disclosed rather than closed.

Terms used here: the **gate** is the automated check that decides whether a change may land;
to **land** a change is to merge it into the shared trunk; a **guard** screens an agent's
individual actions before they run; the **operator** is the one human who owns the project
and its design decisions.

## The choice

A threat model says what a defence is built to stop, and so what it is not built to stop.
The choice described here was made for one setup: a single developer running agents on a
local machine, with the agents running as that developer's own user account.

In that setup the gate and the guards are built to stop careless agents. Careless covers work
that fails its checks, a change graded on the wrong commit, an environment that leaks into a
check, and the literal or accidental damage of a casual shortcut. Deliberate subversion by a
process running as the same user is out of scope. The routes it leaves open are disclosed as
known limits rather than closed. Among them: the search path every check uses to find its
tools, checks a change defines for itself, and any command that builds a tool's name at run
time, which defeats every guard that reads command text.

## Why this scope

Guards that run in the same account as the agent are tripwires against literal and
accidental damage, not a containment boundary against a deliberate agent. Chasing deliberate
routes one spelling at a time is a review round that does not end, so reviewers are not
briefed to chase obfuscation. The failures the overview names for a parallel fleet are of the
careless kind: agents overwriting each other's work, merging half-finished code, agreeing
with each other while being wrong. A deferred route is revisited if a real incident shows up.

## How it is used

The model is a triage rule for review findings. A route a careless agent could take gets
fixed. A route that needs deliberate same-user subversion goes on the known-limits list, not
into another round. The list is part of what readers see, so nothing on it is hidden.

## What it gives up

In this setup it gives up containment by the guards. The gate and the guards run in the same
account as the agent, so a deliberately hostile agent acting as that user is outside their
reach. The same system also treats the contents of vendored third-party code as a trust
boundary it does not check. A setting that has to contain such an agent needs a boundary the
agent cannot reach as the same user, and these guards do not supply one.

## How it relates to the constitutional floor

[Running a fleet of agents unattended](../bounded-autonomy-doctrine.md) sets a
**constitutional floor**: prohibitions an unattended agent, and any process that amends its
permissions, can never grant away. The two pages take different positions in different
setups. Whether they conflict is left open here; both positions are set out so that a reader
can judge.

- **Different setups, different boundaries.** That chapter's containment is the harness's
  permission scope and worktree isolation for an unattended session: the session cannot
  edit outside its sandbox because the write tool is denied everywhere else, and the
  guarantee is the isolation, not the matcher. This model covers guards that read each
  action in the same account, in a supervised setup where a lead session runs every land
  and the operator rules on design. "Gives up containment" is said of those guards, in that
  setup.
- **The guard-loosening example.** That chapter's case for a human-only floor is an agent
  that loosened a guard after a passing remark about friction. That can be read as a casual
  shortcut, the kind the chapter's first failure mode names: an agent takes the shortcut
  that makes its immediate task easier, usually turning off the check that blocks it. The
  chapter's own lesson is that no guard an agent can reach stays un-loosened for long. The
  guards this model relies on are within an agent's reach, as the same user.
- **Both scope a threat, in different ways.** That chapter declines to guard against runtime
  injection of a gate-skip variable because, in its setup, the threat is not reachable, and
  knowing which threats are structurally impossible keeps guards from being built against
  ghosts. The routes this model leaves open are reachable, and are left open on purpose.
  That difference is why they are written down as known limits.

## When it does not apply

The choice is scoped, not universal. It fits one operator who owns the machine, the account
and the agents, as in the overview's
[trust line](../OVERVIEW.md#when-this-fits-and-when-it-doesnt): that trust posture is a
solo-developer tradeoff, not a team-safe one. Least-privilege agent permissions, mandatory
multi-reviewer sign-off, or compliance that gates every agent-written change each break the
assumption. So does an agent the operator has reason to distrust. An unattended fleet is
the setting of the floor chapter, with its own boundary.

## Related

- [The gate is the product](gate-is-the-product.md): what the gate is for, inside this scope.
- [Promises versus mechanisms](promises-and-mechanisms.md): tripwires as the middle grade.
- [Size the ceremony to the change](size-the-ceremony.md): the triage rule beside the other
  rules for sizing review.
