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

- **Learn Pkl**: start with the language model, then move into modules, collections, constraints, imports, and rendering.
- **API Reference**: map the parser, interpreter, typechecker, and analysis-session entry points exposed by this MoonBit implementation.
- **Language Spec**: separate the Pkl language contract from implementation status so readers can tell what is supported today.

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
