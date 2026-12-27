# Riddaro accessibility and visual regression

## Accessibility requirements

- Preserve semantic labels for catalog cards, game HUDs, status overlays,
  star ratings, and navigation destinations.
- Keep all primary actions at least 44 px in height.
- Preserve keyboard operation for catalog, archive, rankings, auth, settings,
  and game controls.
- Do not use color as the only indicator of earned, paused, failed, or selected
  state.
- Support text scaling to at least 150 percent.
- Honor `MediaQuery.disableAnimationsOf(context)` for decorative motion.
- Keep game timers and physical board movement separate from UI transitions.

## Widget validation

Shared tests in `app/test/widget_test.dart` cover:

- narrow and wide catalog layouts
- account route availability
- text scaling and reduced motion
- shared game score/status/star semantics
- archive and rankings navigation

## Visual regression pipeline

Golden image tests should cover these baselines when the Flutter goldens
environment is available:

- 360 x 800 catalog, onboarding, archive, rankings, sign-in
- 768 x 1024 catalog and profile
- 1440 x 900 catalog and archive/rankings
- paused and completed states for at least one puzzle and one arcade game
- 150 percent text scaling
- reduced-motion state

Baselines belong under `app/test/goldens/` and should be reviewed when the
design system changes. Visual diffs must be inspected, not auto-approved.
