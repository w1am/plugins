---
name: untangle
description: Use when code or a design feels more complicated than it should be.
argument-hint: '[low|medium|high] [path or component or "what feels complex"]'
disable-model-invocation: true
---

Find out why this code is complicated, and fix the cause. Usually the model is missing a concept, or the code enforces a
rule nobody needs. Fix that and several special cases go away at once. Don't just extract methods. That moves the
complexity somewhere else, and it doesn't count as a result.

The arguments are the target. If there are none, ask me what to look at.

An optional first argument sets how many subagents answer the questions in step 2. Default to `medium`.

- `low`: none
- `medium`: two, one for questions 1, 3, and 4, and one for 2 and 5
- `high`: one per question

## 1. Read the code

Read the target, the code that calls it and that it calls, and any docs, tickets, or contract that describe it. Don't
edit anything yet. Write down:

- Business rules the code enforces
- Long conditionals and special cases
- Flags that switch behavior
- Rules that repeat or contradict each other
- Logic that lives in the wrong place

## 2. Find the cause

Answer these five questions. If you're using subagents, start them in parallel, give each one the target and the
relevant code, and tell them to report findings only and not edit.

1. **What concept is missing?** Look for flags, enums, or conditionals that together stand for one type, status, or rule
   that has no name. Also look for words the team uses that never show up in the code.
2. **Which rules do we actually need?** List the rules the code enforces. For each one that adds complexity, find where
   it's written down, such as a doc, a ticket, or the contract. If it isn't written down, say it was assumed. Say who it
   helps, what they get from it, and whether they'd notice it. Flag rules that repeat, conflict, or never run.
3. **Which rules are in the wrong place?** Look for rules enforced in more than one place, or in the wrong layer or
   object.
4. **Which names are wrong?** Look for one concept with several names, one name for several concepts, and names that
   don't match what the business says.
5. **What do the tests pin down?** Separate the behavior they require from the behavior that's incidental.

## 3. Propose a fix

Pick the smallest model change that resolves the most findings. Show me:

- The current rules, and where they tangle
- The missing concept
- The simpler model, and why it fits
- The conditionals, duplication, and special cases it removes
- Each rule or feature to delete, who it was for, and what we lose
- Each doc, ticket, or contract that records a rule you want to drop or change
- What has to stay true

You can propose changing a written decision, but don't change it unless I agree. Stop here and wait for my answer.

## 4. Make the change

Once I agree, change the code, and update the affected docs, tickets, and contract in the same diff. Don't change any
behavior except the rules I agreed to drop. Follow the repo's rules for tests and commits.
