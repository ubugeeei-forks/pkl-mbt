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
3. Read **Authoring Templates** before designing base modules and environment
   overlays.
4. Read **Objects and Collections** when you need nested output, listings,
   mappings, or amendments.
5. Read **Functions and Control Flow** when derived values start to repeat.
6. Read **Types and Constraints** before relying on class contracts, callable
   signatures, nullable values, unions, or numeric predicates.
7. Read **Classes and Methods** when object contracts need defaults,
   inheritance, or behavior.
8. Read **Constraints in Practice** before turning validation into reusable
   rules.
9. Read **Evaluation and Output** to understand `parse`, `check`, `eval`, PCF,
   and current renderer gaps.
10. Read **Debugging and Diagnostics** when a module parses but does not check,
    evaluate, or render as expected.
11. Use **Language Spec** and **Implementation Status** when a construct
    behaves differently from Apple Pkl.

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
| "How should I make reusable config?" | Authoring Templates |
| "How do nested values render?" | Objects and Collections |
| "Where should I put derived logic?" | Functions and Control Flow |
| "Which annotations are enforced?" | Types and Constraints |
| "How do I model an object contract?" | Classes and Methods |
| "How do I make constraints reusable?" | Constraints in Practice |
| "Which command should I run?" | Evaluation and Output |
| "How do I debug a failing module?" | Debugging and Diagnostics |
| "Is this Apple Pkl compatible yet?" | Compatibility |
