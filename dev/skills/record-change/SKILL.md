---
name: record-change
description: Use after changing business logic that a finished ticket describes, or when asked to record such a change.
argument-hint: '[the change or epic folder]'
---

Log the business logic we changed after an epic's tickets were done in `CHANGES.md`, next to its `INTENT.md`. Anyone who
reads the epic and this file should know how the product works today and why.

Run `tickets path` from the repo to find the epics folder. Take the changes from what I name or this conversation. To
catch up on a whole epic, read the commits since its tickets were done, and anything uncommitted.

Skip a change if the finished tickets are still right without it, or if another ticket asked for it.

Give each change its own entry, newest first, in plain words without code. If you don't know why we changed it, ask me.
When a logged rule changes again, update its entry. Leave the finished tickets as they are.

Run `tickets check` at the end, and show me what you logged.

## Template

Always use this format, and add nothing else to the file:

```markdown
## <date>: <title>

**Ticket:** <ticket-id>

**Before:** <how it worked>

**Why:** <what made us change it>

**Now:** <how it works today>
```
