# Riddaro repository instructions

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
- After validation passes, create and submit the pull request without waiting
  for separate confirmation.
- Check PR CI and resolve failures automatically.
- Merge the PR after required checks pass unless merge protection explicitly
  requires user approval.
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
