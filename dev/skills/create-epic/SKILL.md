---
name: create-epic
description: Use when asked to create an epic from an idea, for any repository.
argument-hint: '[the idea]'
---

Turn an idea into an epic, which is one feature or refactor with its own folder
in `{epics}`. Write only its `INTENT.md`, which records what the person wants.
Leave the code, the technical design, and the tickets to `create-ticket` and
the agents that build them.

Most product problems are already solved, so start from what recognized tools
do. Copy the simplest version that meets the need, and change it only where our
customers need something different. Design something new only when no tool has
an answer.

Epics live outside the repository, in one folder per repository. Run `tickets path` from the repo to get that folder,
which is `{epics}` here. Quote it in shell commands, and never create epics or tickets inside the repository.

If `tickets` isn't found, run it by its full path. It's `../../bin/tickets` from this skill's folder.

## Steps

1. Look in `{epics}` for an epic that already covers the idea. If it has open
   tickets or none at all, name it and stop.
2. List the product decisions the idea leaves open. For each one, search the web
   for what recognized tools do, and stop once a common answer is clear.
3. Settle every open decision with the person, through your tool for asking
   questions if you have one. Put the
   answer to copy first, name the tools that use it, and give the reason for any
   change to it.
4. Get the id from `tickets next-epic`.
5. Write `{epics}/EP-NNNN-{slug}/INTENT.md` from the template. The slug is a few
   words in kebab case, such as `scaffold-project`.
   - Keep the person's words, and use simple ones for the rest.
   - Include only what they said or agreed to. What a tool does is not a
     requirement until they agree to it.
   - If it has a sketch, follow this skill's `intent.md`.
6. Review it with the `review-clarity` skill.
7. Run `tickets check` from the repo, and fix what it reports
   until the epics are valid. If another epic took the same id, give yours the
   next one.
8. Run `tickets open EP-NNNN` to open the epic in VS Code for the person to read.

## Template

```markdown
---
id: EP-NNNN
title: Sentence case title
---

The idea in the person's own words, with anything they said about who it's for
and what it leaves out.
```
