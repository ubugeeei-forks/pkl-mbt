---
title: Getting Started
section: Learn
description: Install the local toolchain, run a module, then choose a learning path.
order: 10
---

# Getting Started

Install the MoonBit implementation first. This site is an unofficial Pkl
language guide, so the first practical step is getting the local port and docs
running before studying syntax in isolation.

## Installation

### 1. Install MoonBit

Use the MoonBit toolchain expected by this repository. The automated setup uses
the official Unix installer:

```bash
curl -fsSL https://cli.moonbitlang.com/install/unix.sh | bash
```

Open a fresh shell and confirm the compiler is available:

```bash
moon version
```

### 2. Clone the Repository

```bash
git clone git@github.com:ubugeeei-forks/pkl-mbt.git
cd pkl-mbt
moon update
```

### 3. Check the Implementation

Run the core MoonBit checks before trusting examples or generated docs:

```bash
moon fmt
moon check --deny-warn --target js
moon test --target js
```

### 4. Build and Serve the Docs

Generate the static site from Markdown, then serve the pre-rendered output:

```bash
moon run docsgen/main --target js -- docs/content docs/dist
moon run docsserve/main --target native -- docs/dist 4173
```

If you have `pkf`, the same flow is available through the project taskfile:

```bash
pkf run docs
pkf run docs-serve
```

Open `http://127.0.0.1:4173/learn/index.html` for this page, or
`http://127.0.0.1:4173/index.html` for the full documentation map.

## First Module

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
