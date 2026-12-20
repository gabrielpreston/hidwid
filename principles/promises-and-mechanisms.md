# Promises versus mechanisms

> **In one line.** Say of every rule whether something enforces it or someone merely keeps it,
> and write the second kind down as a promise, with what it costs.

Terms used here: the **gate** is the automated check that decides whether a change may land;
to **land** a change is to merge it into the shared trunk; a **seat** is a role in the work,
held by a human or an agent, and "the seat" here is the lead role, held by the agent session
that dispatches the other agents and runs the lands; the **operator** is the one human who
owns the project and its design decisions.

## The idea

A rule is held in one of three ways.

- **A mechanism refuses the violation.** The gate refuses a change that fails its checks.
- **A tripwire catches the literal and accidental case**, and is not a containment boundary
  against a deliberate one. A guard that reads a command's text, for example, refuses a
  mistyped destructive command but is defeated by a tool name computed when the command
  runs. A tripwire may also fail open, letting the call through when it cannot run.
- **A promise is kept by someone**, and nothing records or checks that it was kept.

The three fail differently. A working mechanism's failure is a refusal someone sees; a
tripwire's is a route it never covered; a promise's is silence.

## In common vocabulary

The three grades line up roughly with what security practice commonly calls preventive,
detective and administrative controls, and with the enforcement levels of policy-as-code
tools:

- **Mechanism, roughly a preventive or technical control.** HashiCorp Sentinel's
  hard-mandatory level (the policy must pass no matter what), an OPA Gatekeeper constraint
  whose action is deny, and a Kyverno policy set to Enforce, which blocks a resource that
  does not comply.
- **Tripwire, roughly a detective control, or a soft or advisory level.** Sentinel's
  soft-mandatory level (the policy must pass unless an override is given) and its advisory
  level (the policy may fail, with a warning), Kyverno's Audit (the violation is logged and
  the change allowed), and Gatekeeper's warn. The word is an old one in security: Tripwire
  began as an intrusion-detection tool in the 1990s, and its products detect and report
  changes to files and configuration.
- **Promise, roughly an administrative control**: a policy or procedure that no tool checks.

Two cautions. A tripwire here covers both a rule that only detects and one that blocks but
can be bypassed, which those tools split into two levels. And Gatekeeper's warn and dryrun
are rollout states, ways to test a constraint in a running cluster before enforcing it, for
a rule meant to become a mechanism; a tripwire here is meant to stay one.

## The worked example: the land review

In the system this page draws on, every land passes the declared checks and a fresh review
by an agent that did not write the change. The checks are a mechanism. The review is not:
nothing records or checks that it happened, so it is a promise the seat keeps. Nothing at
the code host enforces it either: there is no branch protection and no code-owner rule, and
any session's credential can push the trunk directly.

The system's answer is to say so in its own instructions, plainly, and to have each land's
message name the review that ran.

- **What the promise costs.** A skipped review leaves no trace. Nothing tells a reviewed
  land from an unreviewed one except the land message's own word.
- **What it still buys.** In one release, two defects passed the author's own checks and
  were caught only by the fresh reviewer.
- **Where it needs help.** A promise with no test cannot be checked by reverting the code
  and watching a test fail, so a reviewer of a change to the gate or a guard is briefed to
  read the change's stated promises against its list of tests.

## A second example: the human's read

The same split shows up at the code host. A required-review rule cannot bind when the author
and the only reviewer share one account, since a pull request's author cannot approve it,
and an administrator can bypass protection unless it is set not to. So a setup like that can
require the check, allow no bypass, and require no review; the human's read of a change is
then stated as a promise, not dressed up as a mechanism.

## Why

A rule that reads like a mechanism and is only a promise half-works without saying so, and a
mechanism that silently half-works is worse than one knowingly skipped. Naming the grade says
where the remaining risk sits. It also says which promises to convert: turning a discipline
into a structure the build checks is the overview's
[mechanical enforcement over habit](../start/overview.md#5-mechanical-enforcement-over-habit), and
the [rule-authoring chapter](../practice/rule-authoring-doctrine.md) hardens a rule only where it is
skipped.

## What it gives up

Writing a promise down as a promise admits the gap in public, and admits that the rule rests
on whoever keeps it. That is the point, but it means the rule is only as strong as that
keeper's discipline, with nothing behind it.

## When it does not apply

Not every promise should become a mechanism. A mechanism costs code, review and upkeep, and
with one operator and a rare failure the plain promise can be the right price; see
[size the ceremony to the change](size-the-ceremony.md). Even then the honest statement is
cheap: one line saying the rule is a promise, and who keeps it. The rules on that page are
themselves promises: the gate enforces none of them.

## Related

- [The gate is the product](gate-is-the-product.md): the mechanism this page measures the
  others against.
- [The threat model is careless agents](careless-agent-threat-model.md): why tripwires are
  accepted in place of a containment boundary.
- [Review stances](../practice/review-stances-doctrine.md): what to ask the reviewer whose read is the
  promise.
