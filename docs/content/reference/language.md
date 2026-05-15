---
title: Language Spec
section: Reference
description: Syntax and semantic rules separated from implementation notes.
order: 110
---

# Language Spec

This page is the reader-facing shape of the language contract. The executable
contract remains in `specs/Spec.pkl` and `specs/Test.pkl`.

## Expressions

The parser accepts integer arithmetic, booleans, strings, `null`, identifiers,
parentheses, object literals, collection literals, member access, calls,
lambdas, conditionals, imports, and a broad slice of upstream parser fixtures.

## Modules

Supported module-level forms include:

- `module` declarations
- `amends` and `extends` relations
- imports with aliases
- top-level properties
- `local` module bindings
- class, function, and typealias declarations for the implemented subset

## Types

Implemented typechecking covers primitive types, nullable types, generic
collections, union-style narrowing, class inheritance, imported class metadata,
and constrained annotations in the supported numeric slice.

## Compatibility Notes

The parser is intentionally ahead of the evaluator and typechecker. Some syntax
parses as tolerant or unsupported placeholders until semantic support lands.
Stdlib coverage is still narrow, with `pkl:math.maxInt32` and `pkl:test.catch`
available today.

