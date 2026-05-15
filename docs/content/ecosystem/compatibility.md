---
title: Compatibility
section: Ecosystem
description: How this documentation relates to Apple Pkl, upstream fixtures, pkspec, and roadmap slices.
order: 210
---

# Compatibility

This site is an unofficial Pkl language reference for the MoonBit port. It
should be honest about the compatibility boundary: Pkl is the subject, but this
repository is not a drop-in Apple Pkl replacement yet.

## Sources of Truth

| Source | Role |
| --- | --- |
| `specs/Spec.pkl` | Approved executable scenarios |
| `specs/Test.pkl` | Commands that verify approved scenarios |
| `specs/Roadmap.pkl` | Draft compatibility slices |
| `SPEC.md` | Rendered pkspec summary |
| `third_party/apple-pkl` | Upstream docs, stdlib, parser fixtures, and smoke fixtures |

## Compatibility Checks

The repository uses selected Apple Pkl fixtures in two ways:

- smoke evaluation for implemented fixtures
- parse-only coverage across the upstream parser snippet corpus

```bash
./scripts/upstream-smoke.sh
./scripts/upstream-parse-suite.sh
```

The parser is intentionally ahead of evaluator and typechecker support, so a
fixture parsing successfully does not imply it evaluates successfully.

## Implementation Estimates

Use the estimates in the README as directional guidance, not as formal coverage
numbers:

| Area | Current Direction |
| --- | --- |
| Parser | broad parse-only compatibility with tolerant placeholders |
| Interpreter | useful language core, incomplete stdlib/generator/output coverage |
| Typechecker | strong primitive/class/callable/constraint slice, incomplete generics and non-numeric constraints |
| Stdlib & rendering | largest gap after PCF |

## Documentation Rule

Each page should distinguish:

- **Pkl model**: what the language concept means
- **Current support**: what this MoonBit implementation can parse, check, eval,
  or render today
- **Roadmap**: what is tracked but not yet usable

That split is the main reason this site should be easier to navigate than the
official docs for readers working inside this fork.

