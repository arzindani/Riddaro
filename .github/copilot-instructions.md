# Riddaro repository instructions

## Coding agent skills

- Use repository-local workflow guidance in `docs/AI_SKILLS.md`.
- Use Graphify first for broad architecture, relationship, or codebase-history questions.
- Use GStack-style planning and review checkpoints for non-trivial changes.
- Apply UI/UX design rules through UI UX Pro Max for visual or interaction work.
- Use ECC principles for research-first, memory-safe, security-aware implementation.
- Apply Andrej Karpathy's coding pitfalls checklist to reduce speculative changes.
- Preserve Riddaro's issue, branch, testing, formatting, and PR requirements.

- Keep all work traceable to a GitHub issue or pull request.
- Create implementation branches through the issue's GitHub Development/linked-branch feature.
- Set the linked issue's planning status to In progress while implementation is active.
- For new issue work, first read the issue and create a branch named
  `fix/<issue>-<short-name>`, `feat/<issue>-<short-name>`,
  `test/<issue>-<short-name>`, or `docs/<issue>-<short-name>`.
- If no issue exists, create or identify the issue before creating the branch.
- Include `Closes #<issue>` in the pull request description.
- Push every branch to `origin` immediately after creation and keep upstream
  tracking enabled.
- After validation passes, create and submit the pull request for manual review.
- Do not automatically approve, merge, close, or apply automated review feedback.
- Check PR CI and leave merge and closure decisions to a human.
- Never do issue work in an arbitrary branch name or directly on `main`.
- Create every branch from an up-to-date `main` and push it to `origin` immediately.
- Never place archives in the active branch namespace. Archived history belongs under `archive/*`.
- Never delete commit history. Archive branches or tags before removing an active branch.
- Preserve `main` behavior and avoid destructive migrations or data changes.
- Run formatting, analysis, app tests, website tests, Functions checks, and web builds before merge.
- Add or update focused regression tests for bug fixes.
- Keep shared app coverage in `app/test/widget_test.dart`.
- Keep game-specific coverage in `app/test/<game>_test.dart`.
- Update the testing plan when adding a game or shared behavior.
