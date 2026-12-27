# Riddaro design system

## Purpose

Riddaro should feel warm, playful, readable, and consistent across web, phone,
tablet, and desktop. Game boards remain visually distinct, while app chrome,
cards, overlays, controls, and status patterns share the same language.

## Core tokens

The source of truth is `app/lib/design/riddaro_theme.dart`.

- Ink: `RiddaroColors.ink`
- Paper: `RiddaroColors.paper`
- Surface: `RiddaroColors.surface`
- Primary teal: `RiddaroColors.teal`
- Gold: `RiddaroColors.gold`
- Coral: `RiddaroColors.coral`
- Muted text: `RiddaroColors.muted`
- Small/medium/large radii: 12 / 18 / 24
- Spacing: 4 / 8 / 12 / 20 / 32 / 48
- Motion: 220 ms with an ease-out curve

Do not introduce one-off colors in feature pages when an existing token fits.

## Components

- `RiddaroCard`: grouped content, catalog choices, and settings sections.
- `RiddaroPageHeader`: screen title and supporting context.
- `GameScoreBanner`: score, best score, and one optional status detail.
- `GameStatusOverlay`: pause, ready, and result panels.
- `GameStarRating`: puzzle rating and hint summaries.

Keep component APIs small. Game-specific mechanics and board painters stay in
the individual game feature directory.

## Layout

- Use 20 px page gutters on compact layouts and 48 px on wide layouts.
- Use a one-column catalog below 720 px and a three-column catalog above it.
- Preserve minimum 44 px touch targets.
- Use max-width constraints for long text and forms.
- Bottom navigation is for top-level Play, Archive, and Rankings destinations.
- Secondary screens use dedicated routes and the standard app bar.

## Motion

- Use short transitions for taps, route entry, cards, and state changes.
- Avoid continuous decorative motion.
- Honor `MediaQuery.disableAnimationsOf(context)`.
- Game timers and board movement remain gameplay behavior, not decorative UI.
- For reduced-motion tests, no entrance translation or decorative scale should
  be introduced.

## Visual pipeline

1. Use the existing token/component first.
2. Add a new shared component only after at least two screens need the same
   structure.
3. Keep game boards distinct through assets, palette accents, and gameplay.
4. Update [testing instructions](TESTING.md) for behavior introduced by a visual
   overhaul.
5. Run formatter, analysis, shared widget tests, full app tests, website checks,
   Functions checks, app web build, and Windows build as relevant.

## Future visual work

For a new game or page, capture:

- compact and wide layouts
- keyboard and touch interaction
- paused/loading/error/empty states
- reduced-motion mode
- dark/bright game-board contrast
- asset fallbacks
