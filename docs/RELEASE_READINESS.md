# Riddaro release readiness

## Android

1. Create an Android upload keystore outside the repository.
2. Create `app/android/key.properties` with:
   - `storePassword`
   - `keyPassword`
   - `keyAlias`
   - `storeFile`
3. Never commit `key.properties`, `.jks`, or `.keystore` files.
4. Build a release bundle with `flutter build appbundle --release`.
5. Complete Google Play Console listing, age rating, data safety, privacy policy,
   content rating, screenshots, and release testing.
6. Configure Play App Signing and upload the first signed bundle.

The Android build is configured to use `key.properties` for release signing
when it exists. Debug signing remains available only for local development.

## iOS and macOS

1. Renew or create the Apple Developer account and team.
2. Verify `com.riddaro.app` is the intended Bundle ID.
3. Set Riddaro display names in Runner/Info.plist.
4. Configure Sign in with Apple and Game Center only after team approval.
5. Create distribution certificates and provisioning profiles through Xcode.
6. Complete App Privacy, export compliance, screenshots, pricing, and age rating.

iOS and macOS builds require a macOS host or macOS CI runner.

## Store metadata checklist

- App name and subtitle
- Short and full descriptions
- Privacy policy URL
- Support URL
- Copyright owner
- Category and age rating
- Screenshots for phone, tablet, desktop, and web where applicable
- App icon and feature artwork
- Permission justifications
- Data collection disclosure
- Account deletion method
- Release notes

## External prerequisites

The following cannot be completed without human-owned accounts:

- Apple Developer and App Store Connect setup
- Google Play Developer setup
- OAuth provider developer credentials
- Native Game Center/Google Play Games configuration
- Trademark filing and counsel review
