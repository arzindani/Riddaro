# Economy, Unlock, and Ship-Builder Testing Plan

## Test locations

- Shared app behavior: `app/test/widget_test.dart`
- Game-specific behavior: `app/test/duelwing_test.dart`
- Standalone deterministic behavior: `standalone/fright-flight/test-mechanics.js`
- Standalone economy: `standalone/fright-flight/economy-test.js`
- Standalone browser journeys: `standalone/fright-flight/browser-test.js`

## Economy tests

- Coins and Gems load from SharedPreferences.
- Signed-in balances load from `users/{uid}.economy`.
- Daily reward claims once per UTC date.
- Missed-day streak resets to 1.
- Consecutive streak increases Coins.
- Gem chance starts at 15 percent and caps at 30 percent.
- Duplicate reward requests do not add balances.
- Cloud/local conflicts use lossless newest-save rules.
- Purchase offers remain disabled until provider configuration.
- Receipt identifiers are unique and cannot be reused.
- Cross-user receipt reuse is denied.

## Unlock tests

- New players unlock two hull, wing, tail, and nose choices.
- Coin purchases deduct exactly one cost.
- Insufficient Coins cannot unlock a part.
- Achievement unlocks write game-specific progress.
- High-score unlocks use the submitted best score.
- Gem unlocks require a verified entitlement.
- Unlock state survives restart.
- Unlock state remains game-specific.

## Ship-builder tests

- Nova, Lyra, and Atlas are selectable.
- Pilot themes and custom palettes are applied.
- Hull, wing, tail, and nose selections preview independently.
- Cancel restores the saved loadout.
- Save persists the selected loadout.
- Saved loadout restores after restart.
- Cloud conflicts prompt only when data would be lost.
- Premium locked items are visibly disabled.

## Standalone browser journeys

- Menu renders at desktop and mobile widths.
- Enter starts the game.
- Arrow/WASD movement starts and releases cleanly.
- Z, X, C, and Space controls are usable.
- Difficulty picker changes enemy speed/health.
- Ship builder opens, changes, cancels, and saves.
- Local economy updates once per UTC day.
- Console contains no uncaught errors.

## Flutter browser journeys

- Duelwing opens from the catalog.
- Shared header wallet is visible.
- Daily reward banner appears only on claim.
- Touch controls retain pointer capture.
- Keyboard focus and key release settle movement.
- Pause, restart, round clear, and game over preserve/reset state correctly.
- Reduced motion disables screen shake and intense effects.

## Evidence checklist

Before closing economy or unlock work:

- Test output is recorded.
- Screenshots cover desktop and mobile builder layouts.
- Cloud rules are reviewed.
- Purchase providers are verified server-side.
- Account deletion removes economy and game unlock progress.
