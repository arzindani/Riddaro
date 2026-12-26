# Riddaro repository instructions

- Keep changes small and traceable to an issue or pull request.
- Create every branch from an up-to-date `main` and push it to `origin` immediately.
- Never place archives in the active branch namespace. Archived history belongs under `archive/*`.
- Never delete commit history. Archive branches or tags before removing an active branch.
- Preserve `main` behavior and avoid destructive migrations or data changes.
- Run formatting, analysis, app tests, website tests, Functions checks, and web builds before merge.
- Add or update focused regression tests for bug fixes.
- Keep shared app coverage in `app/test/widget_test.dart`.
- Keep game-specific coverage in `app/test/<game>_test.dart`.
- Update the testing plan when adding a game or shared behavior.
