---
title: Upstream Fixtures
section: Ecosystem
description: How Apple Pkl fixtures are used, what parse-only means, and how gold output should guide compatibility.
order: 205
---

# Upstream Fixtures

The repository vendors Apple Pkl as a submodule and uses selected fixture slices
to keep compatibility honest.

## Fixture Roots

| Path | Meaning |
| --- | --- |
| `third_party/apple-pkl/docs` | Upstream documentation and examples |
| `third_party/apple-pkl/stdlib` | Upstream standard library modules |
| `third_party/apple-pkl/pkl-core/src/test/files/LanguageSnippetTests/input` | source snippets |
| `third_party/apple-pkl/pkl-core/src/test/files/LanguageSnippetTests/output` | expected output and errors |

## Parse Suite

```bash
./scripts/upstream-parse-suite.sh
```

The parse suite answers one question: can the parser accept this source and
preserve enough structure to move on?

It does not claim that the evaluator, typechecker, stdlib, or renderer supports
the fixture.

## Smoke Suite

```bash
./scripts/upstream-smoke.sh
```

Smoke fixtures are stronger. They exercise selected upstream examples through
the native CLI and compare expected behavior for implemented slices.

## Gold Output

Gold files under upstream `output` are useful for renderer work. PCF output in
this port should match Apple Pkl byte-for-byte for fixtures that are declared
compatible.

When a gold diff appears, classify it:

- evaluator produced the wrong value
- renderer formatted the right value incorrectly
- stdlib behavior is missing
- fixture uses an unsupported language feature

## Writing Docs from Fixtures

Do not copy upstream documentation structure. Use fixtures to decide what must
be explained, then write the local docs around this site's reader jobs:

- Learn: how to use the feature
- Reference: exact syntax or semantic rule
- Status: whether the port supports it
- Compatibility: how it maps to Apple Pkl

This keeps the site from inheriting the upstream information architecture while
still respecting upstream behavior.
