# Users API (Practice 12 — Survive a Restart)

Practice 12 builds on Practice 11 by persisting settings, auth tokens, cached users, and a profile photo across app restarts and offline launches, plus handling runtime camera permissions and external links.

## Run

Open this directory (`practice_12/users_api`, containing `pubspec.yaml`) in Android Studio, select **Pixel 7**, and run `lib/main.dart`:

```bash
flutter pub get
flutter run
```

## Verification

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
grep -rn "package:http" lib/
```

See [NOTES.md](NOTES.md) for the six package verdicts, `pubspec.lock` / caret notes, storage security notes, and Android/iOS permission behavior.

![Offline cached list with stale banner](screenshot_offline_banner.png)
![Custom permanently-denied camera permission dialog](screenshot_permission_dialog.png)
