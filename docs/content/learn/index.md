---
title: Getting Started
section: Learn
description: A guided route from first module to confident edits.
order: 10
---

# Getting Started

Start with a tiny module and keep one mental model in view: Pkl evaluates a
module into structured data, while types and constraints make that data safer to
change.

```pkl
name = "api"
port: Int(isBetween(1, 65535)) = 8080
tags = new Listing {
  "moonbit"
  "pkl"
}
```

## Learning Path

1. Read **Core Concepts** to understand values, modules, object bodies, and
   member lookup.
2. Move through examples with parser and evaluator output side by side.
3. Use **API Reference** when you need the MoonBit entry points.
4. Use **Language Spec** when you need exact syntax or semantic rules.
5. Check **Implementation Status** when a construct behaves differently from
   Apple Pkl.

## Run the Local CLI

```bash
moon run cmd/main --target native -- eval fixtures/cli.pkl
moon run cmd/main --target native -- check fixtures/cli.pkl
```

The CLI currently exposes `parse`, `check`, `eval`, and `parse-many`. Treat it as
an implementation probe while the port is still growing.

