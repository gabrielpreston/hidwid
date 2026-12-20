> **Draft, pending the author's read.**

# Size the ceremony to the change

> **In one line.** Match the review and process a change gets to what the change is, and stop
> when review rounds start to repeat.

Terms used here: the **gate** is the automated check that decides whether a change may land;
to **land** a change is to merge it into the shared trunk; the **seat** is the lead agent
session, which dispatches the other agents and runs the lands; a **ruling** is a decision the
**operator**, the one human who owns the project, has made on a design question.

## The idea

Ceremony here means what a change goes through besides being written: design passes, attack
passes, review rounds, follow-up notes. The [overview](../OVERVIEW.md#the-pitch) names the
trap: defences accrete, each added the day something went wrong, and it gets hard to tell
which still earn their place. The rules below size the ceremony to what the change is.

- **Size review to the change.** A rename, a migration or a docs edit gets the build, the
  full check run and one light review before it lands. Adversarial, blind-spot and repeat
  rounds on a built change are for changes to the gate and for real destroy paths.
- **Attack big designs at design time.** A design that spawns more than two child work items,
  or touches the gate, gets an attack pass from an agent that did not write it, before any
  build starts. Other designs get the design pass alone.
- **Name the smallest design.** Every design names the smallest design that meets the ask as
  stated, and what it gives up, beside its strongest alternative.
- **A low or informational finding goes on a list**, never into a fix round. Only a real bug
  or a failing check earns another round.
- **Findings stay small.** A finding goes in the work item's findings or one follow-up note,
  not into a work item of its own, and a flaky-test fix is one commit.
- **Build the plain fix.** With one operator, and a cutover the operator does in one sitting,
  skip migration windows, capability markers, compatibility readers and misuse lints. A
  downgrade-compatibility gap is disclosed in one line, and reviewers are told so up front.
- **Stop after a second callback.** When one work item comes back from review a second time,
  or sibling items draw the same class of finding, stop. Name the shared premise and the
  cheapest design that removes it, and take that to the operator as a design decision.
- **Do not run an unrelated arc beside a change**, and brief agents to list tangential edge
  cases rather than chase them.

## Why

In the system these rules come from, review rounds on two work items churned, and each round
traced back to one premise; a plain rename grew review rounds sized for a hazard. More rounds
on one premise find more of the same, and the fix belongs to the premise. The aim behind the
rules is not to overengineer either a problem or its solution. In that system the weekly
usage allowance is also reserved for a different project, the main one.

## What it gives up

Lighter review on a low-risk change leaves its low findings unfixed, on a list, and fewer
rounds look at it at all. The trade has two hard edges. The rules never drop the gate's
checks. And a cut that touches one of the operator's rulings still goes to the operator.

These rules are not enforced by the gate: each is a promise the seat keeps
([promises versus mechanisms](promises-and-mechanisms.md)). One has a tripwire. The
second-callback stop refuses a further review once a work item holds three or more land
verdicts, until a recorded ruling to continue follows the latest one; it fails open.

## When it does not apply

The sizing goes by what a change is, not by the size of its diff: a small change to the gate,
or to a path that destroys data, still gets the full rounds. The plain-fix rule assumes one
operator who can do a cutover in one sitting; a project whose releases other people depend
on is outside that assumption, and the migration windows it skips may be what such a project
needs. And the second-callback stop is not a licence to land a known bug: it moves the
question to the premise, and to the operator.

## Related

- [Price a ruling before you build it](price-a-ruling-first.md): the smallest-design rule's
  companion, from the same audit.
- [The threat model is careless agents](careless-agent-threat-model.md): the triage rule for
  adversarial findings.
- [Review stances](../review-stances-doctrine.md): what to ask a reviewer once the round is
  sized.
- [One front door in, one gate out](../OVERVIEW.md#3-one-front-door-in-one-gate-out): the
  overview's case for attaching heavy ceremony only to the work that needs it.
