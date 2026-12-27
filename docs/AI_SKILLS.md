# Coding agent skills

Riddaro uses five external workflow references, adapted to repository rules:

| Skill | Use when | Official source |
| --- | --- | --- |
| GStack | Planning difficult changes, reviewing diffs, and preparing evidence-based PRs | <https://github.com/garrytan/gstack> |
| UI UX Pro Max | Designing or improving Flutter app and website UI/UX | <https://github.com/nextlevelbuilder/ui-ux-pro-max-skill> |
| ECC | Needing an agent-harness checklist: research, memory, security, and verification | <https://github.com/affaan-m/ECC> |
| Graphify | Exploring architecture, file relationships, dependencies, or unfamiliar subsystems | <https://github.com/Graphify-Labs/graphify> |
| Andrej Karpathy skills | Preventing speculative implementations and simplifying coding decisions | <https://github.com/multica-ai/andrej-karpathy-skills> |

## Repository rules remain authoritative

External skills do not replace Riddaro's required issue, branch, test, validation,
or PR workflow. In particular:

- Start implementation from an issue.
- Use an issue-linked `fix/<issue>-<short-name>`,
  `feat/<issue>-<short-name>`, `test/<issue>-<short-name>`, or
  `docs/<issue>-<short-name>` branch.
- Keep shared app tests in `app/test/widget_test.dart`.
- Keep game tests in `app/test/<game>_test.dart`.
- Run focused tests and relevant formatting, analysis, website, Functions, and
  web-build checks.
- Submit a PR linked with `Closes #<issue>`; do not merge or close it
  automatically.

## Recommended workflow

1. Use Graphify or direct symbol search to map the relevant code.
2. Use Andrej Karpathy principles to keep scope narrow and avoid speculative
   abstractions.
3. Use ECC principles for research-first investigation and security-sensitive
   work.
4. Use GStack-style checkpoints for planning and final diff review.
5. Use UI UX Pro Max only for design or interaction decisions, then verify in
   both app and website test suites as applicable.
