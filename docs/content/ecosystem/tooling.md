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

