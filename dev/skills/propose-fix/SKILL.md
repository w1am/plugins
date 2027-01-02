---
name: propose-fix
description: >-
  Use when asked how to fix or address a bug, gap, or design problem, what its root cause is, or whether a fix fits the
  design, before any code changes.
argument-hint: '[the problem]'
---

Propose one fix that the person can approve without reading the code. Without arguments, the problem is the one this
conversation is about. Don't change any code until they agree.

## Find the fix

Do all of this before you reply. A fix suggested from memory usually changes once you read the code, and then the person
can't tell which version to trust.

1. Read the code where the problem shows up, and follow it back to the decision that causes it.
2. Look for other ways to reach the same problem, such as a restart, a retry, or a record that's already in the bad
   state. The fix has to cover them too.
3. Read how the design handles similar cases, and what depends on the part you'd change. A fix that makes one case work
   differently from all the others is probably in the wrong place.
4. Compare the possible fixes, including one that prevents the problem earlier. Pick the simplest one that covers every
   case from step 2.

## Explain it

Use plain words and one real example, in this order:

1. **Context:** what the product does today, up to the moment it goes wrong.
2. **Problem:** what goes wrong next, and who it hurts.
3. **Cause:** the decision in the code or the design that allows it. Say so if you haven't confirmed it.
4. **Fix:** what people will see instead, and anything they lose.
5. **Rejected:** the closest alternative, and why it's worse.

In a short reply, give each part one sentence or less, but never skip the context or the problem. End by asking whether
to build it.

## When they push back

Check their idea against the code as seriously as your own. If it's better, switch to it. If it isn't, name the case
where it fails. When you change your mind, say what you got wrong.
