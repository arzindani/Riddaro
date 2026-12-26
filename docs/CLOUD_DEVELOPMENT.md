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
