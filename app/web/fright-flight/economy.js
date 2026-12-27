(function (root, factory) {
  const economy = factory();
  if (typeof module !== "undefined" && module.exports) module.exports = economy;
  root.RiddaroEconomy = economy;
})(typeof globalThis !== "undefined" ? globalThis : this, function () {
  "use strict";

  function utcDateKey(date = new Date()) {
    return date.toISOString().slice(0, 10);
  }

  function parseDateKey(key) {
    return new Date(`${key}T00:00:00Z`);
  }

  function consecutiveStreak(previousRewardDate, currentDateKey) {
    if (!previousRewardDate) return 1;
    const previous = parseDateKey(previousRewardDate);
    const current = parseDateKey(currentDateKey);
    const difference = Math.round((current - previous) / 86400000);
    return difference === 1 ? 2 : 1;
  }

  function calculateReward(streak, random = Math.random) {
    const day = Math.max(1, streak);
    const coins = 100 + (day - 1) * 25;
    const gemChance = Math.min(0.30, 0.15 + (day - 1) * 0.03);
    const gems = random() < gemChance ? 1 + Math.floor((day - 1) / 7) : 0;
    return { coins, gems, gemChance };
  }

  function claimDailyReward(state, now = new Date(), random = Math.random) {
    const today = utcDateKey(now);
    if (state.lastRewardDate === today) {
      return { claimed: false, coins: 0, gems: 0, streak: state.streak, gemChance: 0 };
    }
    const streak = consecutiveStreak(state.lastRewardDate, today);
    const reward = calculateReward(streak, random);
    state.coins += reward.coins;
    state.gems += reward.gems;
    state.streak = streak;
    state.lastRewardDate = today;
    return { claimed: true, ...reward, streak };
  }

  class ProviderNeutralPurchaseAdapter {
    constructor() {
      this.pending = new Map();
      this.entitlements = new Set();
    }

    async getOffers() {
      return [
        { id: "gems-100", title: "100 Gems", gems: 100, enabled: false },
        { id: "gems-500", title: "500 Gems", gems: 500, enabled: false },
        { id: "gems-1200", title: "1,200 Gems", gems: 1200, enabled: false },
      ];
    }

    async purchaseOffer(offerId) {
      throw new Error(`Purchases are not enabled: ${offerId}`);
    }

    async restorePurchases() {
      return Array.from(this.entitlements);
    }
  }

  return Object.freeze({
    utcDateKey,
    consecutiveStreak,
    calculateReward,
    claimDailyReward,
    ProviderNeutralPurchaseAdapter,
  });
});
