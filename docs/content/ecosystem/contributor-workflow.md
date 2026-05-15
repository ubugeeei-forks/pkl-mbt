---
title: Contributor Workflow
section: Ecosystem
description: How to update parser, evaluator, typechecker, docs, specs, and generated output together.
order: 220
---

# Contributor Workflow

This project is easiest to keep correct when each change updates its contract,
implementation, and documentation together.

## Change Shape

For a language feature, update in this order:

1. Add or update a pkspec scenario.
2. Add parser/evaluator/typechecker tests.
3. Implement the smallest supported slice.
4. Update docs for the Pkl model and current boundary.
5. Regenerate generated outputs.

This keeps docs from becoming a wishlist detached from executable behavior.

## Commands

These commands are for contributors to this MoonBit implementation. They are not
the Pkl language installation path.

```bash
moon fmt
moon check --deny-warn --target js
moon test --target js
moon check --deny-warn --target native
moon test --target native
moon info
```

`pkf` wraps the repository task graph from `Taskfile.pkl`. It is convenient for
this project, but it is not an official Pkl tool:

```bash
pkf run ci
pkf run release-check
pkf run docs
pkf run docs-check
```

## Documentation Updates

When behavior changes, update at least one page in each affected area:

- Learn page for the reader workflow
- Reference page for exact syntax or semantics
- Implementation Status for compatibility boundaries
- Compatibility or Upstream Fixtures when the change is fixture-driven

## Generated Docs

The static site is checked in under `docs/dist`.

```bash
moon run docsgen/main --target js -- docs/content docs/dist
moon run docsserve/main --target native -- docs/dist 4173
```

Do not edit `docs/dist` by hand. Change Markdown or `docsgen`, then regenerate.

## Commit Hygiene

Keep commits reviewable:

- one concept per commit
- conventional commit messages
- no unrelated formatting churn
- generated files committed with the source change that produced them

The branch should tell a reviewer which contract changed and how the docs follow
that change.
