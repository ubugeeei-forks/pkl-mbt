---
title: Semantics Reference
section: Reference
description: Evaluation, typechecking, imports, constraints, and renderer semantics.
order: 115
---

# Semantics Reference

This page describes how the current MoonBit implementation interprets Pkl source.
It is written as a contract map, not as a tutorial.

## Module Evaluation

A module evaluates to an object value made from exported top-level properties.
Module-level `local` bindings participate in expressions but do not render as
members.

Forward references between module properties are supported for the implemented
subset.

## Imports

Import declarations and `import("...")` expressions resolve through the
`AnalysisSession` source graph. Relative paths are resolved from the importing
path; `pkl:` URIs are handled by the built-in resolver.

Cycles and missing sources produce diagnostics instead of silently falling back.

## Objects

Object values store named members. Member lookup works for module objects,
explicit object literals, typed objects, and object amendments in the supported
slice.

Amendments start from a base object and merge override members.

## Classes

Class declarations create object contracts. The implementation supports:

- class properties
- property defaults
- typed object expressions
- inheritance for the implemented subset
- method declarations and calls
- method parameter and return annotations

Generic classes, deeper external class behavior, and broader standard-library
type integration are still roadmap items.

## Callables

Function declarations and lambda expressions evaluate with argument bindings.
Callable values preserve lexical captures for scalar, object, and callable
bindings.

Parameter annotations and return annotations are checked at call boundaries for
the implemented primitive, union, alias, and numeric constraint subset.

## Typechecking

The typechecker covers:

- primitive annotations
- nullable annotations
- collection generics
- union types
- `is` guard narrowing
- null guard narrowing
- class property contracts
- callable parameter and return contracts
- imported class metadata
- selected constrained annotations

The parser can accept syntax that the typechecker reduces or rejects later.

## Constraints

Numeric constrained annotations are enforced during typechecking and evaluation
for supported value, object member, class property, callable parameter, and
callable return paths.

String, Float, Regex, and collection-element constraint propagation are planned
but not complete.

## Rendering

`render_value` emits PCF for the current runtime value graph. It treats a
top-level object as a module and renders nested objects as Pkl blocks.

Output formats other than PCF should not be documented as available until their
roadmap slices land.

