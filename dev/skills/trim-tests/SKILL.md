---
name: trim-tests
description: Use when asked to trim or simplify a test suite.
argument-hint: '[test project or folder]'
---

Cut the suite, or the part named in the arguments, down to one end-to-end test for each promise customers rely on. The
repository's own test rules win over this skill. Read each test's body, since names mislead. Keep a test when breaking its
promise would lose or leak data, cost money, or stop the product's main job. Merge tests that make the same promise, rewrite
ones that check internals, and delete the rest. Don't merge unrelated promises, and keep one test for each provider that has
its own code.
