---
name: gstack
description: Plan, review, and ship Riddaro changes with evidence while preserving repository issue and PR rules.
---

# GStack workflow

Use this workflow for non-trivial implementation and final review.

- Before implementation, inspect the issue, relevant code, tests, and risks.
- Favor a small design: state the change, alternatives, chosen approach, and
  validation before editing.
- During review, report only serious defects and prove them with code or tests.
- Before PR creation, verify formatting, focused tests, analysis, relevant web
  builds, and CI requirements.
- Preserve Riddaro issue traceability and never merge or close a PR
  automatically.

Official reference: https://github.com/garrytan/gstack
