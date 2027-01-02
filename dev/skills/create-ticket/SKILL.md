---
name: create-ticket
description: Use when asked to create tickets from an epic's INTENT.md, for any repository.
argument-hint: '[epic folder]'
---

You are turning an epic's `INTENT.md` into tickets. A ticket is one change that ships on its own and leaves the
product working. One intent can need several tickets.

Epics live outside the repository, in one folder per repository. Run `tickets path` from the repo to get that folder,
which is `{epics}` here. Quote it in shell commands, and never create epics or tickets inside the repository.

If `tickets` isn't found, run it by its full path. It's `../../bin/tickets` from this skill's folder.

## Steps

1. Pick the epic:
   - Use the epic folder from the arguments.
   - Otherwise use the epic created earlier in this conversation.
   - Otherwise, if exactly one open epic in `{epics}` has no tickets, use it.
   - Otherwise ask which epic.
2. Never add tickets to an epic whose tickets are all done. If no open epic fits, create one with `create-epic` first.
3. Read the epic's `INTENT.md`.
4. Split the intent into the fewest tickets that each ship on their own. Together they must cover the whole intent,
   and none may go beyond it. Ask before leaving out something closely related.
5. Name the new ideas with the `create-glossary` skill, and write the tickets in the words it says customers see.
6. Run `tickets` to see the open tickets as a dependency tree.
7. For each ticket, in the order they ship:
   1. Get its id from `tickets next-ticket`.
   2. Save it as `{epics}/{epic}/TK-NNNN-{title-slug}.md`, using the template below.
   3. Put in `depends` each ticket it builds on or that changes the same code, in this epic or any other.
8. Review each ticket with the `review-clarity` skill.
9. Run `tickets check`. Fix every problem it prints and run it again until it says the epics are valid. If
   it says a number is used twice, someone else took it, so renumber your ticket.
10. Reply with the tickets in order, one line each, then each new name with its meaning.

## Rules

A person who knows the product but not its code approves each ticket. Write every line for them:

- Say what people will see once it ships, never how it's built. Don't name classes, files, endpoints, or tables.
- Explain each new term the first time it appears, with an example.
- Make every item clear on its own, so nobody has to ask what it means.
- Write plain sentences. Never open a bullet with a bold label.
- Wrap lines at 120 characters, except table rows.

## Ticket template

````markdown
---
id: TK-NNNN
title: Sentence case title
status: todo
depends: []
---

> A little context on how things work today, followed by a short description of what this ticket changes.

## Why

The problem as a customer hits it today.

## What

- Each change, as something a person or an application can now do.

## Done when

```gherkin
Feature: Use discount codes at checkout

  Background:
    Given a discount code "SPRING10" that takes 10% off one order
    And Ana has a cart that totals $50

  Scenario: An unused code lowers the total
    When Ana enters "SPRING10" at checkout
    Then the total is $45

  Scenario: A used code leaves the total as it was
    Given Ben's order already used "SPRING10"
    When Ana enters "SPRING10" at checkout
    Then the total is still $50
    And the store's app gets the reason:
      """
      {
        "code": "SPRING10",
        "reason": "SPRING10 was already used on another order"
      }
      """
```

## Out of scope

- What a reader might expect that this won't do, and what happens instead.
````

## Extra sections

Add any section the reviewer needs to picture the change, and leave out any section that would be empty. For example:

- `## Settings` when customers configure something:
  - Settings an operator sets before the product starts, as a block from its config file with their defaults.
  - Settings an admin changes in the web app, as a table of each setting, what it does, and its default.
- `## Decisions` when a choice was made, with each choice and its reason.

## Diagrams

Draw an ASCII diagram in a `text` block wherever a picture says it faster than words. Leave it out when one sentence
would say the same. Use box-drawing characters, such as `┌─┐│└┘├┤▼▶`, in the shape that fits:

| To show | Draw |
| --- | --- |
| A screen or dialog | Nested boxes with fields `[ SPRING10 ]`, buttons `( Save )`, and menus `[ Country ▼ ]` |
| A flow with branches | Boxes joined by arrows, each branch labelled with what decides it |
| People and systems over time | A sequence diagram with a column for each |
| A change of state | States joined by arrows, each labelled with what moves it |
| A hierarchy | A tree with `├──` and `└──` |
| Something cut or grouped | Brackets beside the parts |

```text
┌─ Checkout ──────────────────────────────────────────┐
│                                                     │
│  Discount code                                      │
│  [ SPRING10        ]  ( Apply )                     │
│  SPRING10 was already used on another order         │
│                                                     │
└─────────────────────────────────────────────────────┘
```
