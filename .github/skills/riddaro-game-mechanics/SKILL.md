---
name: riddaro-game-mechanics
description: Implement and test Riddaro Flutter and standalone game mechanics with repository conventions.
---

# Riddaro Game Mechanics

Use this skill for gameplay state, movement, collision, weapons, enemies,
input, difficulty, pause/reset, and standalone game parity.

## Sources of truth

- Issue and PR title/number
- `app/test/widget_test.dart`
- `app/test/<game>_test.dart`
- `docs/TESTING.md`
- `app/lib/features/games/<game>/`

## Implementation

1. Start from the linked GitHub issue and a linked implementation branch.
2. Centralize held input as state.
3. Sample held input in `step(dt)` or frame update.
4. Normalize vectors and use dt-based acceleration.
5. Separate flight, weapons, enemies, collision, effects, and persistence.
6. Preserve deterministic test seams through `Random` injection.
7. Preserve existing `SkystrikeGameState` compatibility unless a migration is
   explicitly accepted.

## Testing

- Run the dedicated `<game>_test.dart`.
- Run `widget_test.dart` if shared integration changes.
- Add pause, restart, reset, game-over, and round-clear coverage.
- Test arena bounds, diagonal normalization, cooldowns, enemy behavior,
  touch/keyboard convergence, and reduced motion.
- Format changed Dart files and run Flutter analysis.

## Standalone parity

Keep standalone mechanics in a standalone module or testable source:

- `mechanics.js`
- `test-mechanics.js`
- `browser-test.js`

Do not copy a reference SWF's source or commercial assets.
