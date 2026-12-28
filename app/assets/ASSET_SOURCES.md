# Asset sources

## Duelwing

The current Duelwing aircraft is rendered from original Riddaro geometry in
`lib/features/games/duelwing/duelwing.dart`. Nova, Lyra, and Atlas use distinct
piloted palettes; hull, wing, tail, and nose selections compose the aircraft
visually and retain no third-party character likenesses.

The remaining background and visual-effect sprites, when present, retain their
licensed source metadata. AI or generated concepts must not be added directly
to the release bundle without a clean original master and commercial-use review.

## Gridset

Gridset colored patterns are rasterized matrices derived from Twemoji 2D SVG
artwork.

- Source: https://github.com/twitter/twemoji
- Graphics license: CC-BY 4.0
- Attribution: Twitter, Inc. and Twemoji contributors
- License text: https://creativecommons.org/licenses/by/4.0/

The generated matrices are stored in app code; source SVGs are not rendered at
runtime. Preserve attribution whenever the Gridset pattern catalog expands.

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

The Riddaro app icon uses a hand-authored Nori mascot face, with an asymmetric
teal ear and coral leaf accent so the mark reads distinctly at launcher sizes.
Its PNG variants are exported locally from the SVG master; no generated model
or third-party artwork is used.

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
