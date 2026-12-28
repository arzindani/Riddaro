# App-store privacy disclosure checklist

Use this checklist before submitting Android and iOS builds. Confirm each entry
against the production Firebase project, authentication providers, and enabled
third-party SDKs.

## Google Play Data safety

- Account information: email address and authentication identifiers
- App activity: gameplay, scores, progress, settings, and puzzle history
- App info and performance: diagnostics and crash data only with consent
- Device or other identifiers: Firebase and SDK identifiers only as disclosed
- Approximate location: derived from network data only if the provider exposes it
- Deletion: account and cloud/local progress deletion is available in app
- Security practices: encrypted in transit; no accounts with children under 13
- Data sharing: provider categories disclosed in the privacy policy

## Apple App Store privacy nutrition labels

- Contact info: email address
- User content: support messages and submitted content
- Identifiers: user ID and product interaction identifiers
- Usage data: gameplay and app activity
- Diagnostics: crash and performance data only after opt-in
- Location: do not declare precise location
- Purchases: declare only after an enabled payment provider changes data collection
- Tracking: set to no until Riddaro enables SDK advertising or cross-app tracking

## Apple account deletion

The app deletion flow must remain reachable from inside the account/profile
screen and must delete or initiate deletion of server account, progress,
preference, and leaderboard records.

## Pre-submission verification

- Confirm effective legal text and jurisdiction with qualified counsel.
- Publish a real support/privacy contact address.
- Verify Firebase Analytics and Crashlytics defaults in a clean install.
- Verify opt-in choices survive app restarts.
- Verify web storage behavior and deployed-origin consent text.
- Verify password and provider-account deletion/re-authentication.
- Capture the exact SDK and provider list used in the production build.
- Record the submission date and screenshots in the release ticket.
