# Habit Streak (Flutter)

A minimal cross-platform **Android + iOS** habit tracker built to prove out a **phone-only** Flutter development workflow (no computer required) using GitHub Actions.

## Features
- Add, check off, and delete daily habits with undo
- Active streak tracking & 7-day completion strip
- Local persistence via `shared_preferences` (data stays saved across restarts)
- Built-in `ChangeNotifier` state management
- Adaptive Material 3 (Android) and Cupertino touches (iOS)

## Automated CI & Downloads
Every push to `main` runs `.github/workflows/flutter.yml`:
1. **Analyze & Test** (`ubuntu-latest`): `flutter analyze` and `flutter test`
2. **Build Android APK** (`ubuntu-latest`): builds an `arm64-v8a` release APK and updates the rolling **`latest` GitHub Release**
3. **Verify iOS Build** (`macos-latest`): runs `flutter build ios --release --no-codesign` to verify iOS compatibility without a Mac or Apple Developer account

### Install on Motorola Moto G15
1. Open the repository's **Releases** page on your phone browser and select **Latest Build**.
2. Tap `habit-streak-arm64.apk` to download directly (no unzipping needed).
3. Open the downloaded file and allow installing from your browser/Files app if prompted.

> Note: Test builds use Flutter's default debug signing key for easy sideloading. Before publishing to Google Play, configure a release keystore in GitHub Secrets.
