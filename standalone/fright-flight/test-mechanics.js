"use strict";

const mechanics = require("./mechanics.js");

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

console.log("Fright Flight mechanics tests passed");
