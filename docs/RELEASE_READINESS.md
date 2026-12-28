# Riddaro release readiness

## Human prerequisites

The following actions require an Apple or Google account and cannot be
automated safely in source control:

- Create or select the Google Play application and signing key.
- Create or select the Apple App Store application and signing certificate.
- Configure store descriptions, screenshots, privacy answers, and age ratings.
- Submit the Android and iOS builds for review.

## Android

- Verify `app/android/app/build.gradle.kts` uses application ID
  `com.riddaro.app`.
- Verify the Android manifest launcher activity resolves to
  `com.riddaro.app.MainActivity`.
- Keep upload signing outside the repository.
- Build an APK and app bundle after a clean dependency restore.
- Test the app on the minimum supported Android SDK and a current device.

## iOS

- Verify the Runner bundle identifier matches the Apple App record.
- Configure signing certificates and provisioning profiles in Xcode or CI.
- Verify privacy usage descriptions in `app/ios/Runner/Info.plist`.
- Archive and export the IPA on macOS.
- Test launch, sign-in, notifications, and account deletion on a device.

## Pre-release gate

Run:

```powershell
powershell -ExecutionPolicy Bypass -File tools/release-check.ps1
```

The script reports missing identity, metadata, signing, and secret-control
configuration. Store or CI credentials are intentionally not printed.
