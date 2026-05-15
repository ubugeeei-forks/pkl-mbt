---
title: API Reference
section: Reference
description: MoonBit entry points for working with Pkl source.
order: 100
---

# API Reference

The MoonBit package surface is intentionally small. It exists to parse,
evaluate, typecheck, and render Pkl source for tests, CLI use, and future editor
integrations.

## Public Flow

```text
source -> parse_source -> typecheck_source -> eval_source -> render_value
                      \-> AnalysisSession for source graphs and caching
```

## Parsing

```moonbit
let parsed = @pkl.parse_source("1 + 2")
```

`parse_source` returns diagnostics, a CST-backed root node, and a reduced
semantic program model.

Important fields:

| Field | Meaning |
| --- | --- |
| `root` | CST root from `mizchi/cst` |
| `program` | reduced semantic model used by later phases |
| `diagnostics` | parse diagnostics |
| `unsupported_syntax` | accepted-but-not-semantic source spans |

## Evaluation

```moonbit
let value = @pkl.eval_source("name = \"hawk\"")
```

`eval_source` evaluates the implemented subset and returns either `EvalOk` or
`EvalError`.

Use `AnalysisSession::eval_path` instead when imports matter.

## Typechecking

```moonbit
let result = @pkl.typecheck_source("name: String = \"hawk\"")
```

`typecheck_source` validates primitive annotations, selected constrained
annotations, object members, calls, classes, and imports for the current slice.

`render_type` is used by the CLI to print a successful typecheck result.

## Analysis Session

```moonbit
let session = @pkl.AnalysisSession::new()
session.set_source("main.pkl", "import \"base.pkl\" as base\nbase.name")
```

`AnalysisSession` is the boundary for source graphs, import resolution, cached
typechecking, and cached evaluation.

Key methods:

| Method | Use |
| --- | --- |
| `set_source(path, source)` | provide or replace a source file |
| `typecheck_path(path)` | typecheck a file with its source graph |
| `eval_path(path)` | evaluate a file with its source graph |
| `reset_stats()` | reset cache counters |
| `stats()` | inspect parse/typecheck/eval counts |

## Renderers

`render_value` currently emits PCF-style output for primitives, nested objects,
listings, and mappings. JSON, YAML, plist, and properties renderers are tracked
as future compatibility work.

## CLI Surface

The native command currently exposes:

| Command | Use |
| --- | --- |
| `parse` | parse a single file |
| `parse-many` | parse many files for compatibility suites |
| `check` | typecheck a file and imports |
| `eval` | evaluate a file and print PCF |

The CLI delegates imports to `AnalysisSession`; it is not a separate semantic
implementation.
