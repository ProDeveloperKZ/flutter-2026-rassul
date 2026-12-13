# Practice 14 — Ship It Notes

## Level 1 — Identity & Versioning (`version: 1.0.1+2`)

- **`1.0.1` (`versionName` / `CFBundleShortVersionString`):** human-readable SemVer string (`MAJOR.minor.patch`) shown in store listings, About screens, and support tickets.
- **`+2` (`versionCode` / `CFBundleVersion`):** strictly increasing integer read by Google Play and App Store Connect; if an upload repeats or lowers `+N`, the store rejects it.
- Both come from `pubspec.yaml` through `flutter.versionCode` and `flutter.versionName` inside `android/app/build.gradle.kts`. Note that `--split-per-abi` prepends an ABI multiplier (`arm64-v8a` = `2 * 1000 + 2 = 2002` in `About`, while the universal `.aab` carries `2`).
- **Store upload-rejection lesson:** If `defaultConfig.versionCode` in `android/app/build.gradle.kts` were hard-coded to `1`, bumping `pubspec.yaml` to `+2` or `+3` would have no effect and Play Console would reject every subsequent upload; reading `flutter.versionCode` prevents that mistake.

## Level 2 — Signing, Backup & Key Leak Response

- `.gitignore` was updated and committed **before** generating any keystore so `*.jks`, `*.keystore`, `android/key.properties`, `env/*.local.json`, and `releases/` never enter Git history.
- The upload keystore lives outside all Git repositories at `~/upload-keystore.jks` with an off-repo backup at `~/Documents/keystore-backup/upload-keystore.jks` (passwords are kept only in local gitignored `android/key.properties`, never in notes or Git).

### Certificate verification output

AGP signs modern release APKs with APK Signature Scheme v2 by default (`keytool -printcert -jarfile` only inspects legacy v1 JAR signatures and reports `Not a signed jar file`), so both `apksigner` (APK) and `keytool` (AAB) were verified:

```text
$ apksigner verify --print-certs --verbose build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
Verifies
Verified using v1 scheme (JAR signing): false
Verified using v2 scheme (APK Signature Scheme v2): true
Number of signers: 1
Signer #1 certificate DN: CN=Rassul, OU=Mobile Dev, O=KBTU, L=Almaty, ST=Almaty, C=KZ
Signer #1 certificate SHA-256 digest: f4505fd6ac409f62e628e70e308508ff8b0b512c881ccffc6b86b15578acc4e0
```

```text
$ keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab
Signer #1:

Certificate #1:
Owner: CN=Rassul, OU=Mobile Dev, O=KBTU, L=Almaty, ST=Almaty, C=KZ
Issuer: CN=Rassul, OU=Mobile Dev, O=KBTU, L=Almaty, ST=Almaty, C=KZ
Serial number: 26fbc7639018e1ec
Valid from: Sun Dec 13 14:47:12 GMT+05:00 2026 until: Thu Apr 30 14:47:12 GMT+05:00 2054
Certificate fingerprints:
	 SHA1: 5D:A2:AA:69:EB:AD:70:D5:7C:71:EE:E3:B7:EE:A4:69:62:22:6A:21
	 SHA256: F4:50:5F:D6:AC:40:9F:62:E6:28:E7:0E:30:85:08:FF:8B:0B:51:2C:88:1C:CF:FC:6B:86:B1:55:78:AC:C4:E0
```

### If `upload-keystore.jks` and `android/key.properties` were committed publicly

- **What a classmate could do:** Because the keystore proves update authorship for `applicationId = "kz.rassul.users"`, anyone holding the `.jks` + passwords can sign an arbitrary APK/AAB with `versionCode > 2` and distribute or push malicious updates as the app.
- **What Play App Signing changes:** If Play App Signing is enabled on first upload, Google holds the final app-signing key and your `.jks` is only an *upload key* — you can request an upload-key reset in Play Console, generate a new keystore, and keep updating existing users under the same `applicationId`. Without Play App Signing, once published you would have to abandon the app and ship under a new `applicationId`.
- **Two commands to scrub a leaked file from Git history** (after rotating the compromised key):

```bash
git filter-repo --invert-paths --path android/key.properties --path upload-keystore.jks
git push --force --all
```

## Level 3 — Environments (`Env`) vs Runtime Host Switch

- `String.fromEnvironment` / `bool.fromEnvironment` only evaluate `const` values baked in at compile time (`Env.host`, `Env.useFakes`, `Env.name` in `lib/core/env.dart`). A user or QA tester cannot modify a compile-time constant inside a running app.
- Therefore the `Developer: API host` picker reads/writes `SettingsModel.devApiHost` in `shared_preferences` and is guarded strictly by `if (kDebugMode)` in `SettingsScreen` and `ApiClient.activeHost`, so release AOT builds tree-shake it out and always use `Env.host` (`prod.json`).

## Level 5 — Build Artefact Sizes, Obfuscation & Emulator Verification

- **Measured artefact sizes (`1.0.1+2`):**
  - `build/app/outputs/flutter-apk/app-debug.apk`: `155M` (contains Dart JIT VM, compiler, debug symbols, all ABIs)
  - `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`: `18.0MB` (`17M` on disk — AOT `arm64-v8a`, obfuscated, R8 minified, tree-shaken icons)
  - `build/app/outputs/bundle/release/app-release.aab`: `49.3MB` (`47M` on disk — Play Store upload bundle)
- **Archived per-release outputs (gitignored in `releases/1.0.1+2/`):** `app-arm64-v8a-release.apk`, `app-release.aab`, and `symbols/` (`app.android-arm64.symbols`, `app.android-arm.symbols`, `app.android-x64.symbols`).
- **Obfuscated crash symbolication:** Without `--split-debug-info` symbols, a release crash reports opaque instruction offsets such as:

```text
#00 abs 0000007a3f2c1e4c _kDartIsolateSnapshotInstructions+0x1a2b4c
#01 abs 0000007a3f2c0d10 _kDartIsolateSnapshotInstructions+0x1a1a10
```

Using the archived symbols for that exact build restores Dart file names, classes, and line numbers:

```bash
flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols
```

- **Device verification notes (Pixel 7 API 35 emulator):** No physical Android device was available, so the signed `app-arm64-v8a-release.apk` was installed directly via `adb install -r` onto the Pixel 7 Android emulator (`emulator-5554`):
  - Cold launch & login succeeded against live `https://jsonplaceholder.typicode.com` (10 users loaded, proving main-manifest `INTERNET` permission, `prod.json` host baking, and R8 compatibility).
  - Settings showed no `Developer: API host` tile; About displayed `Version: 1.0.1 (2002)`, `Build mode: release`, `Environment: prod`, `API host: jsonplaceholder.typicode.com`, and `Open-source licences` (`screenshot_about_release.png`).
  - Orientation rotation preserved screen layout; cold offline relaunch (`wifi` and `mobile data` disabled) displayed `Saved data · no connection` banner with all 10 cached users and `Retry`.
