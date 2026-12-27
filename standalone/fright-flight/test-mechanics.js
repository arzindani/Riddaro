"use strict";

const mechanics = require("./mechanics.js");
const fs = require("node:fs");
const path = require("node:path");

function assert(condition, message) {
  if (!condition) throw new Error(message);
}

assert(mechanics.arena.right === 540, "Original arena right boundary is 540");
assert(mechanics.arena.bottom === 400, "Original arena bottom boundary is 400");
assert(mechanics.baseSpeed === 75, "Original background/base speed is 75");
assert(mechanics.missileCooldownFrames === 80, "Missile cooldown is 80 frames");
assert(mechanics.mineCooldownFrames === 110, "Mine cooldown is 110 frames");
assert(mechanics.cannonCooldownFrames === 5, "Cannon cooldown is 5 frames");
assert(mechanics.loopThreshold === 85, "Loop requires more than 85 nitro");
assert(mechanics.powerUpTypes.length === 7, "Power-up table has seven entries");
assert(mechanics.powerUpTypes.filter((type) => type === "NitroBonus").length === 4,
  "Nitro has four entries out of seven");

assert(mechanics.decodeShip(mechanics.encodeShip(6, 11, 9, 7, 3)).pilotId === 6,
  "Ship-code pilot round trip failed");
assert(mechanics.hulls[10].energy === 5 && mechanics.hulls[10].damage === 4,
  "Big hull data is not preserved");
assert(mechanics.wingWeapons[4].damage === 2 && mechanics.wingWeapons[4].speed === 3,
  "Wing weapon data is not preserved");

const points = mechanics.calculatePostDuelPoints(100, 100, 350);
assert(points.timePoints === 8250, "Time score formula is incorrect");
assert(points.duelPoints === 48250, "Post-duel score formula is incorrect");

assert(mechanics.cannonBurstLength(20) === 3, "Cannon burst formula is incorrect");
assert(mechanics.formatDuelTime(2100) === "01:00", "Duel time format is incorrect");
assert(mechanics.distortionFrames === 525, "Distortion duration is incorrect");
assert(mechanics.difficulties.easy.speed < mechanics.difficulties.normal.speed,
  "Easy difficulty should be slower");
assert(mechanics.difficulties.hard.health > mechanics.difficulties.normal.health,
  "Hard difficulty should have more enemy health");
assert(mechanics.pilots.player === "Nova", "Player pilot name is incorrect");
assert(mechanics.pilots.balanced === "Orion", "Balanced CPU pilot name is incorrect");
assert(mechanics.pilots.striker === "Comet", "Striker CPU pilot name is incorrect");
assert(mechanics.pilots.heavy === "Titan", "Heavy CPU pilot name is incorrect");
assert(mechanics.weapons.mine === "Star Mine", "Mine name is incorrect");
assert(mechanics.weapons.missile === "Seeker", "Missile name is incorrect");
assert(mechanics.weapons.cannon === "Pulse Cannon", "Cannon name is incorrect");
assert(mechanics.hulls.reduce((min, hull) => Math.min(min, hull.energy * 20), Infinity) === 20,
  "Minimum hull energy is incorrect");
assert(mechanics.hulls.reduce((max, hull) => Math.max(max, hull.movement * 2.5), 0) === 10,
  "Maximum player movement speed is incorrect");
assert(mechanics.noseWeapons.reduce((sum, weapon) => sum + weapon.damage, 0) === 24,
  "Cannon weapon table total is incorrect");

for (const asset of [
  "player-plane.svg",
  "enemy-drone.svg",
  "enemy-striker.svg",
  "enemy-ace.svg",
  "projectiles.svg",
  "powerups.svg",
]) {
  assert(fs.existsSync(path.join(__dirname, "assets", asset)),
    `Missing original asset: ${asset}`);
}

console.log("Fright Flight mechanics tests passed");
