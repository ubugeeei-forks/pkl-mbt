---
title: Tooling
section: Ecosystem
description: Build, test, and documentation commands for contributors.
order: 200
---

# Tooling

This page is repository maintenance material. The Learn path uses the official
`pkl` CLI; `pkf` and `moon` are implementation tools for this MoonBit port, not
Pkl installation requirements.

This repository keeps task orchestration in `Taskfile.pkl`.

```bash
pkf run ci
pkf run release-check
pkf run docs
pkf run docs-serve
```

## MoonBit

Use raw `moon` commands when working on the implementation itself or when the
task runner is unavailable.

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
pkf run docs-serve
```

`docs-serve` is a native MoonBit file server built on `moonbitlang/async`.
Use the raw command when pkfire is unavailable, or change the last argument when
port `4173` is already in use:

```bash
moon run docsserve/main --target native -- docs/dist 4173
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
