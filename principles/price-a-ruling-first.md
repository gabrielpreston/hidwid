> **Draft, pending the author's read.**

# Price a ruling before you build it

> **In one line.** When a design pass shows that a decision costs a change to the gate or a
> large piece of work, take the numbers back to whoever made it before anyone builds it.

Terms used here: a **ruling** is a decision the **operator**, the one human who owns the
project, has made on a design question; the **seat** is the lead agent session, which
dispatches the other agents and runs the lands; the **gate** is the automated check that
decides whether a change may land; to **land** a change is to merge it into the shared trunk.

## The idea

The operator is brought in for design decisions, and agents build to the rulings that come
back. A ruling can be made before its design is worked out, so its cost may surface only
later, in the design pass.

The rule: when a design pass shows that a ruling costs a change to the gate, or a large piece
of work (more than two child work items, say), the seat comes back to the operator with one
question and the numbers, before any build starts. The numbers are lines of change, review
rounds, and any new promises the seat would have to keep. A brief that says not to reopen a
ruling never stops the seat from pricing one. Pricing is not reopening: the operator may
confirm the ruling unchanged, now knowing what it costs.

## The smallest design, beside the strongest alternative

Every design names the smallest design that meets the ask as stated, and what it gives up,
beside its strongest alternative. A general working habit already asks for the strongest
alternative, and why it loses, before settling on any approach. In one audit, though, every
design's strongest alternative was a bigger or sideways design, never a smaller one, so the
cheap option was never on the table. Naming the smallest design puts it there.

## The incident

A large design grew to eight child work items with no attack pass. One child was built at its
ruling's full strength, about 2,000 lines, before anyone brought the operator the price. A
later audit named a cheaper path of about five lines.

## Prices run low

A price is an estimate, and in one project they ran low. One change was priced at about
1,600 lines, plus or minus 30 percent, for the whole of it; its first two steps alone added
about 2,200 lines, against about 850 priced for them. About half of that was tests and long
doc comments.

- Quote the raw estimate with a range above it, and price bottom-up, file by file.
- Record priced against actual when the work closes, so the multiplier stays measured.
- A cost number that a gate is about to be designed around needs a measured command behind
  it, not an estimate inherited from earlier work.

## Why

A price that is far low means the operator rules on the wrong number: in that change the
operator chose between options by their prices. Building first and pricing afterwards spends
the cost before anyone has chosen to pay it. A choice put to the operator comes with a short
brief, the problem, the goal and what each option costs, so that it can be answered at a
glance.

## What it gives up

Each ruling that grows costs a round trip to the operator, and the operator's attention. The
price is still only an estimate, so the operator decides on a number that may be wrong in a
known direction.

## When it does not apply

A ruling whose design pass shows neither a change to the gate nor a large piece of work
needs no pricing round: the trigger is that category, not a surprise. The price informs the
ruling and never replaces it; the operator still decides. And like the other rules for sizing
ceremony, this one is a promise the seat keeps, not a mechanism
([promises versus mechanisms](promises-and-mechanisms.md)).

## Related

- [Size the ceremony to the change](size-the-ceremony.md): the rules this one sits among.
- [Measurement discipline](../measurement-discipline-doctrine.md): verifying a number before
  a decision rests on it.
- [Directing craft](../directing-craft-doctrine.md): the human side of directing the agents
  that bring the price back.
