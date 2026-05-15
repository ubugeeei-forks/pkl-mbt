---
title: Tooling
section: Ecosystem
description: Build, test, and documentation commands for contributors.
order: 200
---

# Tooling

This repository keeps task orchestration in `Taskfile.pkl`.

```bash
pkf run ci
pkf run release-check
pkf run docs
```

## MoonBit

```bash
moon fmt
moon check --deny-warn --target js
moon test --target js
moon info
```

## pkspec

```bash
pkspec exec -f specs/Test.pkl
pkspec spec --check specs/Spec.pkl specs/Test.pkl
```

## Documentation

The docs source lives in Markdown under `docs/content`. The static site is
pre-rendered into `docs/dist` by `docsgen`, which uses `mizchi/markdown` for the
Markdown-to-HTML step.

```bash
pkf run docs
pkf run docs-check
```

## Coverage Discipline

When a pkspec slice changes user-facing behavior, update the docs in the same
branch:

- Learn pages for workflow-level behavior
- Reference pages for syntax, semantics, API, and stdlib shape
- Implementation Status for compatibility boundaries
- Compatibility for upstream fixture and roadmap changes

This keeps documentation tied to executable contracts instead of drifting into a
parallel narrative.
