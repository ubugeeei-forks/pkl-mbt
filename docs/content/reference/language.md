---
title: Language Spec
section: Reference
description: Syntax and semantic rules separated from implementation notes.
order: 110
---

# Language Spec

This page is the reader-facing shape of the language contract. The executable
contract remains in `specs/Spec.pkl` and `specs/Test.pkl`.

## Syntax Map

Use **Syntax Reference** for the compact grammar map. The high-level shape is:

- modules: declarations, imports, relations, bindings, and declarations
- module system: source graphs, `pkl:` built-ins, cache boundaries, and
  relation failures
- expressions: literals, access, calls, lambdas, conditionals, operators, and
  object construction
- object bodies: properties, shorthand object members, listings, mappings, and
  amendments
- types: primitives, nullable types, collections, unions, aliases, classes, and
  constrained annotations

## Expressions

The parser accepts integer arithmetic, booleans, strings, `null`, identifiers,
parentheses, object literals, collection literals, member access, calls,
lambdas, conditionals, imports, and a broad slice of upstream parser fixtures.
Use **Operators Reference** for precedence and narrowing behavior.

## Modules

Supported module-level forms include:

- `module` declarations
- `amends` and `extends` relations
- imports with aliases
- top-level properties
- `local` module bindings
- class, function, and typealias declarations for the implemented subset

Use **Module System Reference** for import resolution, source graph semantics,
`amends`, `extends`, and the `AnalysisSession` cache boundary.

## Types

Implemented typechecking covers primitive types, nullable types, generic
collections, union-style narrowing, class inheritance, imported class metadata,
and constrained annotations in the supported numeric slice.

## Semantic Model

Pkl evaluation produces a structured module value. This implementation models
that value graph with runtime values for primitives, objects, listings, mappings,
classes, and callables.

The typechecker runs over the parsed program before evaluation and reports
diagnostics for mismatched annotations, missing members, invalid callable calls,
and supported constraint failures.

`AnalysisSession` ties semantics to a source graph: imported modules are parsed,
typechecked, cached, and evaluated through ripple-backed queries.

## Standard Library

The standard library surface is deliberately narrow today. `pkl:math.maxInt32`
and a targeted `pkl:test.catch` flow are available; broad `pkl:base`,
`pkl:reflect`, Regex, Duration, DataSize, Bytes, and I/O built-ins are roadmap
work.

## Output Model

Evaluation output is PCF today. JSON, YAML, plist, and properties should be
treated as planned renderers, not available features. Use **Output Formats** for
the renderer-specific roadmap and compatibility rules.

## Diagnostics

Diagnostics are grouped by stage: parse, unsupported syntax, typecheck,
evaluation, and renderer. Use **Diagnostics Reference** for the failure model and
editor-integration direction.

## Compatibility Boundary

The docs use three labels in prose:

- **Pkl model**: the language concept readers should learn.
- **Current implementation**: what this MoonBit port can parse, check, evaluate,
  or render now.
- **Roadmap**: behavior tracked in `specs/Roadmap.pkl` but not yet supported.

The parser can accept syntax that later semantic layers do not fully support.
That is intentional, but every user-facing page should make the boundary clear.

## Compatibility Notes

The parser is intentionally ahead of the evaluator and typechecker. Some syntax
parses as tolerant or unsupported placeholders until semantic support lands.
Stdlib coverage is still narrow, with `pkl:math.maxInt32` and `pkl:test.catch`
available today.
