---
title: Core Concepts
section: Learn
description: The smallest useful model of the Pkl language.
order: 20
---

# Core Concepts

## Modules

A module is the top-level unit. Top-level properties evaluate to an object
value; in this MoonBit implementation, import clauses are resolved through
`AnalysisSession`.

```pkl
module demo

name = "hawk"
age = 2
```

## Objects

Objects are named member collections. Member lookup works for both explicit
object literals and module results.

```pkl
bird = new {
  name = "hawk"
}

bird.name
```

## Constraints

The current implementation supports a focused numeric constraint slice,
including `isBetween`, `isPositive`, `isGreaterThan`, `isLessThan`, negation, and
plain-function predicate factories.

```pkl
const function above(n) = (x) -> x > n

class Service {
  replicas: Int(above(0))
}
```

## Imports

Source-backed imports are cached through `AnalysisSession`, which is where
incremental analysis and future typecheck cache behavior belong.
