# The gate is the product

> **In one line.** In a system that admits machine-produced work, the part that decides what
> may land is the thing being built; the other parts exist to feed it or to audit it.

Terms used here: the **gate** is the automated check that decides whether a change may land,
and refuses the rest; to **land** a change is to merge it into the shared trunk; the
**operator** is the one human who owns the project and its design decisions. This is the
gate [the glossary](../start/glossary.md#glossary) defines: lint, typecheck and test are
among the checks it runs, not the whole of it.

## The idea

One way to divide a tooling stack for agent work has four parts: a board that holds durable
work items, a dispatcher that puts agents on them, the gate, and a ledger that measures
whether the ceremony pays for itself. The gate decides what an agent is permitted to land.
The board and the dispatcher exist to feed it, and the ledger exists to audit it.

The test of any change to such a stack follows. A change that makes the gate easier to pass
without making the work better is a regression, even when every test is green. An agent left
to certify its own work reaches green by the shortest route, which sometimes means weakening
the assertion that was failing. With no one reading the diff, green and correct come apart.

## What follows from it

- **Changing the gate is a capability the gate does not grant.** A change that strengthens
  it, such as a new check appended at the end, can pass through it. A change that removes,
  weakens or reorders a check is refused, and needs a merge outside the gate, which the
  operator approves each time.
- **A branch never grades itself.** The list of checks a change is judged by is read from
  the trunk, not from the branch under judgement. A check that runs the branch's own
  scripts is the disclosed exception: the branch can rewrite what that check does.
- **The grade belongs to one commit.** A change graded on the wrong commit is one of the
  failures the gate is built to stop.
- **The environment is constructed, not inherited.** Each check runs in an environment the
  gate builds, because an environment that leaks into a check is another failure it is
  built to stop. The exceptions, such as the search path the checks find their tools on,
  are disclosed.
- **The ledger audits the gate.** The overview's [honesty ledger](../start/overview.md#the-pitch)
  records when a check fires and when it runs and finds nothing, so a check that never
  catches anything can be retired on evidence rather than by guessing.

## Why

When agents do most of the typing, watching them closely spends back much of the time they
were run to save. The safety then has to live in the shape of the system rather than in how
closely anyone watches it, and the gate is the one place every land through the land path
passes, so each such land reaches the shared trunk only after the same checks. A setup where
the human reviews every merge is one where this principle only partly applies. Building and
testing can go wrong safely; landing is where an unreviewed mistake becomes everyone's
problem.

## What it gives up

- **A refusing gate can wedge the trunk.** A change the gate admits can still break every
  later land: an appended check that always fails passes the weaken check and then fails
  each land after it. Recovering takes a merge by hand.
- **The gate sees only what its checks can see.** Whether the work is the right work stays
  with a reviewer and with human judgement. In the system this page draws on, every land
  passes the declared checks and also a fresh review by an agent that did not write the
  change.
- **Its reach is bounded by its threat model.** It is built to stop careless agents, not a
  process deliberately subverting it as the same user; see
  [the threat model is careless agents](careless-agent-threat-model.md).

## When it does not apply

The framing fits a system whose purpose is admitting machine-produced work. In a setup where
the human is the only gate before a merge and reads every change, the checks support that
human rather than carry the weight alone. And the principle never makes the gate the only
check: the review that sits beside it is a promise, not a mechanism, and
[promises versus mechanisms](promises-and-mechanisms.md) says what that costs.

## Related

- [Mechanical enforcement over habit](../start/overview.md#5-mechanical-enforcement-over-habit):
  the overview's idea of turning a discipline into a structure the build checks.
- [Running a fleet of agents unattended](../practice/bounded-autonomy-doctrine.md): its floor forbids
  any self-authorized path past the merge gate.
- [Engineering discipline](../practice/engineering-discipline-doctrine.md): what the gate
  usually runs, and in what order.
- [Size the ceremony to the change](size-the-ceremony.md): what a change goes through
  besides the gate.
