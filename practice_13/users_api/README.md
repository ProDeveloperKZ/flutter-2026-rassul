# Users API (Practice 13 — Where Things Go)

Practice 13 refactors the users app into a strict feature-first layout (`lib/core/`, `lib/features/<name>/`), puts repositories behind `abstract interface class` seams with `HttpUserRepository` and `FakeUserRepository`, mirrors `test/` to `lib/`, extracts `const` sub-widgets so every `build()` stays under 60 lines, and enforces layer boundaries via `tool/check_layers.sh`.

## Run

Open `practice_13/users_api` (containing `pubspec.yaml`) in Android Studio, select **Pixel 7**, and run `lib/main.dart`:

```bash
flutter pub get
flutter run
```

See [NOTES.md](NOTES.md) for the layer check notes, why old self-constructing models fail at Arrange, extracted widgets vs helper methods, and the annotated `lat` stack trace.

## Verification Output

```text
$ flutter analyze
Analyzing users_api...
No issues found! (ran in 1.5s)

$ dart format --output=none --set-exit-if-changed .
Formatted 47 files (0 changed) in 0.05 seconds.

$ flutter test
00:01 +32: All tests passed!

$ ./tool/check_layers.sh
```
(No output from `./tool/check_layers.sh`, exit code `0`.)
