---
title: Debugging and Diagnostics
section: Learn
description: How to reduce broken Pkl modules, inspect parser/typechecker/evaluator stages, and read current diagnostics.
order: 75
---

# Debugging and Diagnostics

When a Pkl module fails, first decide which stage failed: parse, typecheck,
evaluation, import resolution, or rendering.

## Stage the Failure

Run the narrowest command first.

```bash
moon run cmd/main --target native -- parse fixtures/cli.pkl
moon run cmd/main --target native -- check fixtures/cli.pkl
moon run cmd/main --target native -- eval fixtures/cli.pkl
```

If `parse` fails, later stages are not meaningful. If `check` fails but `parse`
passes, the syntax is accepted but the semantic contract is not.

## Reduce the Module

Keep the smallest file that still fails.

```pkl
class Service {
  port: Int(isBetween(1, 65535))
}

service: Service = new Service {
  port = 70000
}
```

A small repro helps decide whether the failure belongs in parser, typechecker,
evaluator, renderer, or docs.

## Check Import Graphs

For import failures, verify that every source is present in the same
`AnalysisSession` or reachable from the CLI path.

```moonbit
let session = @pkl.AnalysisSession::new()
session.set_source("base.pkl", "name = \"api\"")
session.set_source("main.pkl", "import \"base.pkl\" as base\nname = base.name")
let result = session.typecheck_path("main.pkl")
```

Missing sources and cycles should produce diagnostics instead of falling back to
empty modules.

## Watch the Compatibility Boundary

Some syntax parses before the semantic layer supports it. If a feature appears
in Apple Pkl docs but fails in this port, check **Implementation Status** and
`specs/Roadmap.pkl` before assuming the example is wrong.

## Compare Upstream Fixtures

Use the upstream scripts when a behavior is expected to match Apple Pkl.

```bash
./scripts/upstream-parse-suite.sh
./scripts/upstream-smoke.sh
```

Parse-only success means the parser accepted the fixture. It does not guarantee
that typechecking, evaluation, stdlib calls, or output rendering match upstream.

## Read Plain Diagnostics

Diagnostics are plain text today. A good debugging note should include:

- the command that failed
- the smallest source that fails
- whether imports are involved
- whether the expected behavior comes from a pkspec scenario or an Apple fixture
- whether the failure is parse, check, eval, or render

The CST keeps source spans internally, so richer editor diagnostics can be added
without changing this high-level workflow.
