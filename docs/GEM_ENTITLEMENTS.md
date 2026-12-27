# Gem Purchase Entitlements

## Status

Gem purchases are currently disabled in the app. The server functions provide
provider-neutral receipt verification scaffolding only.

## Supported Provider Identity

The receipt verification endpoint accepts a provider value of `revenuecat` or
`stripe`. Live verification provider APIs are not yet configured.

## Offers

- `gems-100`: 100 Gems
- `gems-500`: 500 Gems
- `gems-1200`: 1,200 Gems

## Security Rules

Clients must not grant Gems directly. Only authenticated server functions may:

- Validate a provider receipt
- Store the receipt record
- Update the user's `economy.gems`
- Return granted entitlement

Receipt identifiers must be unique and 8–256 characters.
Reprocessing the same receipt is rejected as `already-exists`.
A receipt owned by another user is rejected.

## Refund and Reversal

Before enabling production purchases:

- Store provider transaction state
- Listen for refunds, cancellations, chargebacks, and revoked entitlements
- Reconcile entitlement balances without allowing negative balances
- Use signed provider webhooks
- Keep one immutable receipt/transaction record per purchase

## Purchase Status

`purchaseStatus` reports disabled until a live provider is configured.
