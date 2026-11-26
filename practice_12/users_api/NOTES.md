# Practice 12 — Survive a Restart

## Level 1 — Package evaluation (before `flutter pub add`)

1. **`shared_preferences` (`^2.5.6`):** Verified publisher `flutter.dev`, released October 2026 (`2.5.6`), supports Android, iOS, macOS, Windows, Linux, and web, 160/160 pub points, actively maintained in `flutter/packages` (321 monorepo open issues with commits on 25 Nov 2026), depends only on `flutter` and its federated platform packages, BSD-3-Clause licence.
2. **`flutter_secure_storage` (`^11.2.0`):** Verified publisher `steenbakker.dev`, released September 2026 (`11.2.0`), supports Android, iOS, macOS, Windows, Linux, and web, 160/160 pub points, 27 open issues with recent commits in November 2026, depends on `flutter`, `meta`, and its platform packages, BSD-3-Clause licence.
3. **`path_provider` (`^2.1.6`):** Verified publisher `flutter.dev`, released June 2026 (`2.1.6`), supports Android, iOS, macOS, Windows, and Linux (no web), 160/160 pub points, maintained in `flutter/packages` (321 monorepo open issues, commits on 25 Nov 2026), depends only on `flutter` and its platform packages, BSD-3-Clause licence.
4. **`image_picker` (`^1.2.4`):** Verified publisher `flutter.dev`, released October 2026 (`1.2.4`), supports Android, iOS, macOS, Windows, Linux, and web, 160/160 pub points, maintained in `flutter/packages` (321 monorepo open issues, commits on 25 Nov 2026), depends only on `flutter` and its platform packages, Apache-2.0 / BSD-3-Clause licence.
5. **`permission_handler` (`^13.0.2`):** Verified publisher `baseflow.com`, released September 2026 (`13.0.2`), supports Android, iOS, Windows, and web (no macOS/Linux), 160/160 pub points, 158 open issues with commits in November 2026, depends on `flutter`, `meta`, and its platform packages, MIT licence.
6. **`url_launcher` (`^6.3.3`):** Verified publisher `flutter.dev`, released October 2026 (`6.3.3`), supports Android, iOS, macOS, Windows, Linux, and web, 160/160 pub points, maintained in `flutter/packages` (321 monorepo open issues, commits on 25 Nov 2026), depends only on `flutter` and its platform packages, BSD-3-Clause licence.

### Carets, `pubspec.lock`, and `flutter pub outdated`

- **Exact resolved version of `http` in `pubspec.lock`:** `1.6.0`.
- **What `^1.2.0` accepts and refuses:** `^1.2.0` is equivalent to `>=1.2.0 <2.0.0`. It accepts patch and minor updates (`1.2.0`, `1.2.9`, `1.6.0`) and refuses anything below `1.2.0` or major `2.0.0` and above (because major bumps may break the API).
- **Why `pubspec.lock` is committed for an app:** Every developer and build machine resolves the exact same direct and transitive package versions instead of silently drifting when a new release lands on `pub.dev` (unlike a reusable library package, which omits `pubspec.lock` so consumers stay flexible).
- **Exact-pin experiment (no caret):** Changing `http: ^1.6.0` to exact `http: 1.2.0` fails version solving because `permission_handler ^13.0.2` (via `permission_handler_html`) requires `web >=0.5.1 <2.0.0`, whereas `http 1.2.0` depends on `web >=0.3.0 <0.5.0`. Pinning exact `http: 1.5.0` without a caret locks `pubspec.lock` to `1.5.0` and makes `flutter pub outdated` show `http *1.5.0  *1.5.0  1.6.0  1.6.0` (newer `1.6.0` is unavailable under the constraint) until the `^` caret is restored.
- **Package from `flutter pub outdated` not upgraded and why:** `cupertino_icons` stays at `1.0.9` even though `2.0.0` is resolvable and latest because `pubspec.yaml` constrains it with `^1.0.8` (`<2.0.0`, blocked by major version); transitive `shared_preferences_foundation` stays at `2.5.7` (`2.6.2` upgradable) because `pubspec.lock` holds the resolved version until `flutter pub upgrade`.

## Level 2 — Reading preferences before `runApp`

- `main()` calls `WidgetsFlutterBinding.ensureInitialized()`, reads `darkMode` (`?? false`), `cityFilter` (`String?`), and `avatarPath` (`String?`) from `SharedPreferencesAsync` **before** calling `runApp`. Moving `getBool` after `runApp` creates one light frame before switching to dark mode (a visible flash).
- `SettingsModel.setDark`, `setCity`, and `setAvatarPath` update the in-memory field and call `notifyListeners()` **first**, before awaiting the disk write, so UI transitions never block on I/O.

## Level 3 — Secure token storage & platform surprises

- **Where `prefs.setString('token', ...)` would store it:**
  - Android: plain XML/preferences file in `/data/data/com.example.users_api/shared_prefs/FlutterSharedPreferences.xml` (or DataStore file in the app data directory).
  - iOS: plain plist file in `Library/Preferences/<bundle-id>.plist`.
- **Who can read plain preferences:** Device backups (`adb backup` / Finder or iTunes backups), anyone with root/jailbreak access, or anyone attaching a USB debug cable (`adb shell run-as` on debug builds).
- **Two platform surprises:**
  1. **iOS Keychain:** Keychain entries can **survive app uninstallation** on iOS. Reinstalling the app can still find an old token unless the app explicitly clears it on a fresh install.
  2. **Android Keystore:** Keys backed by screen-lock credentials can be **invalidated or lose protection** if the user removes or changes the device's screen lock (PIN/pattern/biometric).

## Level 4 — Durable cache in Documents vs Temporary

- `UsersCache` uses `getApplicationDocumentsDirectory()` (`users.json`), never a hard-coded path and never `getTemporaryDirectory()`.
- `getTemporaryDirectory()` maps to the OS cache folder, which the system or **Settings → Apps → Storage → Clear cache** removes without error, wiping offline data. Documents persists across restarts and cache clears.

## Level 5 — Permissions (`image_picker` + `permission_handler`) & `url_launcher`

- **Android camera permission sequence (verified on Pixel 7, Android 15 / API 35):**
  1. 1st tap **Take photo** → system dialog → tap **Don't allow** → returns `PermissionStatus.denied` → SnackBar explanation.
  2. 2nd tap **Take photo** → system dialog → tap **Don't allow** → Android 15 returns `PermissionStatus.permanentlyDenied` immediately after the second denial (or on the 3rd tap if `denied`), triggering our custom `AlertDialog`.
  3. 3rd tap **Take photo** → **no system dialog** appears; `Permission.camera.request()` immediately returns `PermissionStatus.permanentlyDenied` → our `AlertDialog` opens → tapping **Open settings** calls `openAppSettings()` and opens the Android App Info page for `users_api`.
- **iOS permission sequence:** After **1** "Don't Allow" tap on the iOS system prompt, iOS never asks again and reports `permanentlyDenied`; the app must send the user to Settings.
- **Fourth iOS Photos state:** `limited` (`PermissionStatus.limited`, introduced in iOS 14+ when the user grants access only to selected photos).
- **`url_launcher` without scheme:** `launchUrl(Uri.parse('kbtu.edu.kz'))` has no URI scheme, so `launchUrl` returns `false` and nothing opens; prepending `https://` (`Uri.parse('https://kbtu.edu.kz')`) matches the `<queries>` `VIEW` intent for `https` and opens the browser.
