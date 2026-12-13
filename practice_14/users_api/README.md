# Users API (Practice 14 — Ship It)

Signed, obfuscated release build of the Users REST client with `applicationId` (`kz.rassul.users`), `version: 1.0.1+2`, compile-time `Env` configuration (`local`, `prod`, `USE_FAKES`), debug-only runtime host picker, custom adaptive icon & Android 12+ splash screen, `AboutScreen`, and GitHub Release `v1.0.1`.

## Screenshots

| Release About screen (Pixel 7) | GitHub Release `v1.0.1` |
| --- | --- |
| ![About release](screenshot_about_release.png) | ![GitHub release](screenshot_release_page.png) |

## Run & Build

```bash
flutter run                                                                                                    # 1. defaults (debug, local host)
flutter run --dart-define=USE_FAKES=true                                                                       # 2. offline demo mode with FakeUserRepository
flutter run --dart-define-from-file=env/local.json                                                             # 3. explicit local environment file
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json  # 4. signed release split APKs
```

## Pre-Release Checklist (14 / 14)

### Identity and version
- [x] `applicationId` / bundle id is final, reverse-domain — [`android/app/build.gradle.kts`](android/app/build.gradle.kts) (`kz.rassul.users`)
- [x] `version`: name bumped if users should notice; `+N` bumped always — [`pubspec.yaml`](pubspec.yaml) (`1.0.1+2`)
- [x] App name and icon are yours, not `"users_api"` and the Flutter logo — [`AndroidManifest.xml`](android/app/src/main/AndroidManifest.xml) (`Users`), [`assets/icon/icon.png`](assets/icon/icon.png)
- [x] Splash configured for Android 12+ — [`pubspec.yaml`](pubspec.yaml) (`flutter_native_splash`, [`assets/icon/splash12.png`](assets/icon/splash12.png))

### Code and config
- [x] `flutter analyze`: 0; `dart format`: clean; `flutter test`: green — `34` tests green (`dart format --output=none --set-exit-if-changed .`, `flutter analyze`, `flutter test`)
- [x] No `print()`; logs gated by `kDebugMode` — [`api_client.dart`](lib/core/api/api_client.dart), `grep -rn "print(" lib/` empty
- [x] No secrets in code or repo; env/signing files gitignored — [`.gitignore`](.gitignore) (`*.jks`, `android/key.properties`, `env/*.local.json`, `releases/`)
- [x] Permissions: only what you use; iOS usage strings written — [`AndroidManifest.xml`](android/app/src/main/AndroidManifest.xml) (`INTERNET`, `CAMERA`), [`Info.plist`](ios/Runner/Info.plist) (`NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`)
- [x] HTTPS only; timeout on every request — [`api_client.dart`](lib/core/api/api_client.dart) (`Uri.https`, `Duration(seconds: 10)`)

### Build and test
- [x] Release build with the production `--dart-define` — [`env/prod.json`](env/prod.json) (`--dart-define-from-file=env/prod.json`)
- [x] `--obfuscate` + `--split-debug-info`; symbols archived with the build — `releases/1.0.1+2/symbols/` (`gitignored`, see [`NOTES.md`](NOTES.md))
- [x] Installed from the APK on a Pixel 7 Android emulator (no physical phone available) — `adb install -r app-arm64-v8a-release.apk`, [`NOTES.md`](NOTES.md)
- [x] First launch, offline launch, denied permission handling, rotate — verified in Pixel 7 emulator & unit/widget suite ([`NOTES.md`](NOTES.md))
- [x] About screen shows the right version and host — [`screenshot_about_release.png`](screenshot_about_release.png) (`1.0.1 (2002)`, `release`, `prod`, `jsonplaceholder.typicode.com`)

See [`NOTES.md`](NOTES.md) for keystore certificate output, artefact sizes, symbolication command, and answers to Levels 1–5.

## Verification Output

```text
$ flutter analyze
Analyzing users_api...
No issues found! (ran in 14.8s)

$ dart format --output=none --set-exit-if-changed .
Formatted 52 files (0 changed) in 1.33 seconds.

$ flutter test
00:13 +34: All tests passed!

$ ./tool/check_layers.sh

$ grep -rn fromEnvironment lib/
lib/core/env.dart:2:  static const String host = String.fromEnvironment(
lib/core/env.dart:6:  static const bool useFakes = bool.fromEnvironment('USE_FAKES');
lib/core/env.dart:7:  static const String name = String.fromEnvironment(

$ git log --all --diff-filter=A --name-only | grep -e jks -e key.properties
(empty)
```
