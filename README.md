# FIDALA App · Material 3 Expressive

A cross-platform Flutter habit tracker upgraded with **Material Design 3 Expressive** for Android (`com.fidala.app`) with a **Fidala** adaptive/monochrome launcher icon.

## Highlights (v2.0.1)
- **M3 Expressive design system:** `DynamicSchemeVariant.vibrant`, official `Springs`, `MaterialShapes` morphing avatars, `MaterialShapeBorder`, `LoadingIndicator.contained`, native `*Emphasized` typography tokens, and tonal `surfaceContainer*` contrast across light & dark themes.
- **Material You on Android 12+:** Live wallpaper dynamic color (`dynamic_color`) with habit accent harmonization, plus 5 curated seed palettes (led by **Fidala Violet**) and High Contrast toggle.
- **Expressive components:** Flowing `WavyCircularProgressIndicator` & `WavyLinearProgressIndicator`, `ConnectedButtonGroup`, `FloatingNavToolbar`, `ExpressiveFabMenu`, segmented grouped cards (`24dp` outer / `6dp` inner / `3dp` gap), and a confetti burst at 100%.
- **4 full destinations:**
  - **Today:** Wavy hero progress card, 7-day backfill strip, mood check-in chips, time-of-day filter, countable habits, swipe-right to check/increment, swipe-left to delete with Undo.
  - **Calendar:** Interactive monthly heatmap with habit filters and tap-to-toggle daily logs.
  - **Insights:** `7D / 30D / 90D` bento metrics, weekly pill bar chart, `MaterialShapes` milestones, and per-habit wavy progress.
  - **You:** Theme mode, wallpaper color, high contrast, palettes, haptics, demo history loader, JSON backup copy, and starter reset.
- **Android polish:** Edge-to-edge system bars, predictive back gesture support, `com.fidala.app` package ID, and **Fidala** adaptive + monochrome Material You launcher icon (`flutter_launcher_icons`).

## Automated CI & Downloads
Every push to `main` runs `.github/workflows/flutter.yml`:
1. **Analyze & Test** (`ubuntu-latest`): `flutter analyze` and `flutter test`
2. **Build Android APK** (`ubuntu-latest`): builds a clean `arm64-v8a` split APK, verifies `zipalign`, `apksigner` (`v2 + v3`), `aapt2`, and ABIs, and updates the rolling **`latest` GitHub Release**
3. **Verify iOS Build** (`macos-latest`): `flutter build ios --release --no-codesign`

### Install on Motorola Moto G15
1. Open the repository's **Releases** page and select **Latest Build**.
2. Tap `fidala-app-arm64.apk` to download directly (no unzipping needed).
3. Open it to install.
