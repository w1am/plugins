---
name: ui-design-guidelines
description: >-
  Use when writing, editing, or reviewing any text a user can see or hear in an app, such as labels, buttons, messages,
  and aria-label text.
paths:
  - "**/*.ts"
  - "**/*.tsx"
  - "**/*.js"
  - "**/*.jsx"
---

Follow these guidelines for every word a user can see or hear, including `aria-label` text. If a line sounds like
someone explaining the screen out loud, rewrite it.

## Choosing the words

- Label a field with a noun phrase that names what it holds, not a question or a description.
- Name a choice, an event, or a status so that it makes sense alone in a list, without "it" or "its".
- Start a button with a verb that says what happens, and repeat that verb in its confirmation dialog.
- Use the standard UI term when there is one, such as timeout, threshold, or operator.
- Use "select" for choosing and "enter" for typing, not "pick", "tick", "click", or "type".
- Use one name for one thing everywhere. Before you write new text, search the app for the words it already uses.

## Writing messages

- Say what happened, then what the user can do about it. Don't blame the user or describe how the code works.
- Use helper text only for what the label can't say, such as a limit, a format, or a consequence.
- Use sentence case, contractions, and present tense. Leave the period off labels, titles, and buttons.

## Examples

| Don't write                   | Write                                   |
| ----------------------------- | --------------------------------------- |
| Its processing ends           | Processing ended                        |
| The time passes first         | Timed out                               |
| Longest time to wait          | Timeout                                 |
| How sure it must be (%)       | Confidence threshold (%)                |
| Pick a credential             | Select a credential                     |
| Gets nothing, key revoked     | Not receiving webhooks: API key revoked |
| What fits it, if it needs one | Optional                                |
| Take it out                   | Remove                                  |
