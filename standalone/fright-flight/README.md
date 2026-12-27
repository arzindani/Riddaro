# Fright Flight Standalone

An original browser recreation of the fast-paced dogfighting style described in
public Fright Flight materials. It uses no original Flash binary, source,
images, or character artwork.

## Run

Open `index.html` directly, or serve the folder:

```powershell
python -m http.server 8080
```

Then open `http://localhost:8080`.

## Controls

- Arrow keys or WASD: fly
- Z: mine
- X: missile
- C: cannon
- Space: nitro boost
- Double-tap Space: evasive loop
- Enter: start or restart

## Mechanic fidelity

The standalone now shares an explicit mechanics module with constants recovered
from the reference's ActionScript: ship-part data, weapon cooldown frames,
nitro regeneration and cost, loop thresholds, arena limits, power-up types,
unlock thresholds, ship-code encoding, and post-duel score formulas.
