(function (root, factory) {
  const mechanics = factory();
  if (typeof module !== "undefined" && module.exports) {
    module.exports = mechanics;
  }
  root.FrightFlightMechanics = mechanics;
})(typeof globalThis !== "undefined" ? globalThis : this, function () {
  "use strict";

  const hulls = [
    { energy: 2, movement: 2, size: "Med", damage: 2, scaling: 120 },
    { energy: 1, movement: 3, size: "Sma", damage: 1, scaling: 160 },
    { energy: 3, movement: 1, size: "Big", damage: 3, scaling: 70 },
    { energy: 2, movement: 2, size: "Med", damage: 2, scaling: 110 },
    { energy: 1, movement: 2, size: "Sma", damage: 1, scaling: 115 },
    { energy: 2, movement: 3, size: "Med", damage: 2, scaling: 190 },
    { energy: 3, movement: 1, size: "Big", damage: 3, scaling: 80 },
    { energy: 2, movement: 2, size: "Med", damage: 2, scaling: 110 },
    { energy: 2, movement: 2, size: "Med", damage: 2, scaling: 105 },
    { energy: 3, movement: 2, size: "Med", damage: 2, scaling: 160 },
    { energy: 5, movement: 1.5, size: "Big", damage: 4, scaling: 80 },
    { energy: 1, movement: 4, size: "Sma", damage: 2, scaling: 100 },
  ];

  const tailWeapons = [
    { damage: 4 }, { damage: 4 }, { damage: 4 }, { damage: 4 },
    { damage: 6 }, { damage: 6 }, { damage: 6 }, { damage: 6 },
    { damage: 8 }, { damage: 8 }, { damage: 8 }, { damage: 8 },
  ];

  const noseWeapons = [
    { damage: 1 }, { damage: 1 }, { damage: 1 }, { damage: 1 },
    { damage: 2 }, { damage: 2 }, { damage: 2 }, { damage: 2 },
    { damage: 3 }, { damage: 3 }, { damage: 3 }, { damage: 3 },
  ];

  const wingWeapons = [
    { damage: 1, speed: 2 }, { damage: 1, speed: 3 },
    { damage: 1, speed: 1 }, { damage: 1, speed: 2 },
    { damage: 2, speed: 3 }, { damage: 2, speed: 2 },
    { damage: 2, speed: 1 }, { damage: 2, speed: 2 },
    { damage: 3, speed: 2 }, { damage: 3, speed: 2 },
    { damage: 3, speed: 3 }, { damage: 3, speed: 1 },
  ];

  const unlockScores = {
    A1: 0, B1: 0, C1: 0, D1: 0,
    A2: 10000, B2: 25000, C2: 50000, D2: 75000,
    A3: 150000, B3: 250000, C3: 350000, D3: 500000,
  };

  function encodeShip(pilotId, hullId, wingId, tailId, noseId) {
    const pad = (value) => String(value).padStart(2, "0");
    return [pilotId, hullId, wingId, tailId, noseId].map(pad).join("");
  }

  function decodeShip(shipCode) {
    return {
      pilotId: Number(shipCode.slice(0, 2)),
      hullId: Number(shipCode.slice(2, 4)),
      wingId: Number(shipCode.slice(4, 6)),
      tailId: Number(shipCode.slice(6, 8)),
      noseId: Number(shipCode.slice(8, 10)),
    };
  }

  function normalizedFrame(value, targetFps = 35) {
    return value * 60 / targetFps;
  }

  function calculatePostDuelPoints(accuracy, energy, frameCount) {
    const timePoints = Math.max(0, 10000 - frameCount * 5);
    const accuracyPoints = accuracy / 100 * 20000;
    const energyPoints = energy / 100 * 20000;
    return {
      timePoints,
      accuracyPoints,
      energyPoints,
      duelPoints: accuracyPoints + energyPoints + timePoints,
    };
  }

  function cannonBurstLength(opponentPosition) {
    return 10 - Math.round(opponentPosition / 3);
  }

  function formatDuelTime(frameCount) {
    const seconds = frameCount / 35;
    const minutes = Math.floor(seconds / 60);
    const remainder = Math.round(seconds - minutes * 60);
    return `${String(minutes).padStart(2, "0")}:${String(remainder).padStart(2, "0")}`;
  }

  const difficulties = Object.freeze({
    easy: Object.freeze({ speed: 0.82, health: 0.8, reaction: 1.25, fireRate: 1.25 }),
    normal: Object.freeze({ speed: 1, health: 1, reaction: 1, fireRate: 1 }),
    hard: Object.freeze({ speed: 1.18, health: 1.25, reaction: 0.82, fireRate: 0.82 }),
  });

  const pilots = Object.freeze({
    player: "Nova",
    balanced: "Orion",
    striker: "Comet",
    heavy: "Titan",
  });

  const weapons = Object.freeze({
    mine: "Star Mine",
    missile: "Seeker",
    cannon: "Pulse Cannon",
  });

  return Object.freeze({
    frameRate: 35,
    arena: Object.freeze({ top: 0, bottom: 400, left: 0, right: 540 }),
    baseSpeed: 75,
    boostSpeed: 10,
    bounceSpeed: 15,
    playerLoopTarget: Object.freeze({ x: 150, y: 200 }),
    opponentLoopTarget: Object.freeze({ x: -100, y: 200 }),
    missileCooldownFrames: 80,
    mineCooldownFrames: 110,
    cannonCooldownFrames: 5,
    nitroPerFrame: 0.075,
    nitroBoostCostPerFrame: 1,
    nitroLoopCostPerFrame: 2,
    loopThreshold: 85,
    doublePressFrames: 15,
    missileLaunchOffset: Object.freeze({ x: -20, y: 40 }),
    mineLaunchXOffset: -60,
    powerUpRespawnFrames: 45,
    powerUpTypes: Object.freeze([
      "NitroBonus", "NitroBonus", "NitroBonus", "NitroBonus",
      "EnergyBonus", "PointBonus", "ShapeDistorter",
    ]),
    hulls: Object.freeze(hulls),
    tailWeapons: Object.freeze(tailWeapons),
    noseWeapons: Object.freeze(noseWeapons),
    wingWeapons: Object.freeze(wingWeapons),
    unlockScores: Object.freeze(unlockScores),
    encodeShip,
    decodeShip,
    normalizedFrame,
    calculatePostDuelPoints,
    cannonBurstLength,
    formatDuelTime,
    distortionFrames: 525,
    difficulties,
    pilots,
    weapons,
  });
});
