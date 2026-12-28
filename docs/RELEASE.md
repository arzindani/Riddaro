# Riddaro release and rollback

For store signing and pre-release readiness, see
[`RELEASE_READINESS.md`](./RELEASE_READINESS.md).

## Secrets and credentials

Do not commit service account JSON, API keys, passwords, `.env` files, signing
keystores, or provisioning profiles.

Create repository secrets at **Settings > Secrets and variables > Actions**:

- `FIREBASE_SERVICE_ACCOUNT`: service-account JSON for the production Firebase
  project. Grant only Firebase Hosting, Functions, and Firestore permissions
  needed for deployment.

Keep Firebase web configuration in `app/lib/firebase_options.dart` and
`app/android`, `app/ios`, `app/macos`, and `app/web` platform files. Use
environment-specific Firebase projects when credentials or resources differ
between development and production.

## Continuous integration

Every pull request and push to `main` runs:

- Flutter formatting, analysis, tests, web builds, and Android debug APK builds for `app/`
- Windows release builds for `app/` on a Windows runner
- Flutter formatting, analysis, tests, and web builds for `website/`
- Node syntax checks for Firebase Functions

Merge only when all required CI checks pass.

## Local verification

```sh
cd app
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build web --release

cd ../website
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build web --release

cd ../functions
npm ci
npm test
```

## Platform builds

Run platform builds on a matching host:

```sh
# Android
cd app
flutter build apk --release
flutter build appbundle --release

# iOS
flutter build ios --release

# macOS
flutter build macos --release

# Windows
flutter build windows --release

# Linux
flutter build linux --release

# Web
flutter build web --release
```

- Android: Linux, macOS, or Windows with Android SDK and signing configuration.
- iOS: macOS with Xcode and Apple signing credentials.
- macOS: macOS with Xcode and Apple signing credentials.
- Windows: Windows runner with Visual Studio C++ tools.
- Linux: Linux runner with GTK development packages.
- Web: any host capable of running the Flutter SDK.

Store signing credentials in CI secret storage or the platform keychain. Never
copy passwords or private keys into this repository.

## Firebase deployment

The **Deploy** GitHub Actions workflow is manually dispatched. It:

1. Builds `website/build/web`.
2. Authenticates using `FIREBASE_SERVICE_ACCOUNT`.
3. Selects the requested Firebase project.
4. Deploys the selected hosting, Functions, and/or Firestore targets.

Before a production deploy, confirm the target project and the deployment
contents. Run the Firebase emulator suite for local validation where possible.

For an emergency local deploy:

```sh
firebase login
firebase use riddaro
cd website && flutter build web --release
cd ..
firebase deploy --project riddaro --only hosting,functions,firestore
```

## Rollback

### Hosting

List releases and restore the previous known-good release from Firebase Console
or CLI:

```sh
firebase hosting:channel:list --project riddaro
firebase hosting:clone SOURCE_SITE_ID:SOURCE_CHANNEL_ID TARGET_SITE_ID:live
```

If no cloned release exists, rerun the previous release tag/commit workflow or
rebuild and redeploy the last verified `website/build/web`.

### Functions

Redeploy the Functions implementation from the last verified commit:

```sh
git checkout <verified-tag-or-commit>
cd functions
npm ci
firebase deploy --project riddaro --only functions
```

### Firestore rules and indexes

Firestore rules and indexes require separate review because rollback can affect
access immediately:

```sh
firebase deploy --project riddaro --only firestore:rules
firebase deploy --project riddaro --only firestore:indexes
```

Deploy only a reviewed copy of the previous rules/index configuration. Verify
read, write, account deletion, and leaderboard behavior before broadening
access.

## Post-deployment verification

- Open the website and app web build.
- Confirm catalog and Gridset load.
- Complete a puzzle and verify local progress.
- Sign in, sign out, and delete a test account.
- Verify Firebase Functions and Hosting responses.
- Review error and crash logs.
- Verify consent defaults and account deletion in a clean test account.
- Complete [app-store privacy disclosures](./APP_STORE_PRIVACY.md) before submission.
