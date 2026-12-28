---
name: riddaro-assets
description: Generate, clean, export, and validate Riddaro game and app assets using the repository pipeline.
---

# Riddaro Assets

Use this skill for icons, logos, sprites, game glyphs, app art, SVG cleanup,
PNG export, and asset licensing review.

## Sources of truth

- `tools/asset_pipeline.py`
- `tools/README-ASSET-PIPELINE.md`
- `app/assets/ASSET_GUIDELINES.md`
- `app/assets/ASSET_SOURCES.md`

## Workflow

1. Read the asset guidelines and identify the intended category and output size.
2. Prefer SVG masters for icons, logos, marks, and modular aircraft.
3. Use AI generation only for concepts or drafts.
4. Rebuild approved output as clean SVG geometry when the asset is vector.
5. Use `python tools/asset_pipeline.py generate` for provider drafts.
6. Use `python tools/asset_pipeline.py export` for Inkscape cleanup and PNG export.
7. Record provider, model, prompt, seed, date, and license in
   `app/assets/ASSET_SOURCES.md`.
8. Validate light, dark, small-size, transparent-background, and maskable
   previews.

## Naming

- Source: `app/assets/<category>/<asset>.svg`
- Flutter export: `app/assets/<category>/<asset>-<size>.png`

## Inkscape

Use the existing Windows Inkscape executable:

`C:\Program Files\Inkscape\bin\inkscape.exe`

Prefer batch CLI export over manual UI edits.

## Boundaries

- Never copy third-party characters or recognizable licensed styles.
- Never commit credentials or API keys.
- Never ship a raster draft as the master without approval.
