---
title: Standard Library
section: Reference
description: Current pkl: module support and roadmap boundaries for stdlib compatibility.
order: 125
---

# Standard Library

Apple Pkl's standard library is large. This MoonBit port intentionally exposes a
small `pkl:` surface today and tracks the rest as explicit compatibility work.

## Current Surface

| Module | Status |
| --- | --- |
| `pkl:math` | `maxInt32` is available |
| `pkl:test` | targeted `catch` flow for upstream constraint fixtures |
| `pkl:base` | language primitives exist, broad instance methods are not complete |
| `pkl:reflect` | roadmap |
| `pkl:json`, `pkl:yaml`, `pkl:xml` | roadmap / not implemented |

## `pkl:math`

The resolver recognizes `pkl:math` for the implemented `maxInt32` path.

```pkl
import "pkl:math" as math

max = math.maxInt32
```

Math functions such as `min`, `max`, `abs`, `sqrt`, `pow`, `ceil`, `floor`, and
`round` are roadmap work.

## `pkl:test`

`pkl:test.catch` is supported narrowly enough for selected upstream constraint
fixtures that need to observe rejected object construction.

This should not be treated as a complete test-runner implementation. A CLI test
command and broader `pkl:test` behavior are roadmap work.

## Base Methods

The language core supports primitive values and explicit collection values, but
most `pkl:base` instance methods remain open:

| Area | Examples |
| --- | --- |
| Listing | `length`, `map`, `filter`, `fold`, `join`, `reverse` |
| Mapping | `keys`, `values`, `containsKey`, `getOrNull` |
| String | `length`, `split`, `replaceAll`, `contains`, `startsWith` |
| Int / Float | `abs`, `toString`, `toFloat`, numeric projections |

Document examples should avoid relying on these methods until the corresponding
roadmap slices are implemented.

## I/O Built-ins

`read`, `read?`, `trace`, and `throw` are not complete. They are intentionally
tracked as an architectural slice because `read()` introduces a sandbox policy:
file, env, and property access must be decided before the evaluator exposes it.

## Data Types

Regex, Duration, DataSize, and Bytes are also roadmap work. The parser can be
ahead of semantic support, so the status page is the authority for whether a
stdlib feature is usable today.

