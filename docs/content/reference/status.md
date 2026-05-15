---
title: Implementation Status
section: Reference
description: What works today and where compatibility is still thin.
order: 120
---

# Implementation Status

pkl-mbt is not a full replacement for Apple Pkl yet. The current port is most
useful as a pure MoonBit core for parser, evaluator, typechecker, and
incremental-analysis experiments.

| Area | Current Shape |
| --- | --- |
| Parser | Broad parser-fixture acceptance with some tolerant placeholders. |
| Interpreter | Arithmetic, objects, imports, collections, classes, calls, constraints, and PCF output for the implemented slice. |
| Typechecker | Primitive, nullable, collection, union, call, class, import, and numeric constrained annotation coverage. |
| Stdlib | Very small selected surface. |
| Renderers | PCF is available; JSON/YAML/plist/properties are future work. |

## Contract Sources

Use these files when implementation behavior and documentation need to agree:

- `specs/Spec.pkl`
- `specs/Test.pkl`
- `specs/Roadmap.pkl`
- `SPEC.md`

