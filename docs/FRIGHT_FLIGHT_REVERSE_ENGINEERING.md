# Fright Flight Reverse Engineering Progress

## Evidence

The live game was identified as a Ruffle-hosted compressed Flash SWF:

- 765,736-byte compressed SWF
- 640x480 runtime stage
- `CWS` compressed SWF format
- ActionScript 2
- 220 decompiled scripts
- Original SWF retained outside the repository as session evidence

No original SWF source or assets are copied into Riddaro.

## Independent Tool Confirmation

REA 7.2.0 inspected the artifact and confirmed:

- Format: SWF
- Signature: `CWS`
- SWF version: 6
- Normalized decompressed bytes: 1,030,279
- Stage: 540x400 pixels
- Frame rate: 35 FPS
- Main timeline: 19 frames
- Source inventory is complete for the top-level container view

JPEXS FFDec independently exported:

- 220 ActionScript source files
- 19 main timeline frames
- 12 JPEG/bitmap image assets
- 4062 PNG/SVG-derived export items
- 455 SVG shape exports
- 178 text exports
- 24 MP3 exports
- 5 FLV exports
- 1 WAV export

## Verified Mechanics

### Runtime and Stage

- The game runs at approximately 35 frames per second in code assumptions.
- The internal arena is 540x400.
- Arena limits are top 0, bottom 400, left 0, right 540.
- The common horizontal simulation speed is 75 units per frame group.
- Entering and exiting states uses named animation clips and state callbacks.

### Player Controls

- Arrow Up: 38
- Arrow Down: 40
- Arrow Left: 37
- Arrow Right: 39
- Space: 32
- Z: mine
- X: missile
- C: cannon
- T: easter egg voice

Held-state input is sampled in frame actions.

### Movement

- Hull movement value is multiplied by 2.5.
- Hull movement values range from 1.0 to 4.0.
- Maximum player speed is therefore 2.5 to 10.0 units.
- Boost adds 10 units of horizontal speed.
- Hurt bounce adds 15 units initially and decays at 5 percent per frame.
- The player is clamped to the scene bounds using ship bounding boxes.
- Diagonal movement uses separate X/Y speed rather than a normalized vector.

### Nitro and Loop

- Nitro regenerates at 0.075 energy per frame.
- Holding boost consumes 1 energy per frame.
- A loop consumes 2 energy per frame.
- A loop is allowed when nitro is greater than 85.
- The loop state uses a three-phase elliptic/leftward rush path.
- The player loop target is `(150, 200)`.
- Opponent loop target is `(-100, 200)`.
- Double-press is tracked over a 15-frame rush window.

### Weapons

- Missile cooldown: 80 frames.
- Mine cooldown: 110 frames.
- Cannon cooldown: 5 frames.
- Missile wing data:
  - Damage levels: 1, 2, 3
  - Speed levels: 1, 2, 3
- Mine/tail data:
  - Damage levels: 4, 6, 8
- Cannon/nose data:
  - Damage levels: 1, 2, 3
- Cannon projectiles divide their configured damage by 4.
- Collision damage applies twice the projectile damage.
- Projectiles test against multiple ship bounding-box clips.
- Missiles move with launcher/current speed and then accelerate over time.
- Mines launch backward from their tail and use an animation launch state.
- Cannon shots inherit background speed and travel toward the opponent.

### Hull and Pilot Parts

Hull values include energy, movement, size, collision damage, and scaling:

| Hull | Energy | Movement | Size | Damage | Scaling |
|---|---:|---:|---|---:|---:|
| 1 | 2 | 2.0 | Med | 2 | 120 |
| 2 | 1 | 3.0 | Sma | 1 | 160 |
| 3 | 3 | 1.0 | Big | 3 | 70 |
| 4 | 2 | 2.0 | Med | 2 | 110 |
| 5 | 1 | 2.0 | Sma | 1 | 115 |
| 6 | 2 | 3.0 | Med | 2 | 190 |
| 7 | 3 | 1.0 | Big | 3 | 80 |
| 8 | 2 | 2.0 | Med | 2 | 110 |
| 9 | 2 | 2.0 | Med | 2 | 105 |
| 10 | 3 | 2.0 | Med | 2 | 160 |
| 11 | 5 | 1.5 | Big | 4 | 80 |
| 12 | 1 | 4.0 | Sma | 2 | 100 |

Fighter max energy is hull energy multiplied by 20.

Six pilots map to six palette and voice choices:

- Danny
- Samantha
- Skulker
- Desiree
- Vlad
- Technus

### Enemy AI

Enemies use an ordered decision system:

1. Move to top
2. Move behind/back
3. Move to bottom
4. Boost toward impact
5. Cannon target
6. Missile target
7. Mine target
8. Idle

Each decision is evaluated in priority order. Decisions are probabilistic and
sometimes use the opponent's position in the fighter list.

Reactive AI can:

- Loop away from an incoming missile
- Boost away
- Dodge up or down
- Attack with missiles
- Attack with mines
- Attack with cannons

Small fighters are more evasive when close to the player. Big fighters ignore
missile loop-away behavior for some projectile situations.

Enemy cannon bursts are 10 minus the fighter list position divided by three,
with a short floor/rounding behavior.

### Power-ups

Power-up respawn check occurs every 45 frames. A power-up is created on roughly
a one-in-three check. The type table contains seven entries:

- Nitro: 4/7
- Energy: 1/7
- Points: 1/7
- Shape distorter: 1/7

Bonuses:

- Nitro: 100 energy
- Repair: 20 energy
- Points: 100 points
- Shape distorter: randomizes/rebuilds the fighter parts

Shape distortion temporarily randomizes opponent or player ship parts and then
restores or rebuilds after the animation/effect window.

### Ship Encoding

Save codes are 10 characters, two characters for each field:

`pilot + hull + wing + tail + nose`

Example: `0611090703`.

There are six pilots and 12 selectable choices for hull, wing, tail, and nose.

### Unlocks

Unlock thresholds recovered from `ShipDatas.oUnlockScore`:

- A1, B1, C1, D1: 0
- A2: 10,000
- B2: 25,000
- C2: 50,000
- D2: 75,000
- A3: 150,000
- B3: 250,000
- C3: 350,000
- D3: 500,000

### Duel Scoring

Post-duel points:

- Time points: `max(0, 10000 - frameCount * 5)`
- Accuracy points: `accuracyPercent / 100 * 20000`
- Energy points: `energyPercent / 100 * 20000`
- Duel points: accuracy + energy + time

The game also tracks:

- Accuracy
- Remaining hull energy
- Match duration
- Total cumulative points

## Remaining Unknowns

The source is now well understood for:

- Movement
- Weapons
- Hull scaling
- Energy
- Nitro
- AI decisions
- Power-ups
- Unlocks
- Save-code format
- Score formula

Remaining runtime-only observations are needed for:

- Exact hull/part visual appearance
- Exact opponent list composition
- Round-by-round opponent order
- Distorter timing and randomization window
- Sound timing
- Visual animation frame lengths
- Leaderboard server behavior
- Tiny animation details and screen transitions

These can be measured from Ruffle runtime, SWF frame exports, or additional
gameplay captures.

## Riddaro Modifications

The original is a single-player duel against the live leaderboard opponent
pipeline. Riddaro can use the same one-on-one CPU format without a live player
service.

Recommended original-to-Riddaro changes:

- Replace copyrighted pilot names and likenesses with original pilots.
- Replace scene-specific Nickelodeon assets with Riddaro vector ships.
- Preserve the 540x400 arena concepts while allowing responsive scaling.
- Add Easy, Normal, and Hard CPU presets.
- Keep mines, missiles, and cannons as mechanics but allow Riddaro naming and presentation.
- Replace remote leaderboard opponent selection with deterministic CPU profiles.
- Preserve achievements, credits, unlock thresholds, and score persistence through Riddaro data.
- Add accessible keyboard/touch controls and reduced-motion behavior.
