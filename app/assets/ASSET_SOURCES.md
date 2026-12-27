# Asset sources

## Duelwing

All Duelwing sprites in `assets/duelwing/` are from the Kenney Tappy Plane
asset pack distributed by the `shorepine/kenney` repository.

- Source: https://github.com/shorepine/kenney/tree/main/2d/Tappy%20Plane
- License: CC0 1.0
- License text: `assets/LICENSE-KENNEY.txt`
- Attribution: Kenney (https://kenney.nl/)

The Riddaro implementation and Duelwing-specific composition are original.

## Generated assets

Draft assets may be created with the local or hosted tools described in
`tools/README-ASSET-PIPELINE.md`. Before adding a generated asset to the app:

- Record the generator and model/workflow used.
- Record the prompt and seed when determinism matters.
- Confirm that the provider and model permit commercial use.
- Use an SVG or transparent PNG as the source when possible.
- Remove provider watermarks and third-party branding.

## Riddaro brand and game glyphs

The SVG masters in `assets/brand/` and `assets/games/` are original Riddaro
geometry. AI-generated concept sheets were used only for reference; the
released masters are hand-authored SVG files and contain no third-party
artwork or provider watermarks.

## Archive and rankings icons

The original `archive.svg` and `rankings.svg` masters are hand-authored Riddaro
geometry. The corresponding 128px PNG exports are
`assets/games/archive-128.png` and `assets/games/rankings-128.png`.
The PNGs were rendered locally from the hand-authored SVG masters with a
deterministic Pillow export and contain transparent backgrounds.

## Generated onboarding and empty-state assets

The PNG assets under `assets/onboarding/`, `assets/empty-states/`, and
`assets/achievements/` are generated draft assets created for Riddaro visual
direction. The generation workflow used original prompts with no third-party
logos or text. Before production release:

- Review provider commercial-use terms.
- Replace or remove watermarks if present.
- Verify each generated asset at 1x and 2x presentation sizes.
- Keep source prompts and seeds in the asset pipeline record.
