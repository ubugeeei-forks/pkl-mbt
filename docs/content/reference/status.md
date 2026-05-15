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

## Coverage Shape

| Layer | Strongest Today | Main Gap |
| --- | --- | --- |
| Parser | Upstream parser corpus parse-only acceptance | Some accepted syntax lowers to placeholders |
| Evaluator | Modules, objects, imports, collections, classes, callables, numeric constraints, PCF | Generators, broad stdlib, non-numeric constraints, additional renderers |
| Typechecker | Primitive, nullable, collections, unions, class/callable contracts, numeric constraints | Generics, String/Float/Regex constraints, deeper stdlib types |
| CLI | `parse`, `parse-many`, `check`, `eval` | format flag, test runner |
| Docs | Learning path, syntax, semantics, stdlib, API, compatibility | Examples should grow with each implemented spec slice |

## Roadmap Clusters

The roadmap is grouped by compatibility theme:

- renderer formats: JSON, YAML, properties, plist
- `pkl:base`, `pkl:math`, `pkl:reflect`, Regex, Duration, DataSize, Bytes
- object body `for`, `when`, hidden/local rendering behavior
- generic classes and functions
- String, Float, and collection-element constraints
- CLI format and test-runner expansion
- broader upstream fixture evaluation and gold-output diffs
