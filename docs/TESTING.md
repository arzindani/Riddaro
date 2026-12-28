# Riddaro testing plan

## Test ownership

- `app/test/widget_test.dart`: shared startup, catalog, routing, responsive rendering,
  legal pages, fallback behavior, and lifecycle status.
- `app/test/snake_test.dart`: Snake movement, growth, collision, seed behavior,
  pause/restart, difficulty, and wall wrapping.
- `app/test/gridset_test.dart`: puzzle determinism, clue generation, colored clues,
  difficulty sizes, licensed daily patterns, and board generation.
- Accessibility: semantic labels, text scaling, keyboard focus, reduced motion,
  narrow layouts, and visual regression baselines.
- `app/test/nova_squadron_test.dart`: Nova Squadron start/reset/pause movement, weapons,
  collision, health, scoring, and game-over behavior.
- `app/test/duelwing_test.dart`: Duelwing rounds, enemies, health, credits,
  themes, pilots, modular parts, horizontal dogfight movement, and progression.
- `app/test/flappy_test.dart`: start/flap/pause/reset, pipe movement and collisions,
  scoring, visible boundary behavior, glider clearance, and start-screen guidance.
- `website/test/widget_test.dart`: website rendering and navigation.
- Start screens must show objective and keyboard/touch controls for Nova Squadron,
  Duelwing, Skybound, and Snake. Gridset must show persistent keyboard guidance.
- Standalone Duelwing (`app/web/fright-flight`) must fit phone, tablet, and desktop
  viewports without clipping; verify sharp canvas scaling at high DPI and start
  through both the on-screen action and Enter.

## Required regression coverage

- Snake Hard mode remains no-wrap after `reset()` and restart.
- Easy and Medium Snake modes continue wrapping.
- Shared catalog fallback remains usable when Firebase is unavailable.
- Every catalog game is reachable from the shared home screen.
- Narrow and wide layouts render without exceptions.
- Scheduled catalog entries are only playable inside their configured window.
- Local progress preferences persist and are restorable.
- Analytics and crash reporting consent defaults to off.
- Guest preferences persist locally and are restorable.
- The account sheet exposes Google and Apple sign-in options.

## CI gates

Pull requests and pushes to `main` run formatting, static analysis, dedicated app
game suites, global app tests, website tests and builds, Functions syntax checks,
web builds, Android debug APKs, and Windows release builds.

Deployment is manually gated and runs the same validation, then requires the
workflow job to pass before Firebase deployment.

## Adding a game

1. Create `app/test/<game>_test.dart`.
2. Cover initial state, start, pause, restart, game over, controls, scoring,
   persistence, collisions, boundaries, and deterministic behavior.
3. Add a dedicated CI test step and deployment suite entry.
4. Add catalog and navigation coverage to `app/test/widget_test.dart`.
