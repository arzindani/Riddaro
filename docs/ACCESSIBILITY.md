# Riddaro accessibility and visual regression

## Required behavior

- Primary game and navigation controls expose a readable semantic label.
- Gridset board cells expose row, column, and fill state.
- Keyboard focus remains visible and usable for navigation and game controls.
- Text scaling is tested at 125%, 150%, and 200% in narrow layouts.
- Reduced-motion mode disables decorative movement and ticker animations.
- Touch targets are at least 44 by 44 logical pixels where practical.

## Automated checks

- Add widget coverage for semantic labels and keyboard navigation.
- Add narrow and wide layout checks for the catalog and settings surfaces.
- Add reduced-motion checks for Gridset and animated catalog cards.
- Keep visual baselines under a stable viewport and deterministic data.

## Manual checks

- Use VoiceOver or TalkBack on one mobile-sized device.
- Increase OS text scale and verify no text or controls are clipped.
- Navigate games and the catalog using a keyboard.
- Verify focus order and confirm that game controls are discoverable.
- Retest at 320 px width and with animations disabled.
