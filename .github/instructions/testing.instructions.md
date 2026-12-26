---
applyTo: "**/*.dart"
---

# Testing rules

- Shared app behavior belongs in `app/test/widget_test.dart`.
- Each game must have a dedicated `app/test/<game>_test.dart` file.
- Cover initial state, explicit start, pause, restart/reset, game over, and collision/boundary behavior.
- Cover difficulty and mode persistence, especially state retained across reset.
- Prefer deterministic `Random` seeds for behavior tests.
- Add a focused regression test for every reported bug.
- Do not suppress failures or replace validation with informational-only results.
