# Riddaro asset generation guidelines

## Visual system

- Primary ink: `#17202A`
- Cream: `#F7F2E8`
- Teal: `#356B64`
- Coral: `#D18A70`
- Gold: `#D2B36B`

## Master format

- Use SVG as the source master for logos, marks, icons, and vectors.
- Export PNG for Flutter and platform icon targets.
- Keep transparent backgrounds for sprites and in-game marks.
- Avoid provider watermarks, embedded text, gradients, and raster-only masters.
- Preserve a 12–16% safe-area margin in app and game icons.

## Generation rules

- Use AI output only as a concept reference or draft.
- Rebuild approved marks as clean SVG geometry before release.
- Record provider, model, prompt, seed, date, and license in `ASSET_SOURCES.md`.
- Never commit credentials or API keys.
- Never copy a third-party character, trademark, or recognizable licensed style.
- Test icons on light, dark, small-size, and maskable icon previews.

## Naming

- Source masters: `app/assets/<category>/<asset>.svg`
- Flutter exports: `app/assets/<category>/<asset>-<size>.png`
- Platform exports: use the existing platform folder and filename conventions.

## Required exports

- App icon: 1024×1024 master plus web 192/512, Android mipmap sizes, iOS,
  macOS, Windows `.ico`, and Linux where present.
- Game glyph: 128×128 minimum at 1× with transparent background.
- Duelwing: transparent PNG sprites and a 2:1 background where practical.
