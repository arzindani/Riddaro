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
- Z: Star Mine
- X: Seeker
- C: Pulse Cannon
- Space: nitro boost
- Double-tap Space: evasive loop
- Enter: start or restart

## Mechanic fidelity

The standalone now shares an explicit mechanics module with constants recovered
from the reference's ActionScript: ship-part data, weapon cooldown frames,
nitro regeneration and cost, loop thresholds, arena limits, power-up types,
unlock thresholds, ship-code encoding, and post-duel score formulas.

## Original artwork

The `assets/` folder contains replacement vector artwork for the player, three
enemy classes, and shared projectile/power-up sets. These assets are original
geometric designs and do not reuse the reference SWF, its character likenesses,
or its commercial artwork.

## CPU difficulty

The standalone uses a one-player-versus-CPU duel model. Difficulty changes:

- Easy: slower enemy movement, lower enemy health, slower reactions and attacks
- Normal: baseline behavior
- Hard: faster enemy movement, higher enemy health, quicker reactions and attacks
