---
title: pkl-mbt
section: Overview
description: Unofficial documentation for the MoonBit port of Pkl.
order: 1
---

# pkl-mbt

> This is an unofficial documentation site for the MoonBit port. It is not the
> official Apple Pkl documentation.

The site is organized around three reader jobs:

- **Learn Pkl**: start with the language model, then move into modules, collections, constraints, imports, and rendering.
- **API Reference**: find the implemented parser, interpreter, typechecker, and analysis-session entry points exposed by the MoonBit package.
- **Language Spec**: separate the Pkl language contract from implementation status so readers can tell what is supported today.

## Why This Structure

The original Pkl docs mix learning material, reference material, and package API
surfaces in ways that make it hard to choose a path. This version keeps the
learning flow linear, keeps API pages scannable, and treats language rules as a
contract that can be checked against implementation slices.

## Current Focus

pkl-mbt is a pure MoonBit implementation of the parser, interpreter, and
typechecker for Apple's Pkl language. The documentation mirrors that reality:
it teaches the working subset first and marks compatibility gaps instead of
pretending the implementation is already complete.
