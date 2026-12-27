# Copilot cloud development environment

The repository includes a Ubuntu Copilot setup workflow for web, Android,
Linux desktop, Firebase Functions, analysis, tests, and builds.

## Activation

The setup file must be present on the default branch:

`.github/workflows/copilot-setup-steps.yml`

After merging it into `main`, open **Actions**, run **Copilot Setup Steps**, and
confirm it completes successfully. Copilot will run these setup steps before
later cloud tasks in this repository.

## Supported from the Ubuntu cloud environment

- Flutter web development and builds
- Flutter Linux desktop development and builds
- Android builds through the standard hosted Android tooling
- Dart formatting and analysis
- App and website widget tests
- Firebase Functions syntax checks
- Firebase CLI workflows

The hosted Ubuntu environment cannot replace a macOS runner for iOS or macOS
builds.

## Windows validation

`.github/workflows/windows-ci.yml` provides GitHub-hosted Windows validation.
To use Windows for Copilot cloud tasks rather than only CI, change the
`copilot-setup-steps` job's `runs-on` value to a Windows larger-runner label
or Windows self-hosted runner label.

Windows Copilot setup requires:

- A Windows x64 larger runner or self-hosted runner
- A repository or organization runner label
- Azure private networking/firewall configuration if required
- No macOS/iOS support, even with a Windows runner

## macOS and iOS

GitHub Copilot cloud agent does not support macOS runners. iOS and macOS builds
require a local Mac or a separate macOS CI/self-hosted build system.

## Flutter SDK and Web SDK

The setup workflow uses `subosito/flutter-action@v2` to install the stable
Flutter SDK and its matching Dart and Web SDK artifacts. It deliberately builds
the app and website web targets during setup so a cache hit alone does not
produce a false success.

## Secrets

Do not place credentials in setup steps or source files. Add repository or
`copilot` environment secrets only for dependencies that require authentication.

## Analytics and diagnostics

Firebase Analytics and Crashlytics are initialized only after Firebase startup.
Collection is disabled by default and remains disabled until the user enables the
matching consent setting. Analytics and crash reporting can be changed live from
the Privacy and consent sheet.

Analytics event names and parameters must not contain email addresses, account
names, free-text input, tokens, or secrets. Gameplay events use stable game IDs
and aggregate parameters such as difficulty, mode, score, and elapsed time.
See `docs/ANALYTICS.md` for the event and parameter allowlist.

## Google and Apple platform accounts

Google Sign-In and Sign in with Apple are Firebase provider integrations. They
should link to an anonymous Firebase account when possible, preserving guest
progress. Configure the provider in Firebase Authentication and in the platform
console, then use a platform sign-in package to obtain the provider credential.

Google Play Games and Apple Game Center are optional native achievement services,
not Riddaro account providers. Keep Firebase/Firestore as the source of truth
for Riddaro achievements and rankings, and mirror unlocked achievements to the
native service where appropriate.

For Android:

1. Replace the placeholder application ID before Play Console registration.
2. Configure Play Games Services and achievement/leaderboard IDs.
3. Enable Google Sign-In in Firebase and Android OAuth configuration.
4. Use Play Games separately for achievements and native leaderboards.

For iOS:

1. Register Riddaro with a stable Apple Bundle ID.
2. Enable Sign in with Apple and configure its capability and entitlement.
3. Enable Game Center in App Store Connect and create achievement/leaderboard IDs.
4. Add GameKit capability and mirror Riddaro achievements to Game Center.

## Authentication implementation

The app now includes Firebase provider integrations for Google and Apple.
Google Sign-In initializes with `GOOGLE_CLIENT_ID` when supplied for web builds;
the Android/iOS application configuration should provide its OAuth client IDs.
Sign in with Apple supports native platforms and web; web builds require
`APPLE_SERVICE_ID` and an Apple Services ID configured in the Apple Developer
console.

Permanent source identifiers are now:

- Android application ID and namespace: `com.riddaro.app`
- iOS and macOS Bundle ID: `com.riddaro.app`
- Display name: `Riddaro`

Changing these identifiers after registering Firebase, Google, Apple, or store
applications requires corresponding console configuration updates.

Additional provider code is prepared for Facebook, GitHub, Microsoft, Twitter/X,
and Yahoo. Each provider must be enabled in Firebase Authentication and
configured with credentials from that provider's developer console. Provider
credentials must be supplied through environment variables or native platform
configuration, never committed to source.

The app attempts to link provider credentials to an existing anonymous or
signed-in Firebase account. A provider cannot be removed if it is the user's
last remaining sign-in method. The profile sheet displays provider identities,
allows display-name updates, and can unlink additional providers.

Provider availability is public configuration stored at
`config/authProviders.enabled`. The app only renders providers in that list.
The seed script enables `password`, `google`, and `anonymous` by default.
Add `apple`, `facebook`, `github`, `microsoft`, `twitter`, or `yahoo` only
after the corresponding Firebase provider and OAuth credentials are configured.
