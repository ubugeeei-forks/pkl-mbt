---
title: API Reference
section: Reference
description: The public MoonBit entry points exposed by pkl-mbt.
order: 100
---

# API Reference

The public package surface is intentionally small. It is optimized for tests,
CLI use, and future editor integrations.

## Parsing

```moonbit
let parsed = @pkl.parse_source("1 + 2")
```

`parse_source` returns diagnostics, a CST-backed root node, and a reduced
semantic program model.

## Evaluation

```moonbit
let value = @pkl.eval_source("name = \"hawk\"")
```

`eval_source` evaluates the implemented subset and returns either `EvalOk` or
`EvalError`.

## Typechecking

```moonbit
let result = @pkl.typecheck_source("name: String = \"hawk\"")
```

`typecheck_source` validates primitive annotations, selected constrained
annotations, object members, calls, classes, and imports for the current slice.

## Analysis Session

```moonbit
let session = @pkl.AnalysisSession::new()
session.set_source("main.pkl", "import \"base.pkl\" as base\nbase.name")
```

`AnalysisSession` is the boundary for source graphs, import resolution, cached
typechecking, and cached evaluation.

## Renderers

`render_value` currently emits PCF-style output for primitives, nested objects,
listings, and mappings. JSON, YAML, plist, and properties renderers are tracked
as future compatibility work.

