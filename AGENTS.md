# Agent operating instructions

## Issue traceability

- Start every implementation task from a GitHub issue.
- Create a branch named with the issue number:
  `fix/53-snake-hard-mode-restart`,
  `feat/123-feature-name`,
  `test/56-comprehensive-game-suites`,
  or `docs/123-document-name`.
- If the issue number is missing or ambiguous, create or confirm the issue before
  making source changes.
- Keep the branch pushed to `origin` immediately after creation.
- Link the pull request to the issue with `Closes #<issue>`.

## Archive rules

- Never use an active issue branch for archive history.
- Archive completed or superseded branches under `archive/<branch-name>`.
- Archive commits with tags or branches; do not rely on local-only refs.
- Do not delete Git commit history.

## Validation

- Format changed source.
- Run relevant focused tests, full app tests, analysis, website tests, Functions
  checks, and web builds when scope requires.
- Report exact validation results and remaining risks.
