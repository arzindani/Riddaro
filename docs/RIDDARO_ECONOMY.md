# Riddaro Economy and Ship Unlocks

## Currencies

- **Coins**: earned in play and from daily login rewards.
- **Gems**: premium currency. Daily login can award them; real-money purchase is
  scaffolded but disabled until a payment provider is connected.

## Daily Login

- Claims occur once per UTC date.
- Guaranteed Coins:
  - Day 1: 100
  - Each consecutive day: +25
- Gem chance:
  - Starts at 15%.
  - Increases 3 percentage points per consecutive day.
- Gem chance caps at 30%.
- A missed day resets the streak.
- Streak rewards are intentionally transparent and testable.

## Unlock Methods

Ship parts may use three unlock paths:

- **Coins**: common and uncommon parts.
- **Achievement/high score**: premium progression parts.
- **Gems**: optional cosmetic or premium parts.

The first two choices in each hull, wing, tail, and nose category are unlocked.
Premium parts remain locked until their credit, score, or gem entitlement is met.

## Payment Scaffolding

`RiddaroPurchaseAdapter` is a provider-neutral interface for:

- Listing purchase offers
- Purchasing one offer
- Restoring purchases

The default adapter is disabled and returns no successful purchase. This keeps
Gems rewardable and persistence-safe without claiming live billing support.

## Storage

Signed-in Riddaro profiles use the existing `users/{uid}` document/profile
pattern. The app-wide economy is stored in the profile's `economy` map:

- `coins`
- `gems`
- `dailyStreak`
- `lastRewardDate`

Local mirrors use app-wide keys:

- `riddaro_coins`
- `riddaro_gems`
- `riddaro_daily_streak`
- `riddaro_last_reward_date`

Game-specific unlocks and achievements remain in
`users/{uid}/progress/{gameId}` documents and `progress_{gameId}` local
progress values. This prevents a Duelwing unlock from becoming an app-wide
economy entitlement.

For signed-in users:

- A lossless newest-save comparison wins automatically.
- A real local/cloud conflict presents a choice instead of silently overwriting
  data.
- Purchases and entitlements must be server-verifiable; client-only gem balances
  are not sufficient for production purchases.
