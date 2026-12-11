# Users — a Flutter REST client

A client for the JSONPlaceholder users API: list, details, a new user form, sign-in with a
token in secure storage, an offline cache and a profile photo.
Practices 11–14 of Mobile Development — Myrzabayev Ruslan.

## Run it

```bash
flutter pub get
flutter run                                              # defaults: local, public host
flutter run --dart-define=USE_FAKES=true                 # no network at all (demo mode)
flutter run --dart-define-from-file=env/local.json       # local environment
flutter build apk --release --dart-define-from-file=env/prod.json   # the release (Android)
flutter build macos --release --obfuscate --split-debug-info=build/symbols \
  --dart-define-from-file=env/prod.json                  # the release I actually build (macOS)
```

I only have a Mac, so I run it with `-d macos`. Any email + a password of 8+ characters
signs in.

## Architecture

- `lib/features/<name>/` — screen, `ChangeNotifier` model, repository, per feature
- `lib/core/api/` — `ApiClient` (`Uri.https`, 10 s timeout) and the sealed `ApiException`
- `UserRepository` is an interface: `HttpUserRepository` and `FakeUserRepository`;
  `main.dart` is the only place that picks one
- dependencies point down: screens → models → repositories → the world
  (`tool/check_layers.sh` proves it)
- `lib/core/env.dart` is the only file with `fromEnvironment`

## Quality checklist

All four from `./tool/run_checks.sh`, run on my Mac on 3 Dec 2026:

```
$ flutter analyze
Analyzing users_api...
No issues found! (ran in 1.7s)

$ dart format .
Formatted 53 files (0 changed) in 0.07 seconds.

$ flutter test
00:13 +51: All tests passed!

$ ./tool/check_layers.sh
$
```

51 tests, all offline: `fromJson` (valid user, wrong type, the planted `lat` bug),
`UsersModel` with `FakeUserRepository`, `MockClient` status mapping (404, 500, 401,
SocketException, timeout, bad JSON), the file cache, settings, auth, and widget tests
for the list, the offline view + Retry, the form and the camera permission.

## Pre-release checklist (Practice 14)

- [x] applicationId `kz.myrzabayev.users` — `android/app/build.gradle.kts`
- [x] versionCode / versionName from `flutter.*`, pubspec bumped to `1.0.1+2`
- [x] `*.jks`, `*.keystore`, `android/key.properties` in `.gitignore`
- [ ] release signed with my upload key — needs the Android SDK, not installed on this Mac
- [ ] keystore backed up outside this laptop — no keystore yet (see above)
- [x] `lib/core/env.dart` is the only `fromEnvironment` — `grep -rn fromEnvironment lib/`
- [x] `USE_FAKES=true` runs with no network
- [x] INTERNET permission in the main `AndroidManifest.xml`
- [x] my icon (adaptive) and splash (Android 12 too), name "Users"
- [x] About shows version, build, mode, ENV, host; licences page
- [x] developer host switch only behind `kDebugMode`
- [x] `--obfuscate --split-debug-info`, symbols archived in `releases/1.0.1+2/` — macOS build:
  `Users-1.0.1+2-macos.zip` + `symbols/app.darwin-{arm64,x86_64}.symbols` (folder gitignored)
- [x] macOS identity: `Users.app`, bundle id `kz.myrzabayev.users`, `network.client` entitlement
- [ ] release installed from the file and opened — `screenshot_about_release.png`
- [x] GitHub Release v1.0.1 with the build attached — https://github.com/Rusikkooo/Flutter2026/releases/tag/v1.0.1 (`screenshot_release_page.png` to add)
