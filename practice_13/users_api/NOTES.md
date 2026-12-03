# Practice 13 — Where Things Go

## Level 1 — Feature-first & layer boundary (`tool/check_layers.sh`)

- `lib/` is split into `lib/core/` (`api/`, `storage/`, `env.dart`) and `lib/features/` (`users/`, `auth/`, `settings/`, `profile/`), with `test/` mirroring `lib/features/` plus `test/fakes/`.
- `tool/check_layers.sh` enforces both dependency rules:
  1. `grep -rl "package:http" lib/ | grep -v -e "core/api" -e "_repository.dart"` — fails if anything outside `core/api` or `*_repository.dart` imports `package:http`.
  2. `grep -rl "package:flutter/material" lib/ | grep -e "_model.dart" -e "_repository.dart" -e "core/api"` — fails if any model, repository, or API client imports Flutter's UI layer.
- Intentional break check: adding `import 'package:http/http.dart' as http;` to `lib/features/users/users_screen.dart` still compiles and runs in Dart, because the compiler has no opinion about architecture layers, whereas `./tool/check_layers.sh` immediately prints `lib/features/users/users_screen.dart` and exits non-zero until the import is removed.

## Level 2 — Interfaces, fakes & why the old model failed at Arrange

- `UserRepository` is an `abstract interface class` implemented by `HttpUserRepository` (real network + disk cache) and `FakeUserRepository` (in-memory demo/test implementation).
- `HttpUserRepository(` appears exactly once inside `lib/` (excluding its own constructor declaration): in `lib/main.dart`, right above the commented `// final UserRepository repo = FakeUserRepository();` demo switch.
- Trying to write `"NoConnection sets error"` against an old `UsersModel` that constructs its own `HttpUserRepository` (or calls `http.Client()` directly) fails at the **arrange** step: there is no constructor seam to pass a failing fake repository, so the test cannot set up an offline failure without touching real DNS/network.

## Level 4 — Extracted widgets vs `_buildHeader()` methods

- A standalone `const` `StatelessWidget` can be marked `const`, gets its own `Element` and isolated rebuild scope in the tree, appears by class name in Flutter DevTools / "Track widget rebuilds", and can be pumped and tested directly with `pumpWidget`.
- A helper method like `_buildHeader()` returns inline widgets inside the parent's `build()`, cannot be `const`, and always rebuilds whenever the parent rebuilds.
- All `build()` methods across `lib/` are under 60 lines (ranging from 11 to 56 lines).

## Level 5 — Reading a real stack trace & reproducing the `lat` bug

Planted contract violation: user `1` (`Leanne Graham`) arrived with `"lat": -37.3159` (`double`) instead of `"-37.3159"` (`String`) inside `address.geo`, run through `UsersModel.load()` before repository exception mapping.

### Captured verbatim trace

```text
type 'double' is not a subtype of type 'String' in type cast
#0      new Geo.fromJson (package:users_api/features/users/user.dart:11:37)
#1      new Address.fromJson (package:users_api/features/users/user.dart:53:16)
#2      new User.fromJson (package:users_api/features/users/user.dart:117:24)
#3      _UnmappedBrokenLatRepo.getAll (file:///.../capture_lat_trace_test.dart:29:26)
<asynchronous suspension>
#4      UsersModel.load (package:users_api/features/users/users_model.dart:22:22)
<asynchronous suspension>
#5      main.<anonymous closure> (file:///.../capture_lat_trace_test.dart:46:7)
<asynchronous suspension>
```

### Annotation

1. **Message:** `type 'double' is not a subtype of type 'String' in type cast`
2. **First frame (`#0`):** `new Geo.fromJson (package:users_api/features/users/user.dart:11:37)` — line `11`, column `37`, directly at `json['lat'] as String`.
3. **Call path to `UsersModel.load`:** `Geo.fromJson` (`user.dart:11:37`) ← `Address.fromJson` (`user.dart:53:16`) ← `User.fromJson` (`user.dart:117:24`) ← repository `getAll()` ← `<asynchronous suspension>` ← `UsersModel.load` (`users_model.dart:22:22`).
4. **Input data that caused it:** field `address.geo.lat` on user `1` (`Leanne Graham`), holding a JSON number `-37.3159` (`double`) instead of the expected `String`.
5. **Why `#0` is the right place to throw and the wrong place to fix:** `Geo.fromJson` enforces the schema claim immediately at the broken field rather than silently guessing or coercing bad data, while the repository (`HttpUserRepository`) is the right layer to catch `TypeError`/`FormatException` and map it to `BadResponseException` so `UsersModel` and `UsersScreen` render `GenericErrorView` instead of crashing.
