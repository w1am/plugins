---
name: create-glossary
description: Use when asked to create or update an epic's glossary, or when an epic's tickets or code need a name for a new idea, for any repository.
argument-hint: '[epic folder]'
---

An epic brings in ideas that have no name yet. Its `GLOSSARY.md` gives each one a single name, so that customers, the
tickets, and the code all mean the same thing by it.

The glossary sits beside the epic's `INTENT.md`, in `{epics}/{epic}`. Run `tickets path` from the repo to get `{epics}`,
which is outside the repository, and quote it in shell commands. If `tickets` isn't found, run it by its full path. It's
`../../bin/tickets` from this skill's folder.

## Steps

1. Pick the epic from the arguments, the ticket you're building, or this conversation. Otherwise ask which one.
2. Read its `INTENT.md`, its glossary, and any tickets, and list the ideas they rely on.
3. Search the code and the other epics' glossaries for each idea. One that already has a name keeps it and needs no row.
4. Name each idea that's left. Take the person's own word first, then the word recognized tools use. Ask when two words
   compete, and pick another word when the project already uses it for something else.
5. Save a row for each new name. Correct the rows whose meaning changed, and remove those whose idea is gone. With no
   rows to keep, there's no file.
6. Reply with each name you added, changed, or removed, and its meaning.

## Template

A row says what the code calls the idea, what customers see, what it is in one short phrase, and where the name comes
from. Line up the columns:

```markdown
| Term           | Customers see | Meaning                                  | Source                   |
|----------------|---------------|------------------------------------------|--------------------------|
| DiscountCode   | Discount code | A word a customer enters to pay less     | Shopify's discount codes |
| RedemptionHold | Not shown     | A code set aside while its order is paid | Beside StockHold         |
```
