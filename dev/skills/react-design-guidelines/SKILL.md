---
name: react-design-guidelines
description: React design guidelines for naming, Effects, purity, and Hooks. Use when reading or editing any .jsx or .tsx file, or a custom Hook.
paths:
  - "**/*.jsx"
  - "**/*.tsx"
  - "**/use*.js"
  - "**/use*.ts"
---

Ruthlessly align all React code with these guidelines.

Before you write or review React, read each reference below that covers what you're changing, and only those. Don't read
one again if you've already read it in this session.

## Naming

- [Identifiers](references/naming-identifiers.md): naming a variable, function, parameter, type, or constant
- [Components, Hooks, and handlers](references/naming-components-hooks-and-handlers.md): naming a component, Hook, event
  handler, or prop

## Effects

- [Effects](references/effects.md): adding, changing, or reviewing any `useEffect`, and what to write instead

## Rendering

- [Purity](references/purity.md): side effects while rendering, and changing props, state, or Hook arguments
- [Calling components and Hooks](references/calling-components-and-hooks.md): calling a component as a function, or
  passing a Hook around as a value
- [Hook placement](references/hook-placement.md): where a Hook can be called
