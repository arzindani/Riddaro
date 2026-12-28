---
name: riddaro-economy
description: Implement Riddaro Coins, Gems, daily rewards, unlocks, sync, and purchase entitlements.
---

# Riddaro Economy

Use this skill for app-wide currency, game-specific unlocks, achievements,
daily rewards, purchase offers, receipts, and account sync.

## Sources of truth

- `docs/RIDDARO_ECONOMY.md`
- `app/lib/economy.dart`
- `app/lib/guest_session.dart`
- `users/{uid}` profile document
- `users/{uid}/progress/{gameId}` game progress

## Storage split

- Keep Coins and Gems app-wide in the user economy map.
- Keep game-specific unlocks and achievements in game progress.
- Use SharedPreferences as the local mirror.
- Do not store purchase balances as client-only authoritative state.

## Daily rewards

- Claim once per UTC date.
- Guaranteed Coins increase with streak.
- Missed day resets streak.
- Gem chance may increase with streak but must remain capped.
- Duplicate claims must be rejected or return no reward.

## Purchases

- Use a provider-neutral adapter.
- Validate receipts and provider identity server-side.
- Store an immutable receipt/transaction record.
- Make receipt processing idempotent.
- Reject cross-user and reused receipts.
- Keep live purchases disabled until provider verification is configured.

## Testing

- Test duplicate claims.
- Test streak reset and consecutive streak.
- Test coin/gem persistence.
- Test game-specific unlock isolation.
- Test cloud/local conflict behavior.
- Test no-op purchases and idempotent receipt processing.
