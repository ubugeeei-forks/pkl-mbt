---
title: Pkl
section: Overview
description: Unofficial documentation for the Pkl language.
order: 1
---

# Pkl

> This is an unofficial documentation site for the Pkl language. It is not the
> official Apple Pkl documentation.

The site is organized around three reader jobs:

- **Learn Pkl**: move from module shape to objects, collections, types,
  constraints, imports, evaluation, and output.
- **API Reference**: map the parser, evaluator, typechecker, renderer, CLI, and
  analysis-session entry points exposed by this MoonBit implementation.
- **Language Spec**: separate syntax, semantics, standard library expectations,
  and implementation status so readers can tell what is Pkl and what is port
  maturity.

## Why This Structure

The original Pkl docs mix learning material, reference material, and implementation
surfaces in ways that make it hard to choose a path. This version keeps the
learning flow linear, keeps API pages scannable, and treats language rules as a
contract that can be checked against implementation slices.

## Current Focus

This site treats Pkl as the primary subject and the MoonBit port as the current
implementation lens. It teaches the language model first, then marks
compatibility gaps and package entry points where the implementation still
matters.

## Map

- **Getting Started**: the shortest route from a first module to local CLI use.
- **Modules and Imports**: module declarations, `amends`, `extends`, aliases,
  source graphs, and cache boundaries.
- **Objects and Collections**: object bodies, member lookup, listings, mappings,
  amendments, and rendering shape.
- **Types and Constraints**: primitive annotations, nullable types, collection
  generics, unions, classes, callable annotations, and numeric constraints.
- **Language Spec**: syntax map, semantic model, compatibility boundary, and
  pointers to the executable pkspec contract.
- **Standard Library**: current `pkl:` support and the roadmap for `pkl:base`,
  `pkl:math`, `pkl:reflect`, `pkl:test`, and I/O-adjacent built-ins.
