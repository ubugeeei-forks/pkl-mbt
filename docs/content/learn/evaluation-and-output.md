---
title: Evaluation and Output
section: Learn
description: Parse, check, eval, PCF rendering, and current output-format boundaries.
order: 70
---

# Evaluation and Output

Pkl evaluation turns a module into a structured value. The current MoonBit port
uses the same core through the CLI and the package API.

## Parse

```bash
moon run cmd/main --target native -- parse fixtures/cli.pkl
```

`parse` returns `ok` when the file builds a CST-backed syntax tree and reduced
program model without parse diagnostics.

`parse-many` is used by compatibility scripts to check many upstream parser
fixtures in one command.

```bash
moon run cmd/main --target native -- parse-many a.pkl b.pkl
```

## Check

```bash
moon run cmd/main --target native -- check fixtures/cli.pkl
```

`check` loads the file and its import graph, then prints the inferred module
type or diagnostics.

## Eval

```bash
moon run cmd/main --target native -- eval fixtures/cli.pkl
```

`eval` loads the same graph and prints PCF-style output.

```pkl
name = "hawk"
age = 2
```

## PCF Today

The current `render_value` entry point emits the canonical Pkl Configuration
Format shape for the implemented value graph:

- primitive `Int`, `Boolean`, `String`, and `Null`
- module-level object members
- nested objects
- listings
- mappings

Nested object/listing/mapping output follows the upstream PCF shape used by the
selected Apple Pkl smoke fixtures.

## Other Formats

JSON, YAML, plist, and Java properties output are roadmap work. The renderer
plan is intentionally separate from evaluation so the core value graph can stay
stable while output formats are added.

| Format | Status |
| --- | --- |
| PCF | Implemented for the current value graph |
| JSON | Roadmap, `PKL-072` |
| YAML | Roadmap, `PKL-073` |
| properties | Roadmap, `PKL-074` |
| plist | Not implemented |

## Diagnostics

Parse, typecheck, and evaluation diagnostics are plain messages today. The
parser still preserves source spans internally through the CST, so richer
editor-oriented diagnostics can be built without changing the public learning
model.

