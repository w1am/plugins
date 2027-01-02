---
name: autolearn
description: >-
  Use when the user corrects, rejects, or redoes work that a skill guided or should have guided, even if they don't
  mention the skill, or when asked to improve a skill.
argument-hint: '[skill] [what it gets wrong]'
---

Fix the output the user corrected, then propose changes to the skill behind it. Don't edit the skill.

1. Collect every correction in this conversation that applies to the skill. Stop if they're all one-off choices or
   project-specific facts.
2. Read the whole skill, its references, and any skill that depends on it.
3. Find the root cause, not the symptom. Keep asking why until the answer explains other mistakes too.
4. Redesign the skill from first principles. Define who uses the output, what makes it good, and what an agent gets
   wrong by default. Check every existing rule for regressions. Go back to step 3 if a change only handles this case.
5. Reply with the fixed output, then the skill's name, the root cause, and a list of every change, including rules to
   remove. List them all, even if your replies are normally short.
