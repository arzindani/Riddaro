"use strict";

const economy = require("./economy.js");

function assert(condition, message) {
  if (!condition) throw new Error(message);
}

const state = { coins: 0, gems: 0, streak: 0, lastRewardDate: null };
const first = economy.claimDailyReward(state, new Date("2026-01-01T12:00:00Z"), () => 0);
assert(first.claimed && first.coins === 100 && first.gems === 1, "First reward incorrect");

const second = economy.claimDailyReward(state, new Date("2026-01-01T18:00:00Z"), () => 0);
assert(!second.claimed && state.coins === 100, "Duplicate daily reward claimed");

const tomorrow = economy.claimDailyReward(state, new Date("2026-01-02T12:00:00Z"), () => 0.99);
assert(tomorrow.claimed && tomorrow.streak === 2 && tomorrow.gems === 0, "Streak reward incorrect");

const reward = economy.calculateReward(7);
assert(reward.coins === 250 && reward.gemChance <= 0.30, "Long streak reward incorrect");

console.log("Riddaro economy tests passed");
