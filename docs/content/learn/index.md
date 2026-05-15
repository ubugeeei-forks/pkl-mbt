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

1. Read **Core Concepts** to understand modules, values, object bodies, and
   member lookup.
2. Read **Modules and Imports** before splitting a configuration across files.
3. Read **Objects and Collections** when you need nested output, listings,
   mappings, or amendments.
4. Read **Types and Constraints** before relying on class contracts, callable
   signatures, nullable values, unions, or numeric predicates.
5. Read **Evaluation and Output** to understand `parse`, `check`, `eval`, PCF,
   and current renderer gaps.
6. Use **Language Spec** and **Implementation Status** when a construct behaves
   differently from Apple Pkl.

## Run the Local CLI

```bash
moon run cmd/main --target native -- eval fixtures/cli.pkl
moon run cmd/main --target native -- check fixtures/cli.pkl
```

The CLI currently exposes `parse`, `check`, `eval`, and `parse-many`. Treat it as
an implementation probe while the port is still growing.

## What to Read Next

| Need | Page |
| --- | --- |
| "What is a module?" | Modules and Imports |
| "How do nested values render?" | Objects and Collections |
| "Which annotations are enforced?" | Types and Constraints |
| "Which command should I run?" | Evaluation and Output |
| "Is this Apple Pkl compatible yet?" | Compatibility |
