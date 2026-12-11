# Practice 11 — Level 1: Postman first

Requests were checked with `curl` against `https://jsonplaceholder.typicode.com`.

## Observed responses

| Request       | Status| Content-Type | Body / shape |
| `GET /users` | 200 | `application/json; charset=utf-8` | Array of 10 user objects. |
| `GET /users/1` | 200 | `application/json; charset=utf-8` | One user object. |
| `GET /users/999` | 404 | `application/json; charset=utf-8` | Empty JSON object: `{}`. |
| `POST /users` with `{"name":"Test User","username":"testuser","email":"test@example.com"}` and `Content-Type: application/json` | 201 | `application/json; charset=utf-8` | Echoes the submitted fields and adds `"id": 11`. |
| `GET /users?id=3` | 200 | `application/json; charset=utf-8` | Array containing one user (id `3`), not a single object. |

JSONPlaceholder simulates writes: the POST response does not mean a user was permanently stored.

## User 1

`GET /users/1` returned:

```json
{
  "id": 1,
  "name": "Leanne Graham",
  "username": "Bret",
  "email": "Sincere@april.biz",
  "address": {
    "street": "Kulas Light",
    "suite": "Apt. 556",
    "city": "Gwenborough",
    "zipcode": "92998-3874",
    "geo": {
      "lat": "-37.3159",
      "lng": "81.1496"
    }
  },
  "phone": "1-770-736-8031 x56442",
  "website": "hildegard.org",
  "company": {
    "name": "Romaguera-Crona",
    "catchPhrase": "Multi-layered client-server neural-net",
    "bs": "harness real-time e-markets"
  }
}
```

`address` and `company` are nested objects; `address.geo` is nested twice. Every field below was present and non-null in the observed user. The response alone does not establish a general API guarantee about missing or null values; Level 2 specifically requires treating `website` as optional.

## User fields

| Field | JSON type | Dart type | Nullable? |
|---|---|---|---|
| `id` | number (integer) | `int` | No in observed JSON |
| `name` | string | `String` | No in observed JSON |
| `username` | string | `String` | No in observed JSON |
| `email` | string | `String` | No in observed JSON |
| `address` | object | `Address` | No in observed JSON |
| `phone` | string | `String` | No in observed JSON |
| `website` | string | `String?` | Optional per Level 2 instructions; present in observed JSON |
| `company` | object | `Company` | No in observed JSON |

## Address fields

| Field | JSON type | Dart type | Nullable? |
|---|---|---|---|
| `street` | string | `String` | No in observed JSON |
| `suite` | string | `String` | No in observed JSON |
| `city` | string | `String` | No in observed JSON |
| `zipcode` | string | `String` | No in observed JSON |
| `geo` | object | `Geo` | No in observed JSON |

### Geo fields (`address.geo`)

| Field | JSON type | Dart type | Nullable? |
|---|---|---|---|
| `lat` | string | `double` (parse the string) | No in observed JSON |
| `lng` | string | `double` (parse the string) | No in observed JSON |

## Company fields

| Field | JSON type | Dart type | Nullable? |
|---|---|---|---|
| `name` | string | `String` | No in observed JSON |
| `catchPhrase` | string | `String` | No in observed JSON |
| `bs` | string | `String` | No in observed JSON |

## Level 2 — model

Implemented `Geo`, `Address`, and `User` in `lib/features/users/user.dart`.
Coordinates are parsed from JSON strings into `double`; `website` is
`String?`; and `phoneDigits` removes all phone characters except digits and
`+`. The company is represented as a named record and includes `bs` as well as
`name` and `catchPhrase`, so serialization preserves the full server response.
Model tests cover parsing, JSON round-tripping, an absent website, phone
normalization, and equality by user ID.

## Level 3 — API client and repository

Added `ApiException` types, an injected `http.Client` with a 10-second
timeout, status and JSON error mapping, and `UserRepository` methods for
listing, retrieving, and creating users. Repository methods return `User`
models and build HTTPS URIs with `Uri.https`. API and repository tests use
mock responses to check request construction and exception handling.

The live API check was run from `main()` during Level 3; its output included
all 10 names, `not found`, and `Created user id: 11`. Level 4 replaces that
temporary check with the actual users screen and its initial load.

## Level 4 — repository to screen

Added `UsersModel` for loading, users, and API error state; `main()` now wires
it once through `ChangeNotifierProvider`. `UsersScreen` exhaustively displays
each sealed API error, and supports retry and pull-to-refresh. The list opens a
detail screen with the user's fields. Widget tests cover loading, navigation
to details, and retry after a network error.

## Level 5 — network failures and creating users

Added a New user form with required name and username fields and email
validation. Saving goes through `UsersModel.createUser`, adds the server's
returned user at the top of the list, disables Save while the request is in
flight, and prevents duplicate submissions. Server and invalid-response errors
show a SnackBar without closing the form.
Enabled the `unawaited_futures` lint and marked intentional fire-and-forget
loads explicitly. Android's internet permission is declared in the main
manifest.

Automated tests simulate both network cases: a socket failure is immediate and
the client's request timeout is 10 seconds; both become
`NoConnectionException` and the same Offline view. These are simulated test
results, not timings measured on a physical phone. To complete the device
evidence, test airplane mode and a Wi-Fi/hotspot without internet, record the
observed times below, and capture the corresponding DevTools Network entries
as `screenshot_timeout.png` and `screenshot_200.png`.

| Device test | Observed time |
|---|---|
| Airplane mode / no route | Not measured on a physical device |
| Wi-Fi connected without internet / request timeout | Not measured on a physical device |

---

# Practice 12 — Level 1: Read a package page

Checked on pub.dev on 25 Nov 2026, before `flutter pub add`. Order of each verdict:
publisher → last release → platforms → pub points → issues vs. activity → dependencies → licence.

## Verdicts

- **shared_preferences** — Verified publisher flutter.dev, released Oct 2026 (2.5.6), all six platforms, 160/160 points, ~16 open issues in the flutter/flutter tracker with issues still being filed and fixed, depends only on its own platform implementations, BSD-3-Clause.
- **flutter_secure_storage** — Verified publisher steenbakker.dev (community maintainer, not flutter.dev), released Sep 2026 (11.2.0), all six platforms, 160/160 points, ~12 open issues with new ones filed in Nov 2026 so the repo is active, depends on its platform implementations plus `meta`, BSD-3-Clause.
- **path_provider** — Verified publisher flutter.dev, released Jun 2026 (2.1.6), five platforms (no web, because the web has no file system), 160/160 points, ~22 open issues in the flutter/flutter tracker, depends only on its platform implementations, BSD-3-Clause.
- **image_picker** — Verified publisher flutter.dev, released Oct 2026 (1.2.4), all six platforms, 160/160 points, ~87 open issues (the most of the flutter.dev ones: cameras differ by device), depends only on its platform implementations, Apache-2.0 + BSD-3-Clause.
- **permission_handler** — Verified publisher baseflow.com (a company, not flutter.dev), released Sep 2026 (13.0.2), four platforms (Android, iOS, web, Windows; no macOS or Linux), 160/160 points, ~130 open issues but new issues are still triaged in Nov 2026, depends on its platform implementations plus `meta`, MIT.
- **url_launcher** — Verified publisher flutter.dev, released Oct 2026 (6.3.3), all six platforms, 160/160 points, ~34 open issues in the flutter/flutter tracker, depends only on its platform implementations, BSD-3-Clause.

Release months are converted from pub.dev's "N days ago". Issue counts for the flutter.dev packages are the label-filtered counts in the shared flutter/flutter tracker.

## What `flutter pub add` wrote

One command for all six:

```bash
flutter pub add shared_preferences flutter_secure_storage path_provider image_picker permission_handler url_launcher
```

```yaml
shared_preferences: ^2.5.6
flutter_secure_storage: ^11.2.0
path_provider: ^2.1.6
image_picker: ^1.2.4
permission_handler: ^13.0.2
url_launcher: ^6.3.3
```

Every constraint has a caret, set to the latest version at the time of adding.

## The caret and pubspec.lock

- `pubspec.yaml` says `http: ^1.6.0`. `pubspec.lock` resolved **http 1.6.0** exactly.
- **`^1.2.0` means `>=1.2.0 <2.0.0`.**
  - Accepts: 1.2.0, 1.2.1, 1.4.0, 1.6.0, 1.99.x. These are minor and patch releases, which by semver must not break the API.
  - Refuses: 1.1.x and below (older than the minimum we tested with), and 2.0.0 and above (a new major version may break the API).
- **Why `pubspec.lock` is committed for an app:** the caret is a range, and the lock is the exact answer pub chose within that range. Committing it means every machine (mine, the teacher's, CI) builds with the same versions, so "works on my machine" stays true. A *library* does not commit its lock, because the app that uses it does the resolving.

## `flutter pub outdated`

`cupertino_icons` is at **1.0.9**, but **2.0.0** exists. It was not upgraded because `^1.0.8` only allows `<2.0.0`, and 2.0.0 is a new major version. To get it I would have to change the constraint myself (`flutter pub upgrade --major-versions`) after checking what broke.

Several transitive packages, for example `shared_preferences_foundation` 2.5.7 → 2.6.2, are "upgradable" but are kept by the lock until I run `flutter pub upgrade`.

## Break it on purpose: no caret

1. I set `http: 1.2.0` (no caret) and ran `flutter pub get`. **Version solving failed:** `permission_handler ^13.0.2` needs `web >=0.5.1`, and `http 1.2.0` needs `web <0.5.0`. An exact pin cannot move to avoid a conflict, while a caret range can.
2. Then I pinned a compatible exact version, `http: 1.4.0`. The lock changed to **exactly 1.4.0** (`< http 1.4.0 (was 1.6.0) (1.6.0 available)`), and `pub outdated` showed `http *1.4.0 | Upgradable *1.4.0 | Resolvable 1.6.0 | Latest 1.6.0`. Newer versions exist but are unavailable to `pub upgrade`, because the pin forbids them.
3. I put the caret back (`http: ^1.6.0`) and ran `flutter pub get`. The lock is back on 1.6.0, and `flutter analyze` reports no issues.

---

# Practice 12 — Level 3: A token that persists safely

## How it is wired

- `SecureStore` (`lib/core/storage/secure_store.dart`) is the only class that touches the token. It wraps `const FlutterSecureStorage()` with `saveToken`, `readToken` and `clear`.
- `main()` reads the token before `runApp` and hands it to `AuthModel`, so a signed-in user never sees a flash of the login screen.
- `ApiClient` gets the `SecureStore` through its constructor and builds the headers for every request:
  `if (await _store.readToken() case final t?) 'Authorization': 'Bearer $t'`.
  `UserRepository` no longer touches headers, so it never sees the token, and the screens never see the header.
- Sign out deletes the token first and only then switches the UI.
- The token is never printed or logged. The only way to see it is the `kDebugMode` "Copy token to clipboard" button. `kDebugMode` is a compile-time constant, so release builds do not contain that button at all.
- `android:allowBackup="false"`: an Android backup restored to another device carries data the Keystore key can no longer decrypt. The package README warns about this.

## Why not `prefs.setString('token', …)`

shared_preferences writes a **plain, unencrypted file** inside the app folder:

- **Android:** `SharedPreferencesAsync` writes to `/data/data/<package>/files/datastore/…preferences_pb`, and the legacy API writes to `shared_prefs/FlutterSharedPreferences.xml`.
- **iOS:** `Library/Preferences/<bundle-id>.plist`.

Who can read that file:

- **A backup:** Android auto-backup to Google Drive or `adb backup`, or an unencrypted iTunes/Finder backup. The token leaves the phone as plain text.
- **Root / jailbreak:** any process with root reads any app folder.
- **A cable:** `adb shell run-as <package>` on a debuggable build, or a desktop backup tool.

Whoever has the token *is* the user for the server.

The Keychain / Keystore encrypt the value with a key held by the OS, often in hardware, and the key never leaves the device.

## Two platform surprises

- **iOS: the Keychain survives an uninstall.** Delete the app, reinstall it, and the old token is still there, so the "fresh" install starts signed in. The usual fix: keep a `firstRun` flag in shared_preferences, which *is* wiped on uninstall, and clear the Keychain when the flag is missing.
- **Android: removing the lock screen can invalidate Keystore keys.** If the user removes the PIN or pattern (or adds a fingerprint, for keys bound to authentication), the key can become permanently invalid. Reading then throws instead of returning the old value. `SecureStore.readToken()` catches that `PlatformException`, deletes the broken value and returns `null`, so the user simply signs in again instead of the app crashing on startup.
- **macOS (found while testing):** the modern data-protection keychain needs the `keychain-access-groups` entitlement, and Xcode refuses that entitlement without a paid development certificate ("Runner has entitlements that require signing with a development certificate"). Without it, the write fails with a `PlatformException`. `SecureStore` therefore uses `MacOsOptions(usesDataProtectionKeychain: false)`: the legacy login keychain, still encrypted by the OS. iOS and Android are unaffected.

---

# Practice 12 — Level 4: The offline list

## How it is wired

- `UsersCache` (`lib/features/users/users_cache.dart`) keeps `users.json` in `getApplicationDocumentsDirectory()`. There is no hard-coded path, because the folder differs per platform and per install. It does not use `getTemporaryDirectory()`.
  - `save(list)` writes `jsonEncode([for (final u in list) u.toJson()])`.
  - `load()` returns `null` when the file does not exist. A corrupted file also counts as `null`, so it means "no cache" rather than a crash.
- `UserRepository.getAll()` returns a record `({List<User> items, bool fromCache})`:
  - **Online:** fetch, then `_cache.save(fresh)`, then return `(items: fresh, fromCache: false)`.
  - **`NoConnectionException` with a saved list:** return `(items: saved, fromCache: true)`.
  - **`NoConnectionException` with nothing saved:** `rethrow`, which shows the honest Offline screen, not an empty list.
  - **Server errors (5xx, 404, …) are *not* hidden behind the cache.** Only "no connection" falls back to it.
- `UsersModel.fromCache` drives a `MaterialBanner` reading "Saved data · no connection · Retry" above the list. When the list is fresh, nothing is shown.
- A reload keeps the current list on screen under a thin progress bar, so Retry in airplane mode keeps both the users and the banner.

## The three places to keep things

| What | Where | Why |
|---|---|---|
| Settings (dark mode, city) | shared_preferences | Small key → value pairs, not secret |
| Token | flutter_secure_storage | Lets someone *be* you, so it must be encrypted by the OS |
| Data (users list) | a file in Documents | Can be large; must survive until the app is deleted |
| — | ~~Temporary~~ | The OS may empty it at any time |

## Break it on purpose: Temporary

With `getTemporaryDirectory()` instead of Documents, Android Settings → Apps → users_api → Storage → **Clear cache** deletes `users.json`. Reopening the app offline then shows the Offline screen: the list is gone and there is no error. The OS kept the promise the directory's name made: *temporary* means "we may delete this whenever we need space". Documents is only removed with the app.

---

# Practice 12 — Level 5: A photo and a No

## Declared first

- **Android** (`AndroidManifest.xml`): `<uses-permission android:name="android.permission.CAMERA" />`, plus a `<queries>` block for `https`, `mailto`, `tel` and `IMAGE_CAPTURE`. Since Android 11 an app cannot even see which other apps handle a scheme unless it declares it.
- **iOS** (`Info.plist`): `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription`, each with a sentence a user would accept. Without the key iOS kills the app the moment the camera is touched. With Swift Package Manager, `permission_handler` also uses these keys to decide which permissions to compile in. A missing key means a status of `denied` forever.
- **macOS:** `com.apple.security.files.user-selected.read-only`, so "Choose photo" can read the picked file inside the sandbox. `permission_handler` does not support macOS at all, and image_picker has no camera there. On desktop, "Take photo" says so in a SnackBar instead of crashing.

## The flow

- **"Choose photo"** calls `ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1024, imageQuality: 85)`. The system photo picker needs no runtime permission.
- **"Take photo"** calls `Permission.camera.request()` **at the tap**, never in `initState`. Then an exhaustive `switch`:
  - `granted` (and `limited` / `provisional`): open the camera.
  - `denied`: a SnackBar explains that the app works without a photo.
  - `restricted`: a SnackBar explains it is blocked by parental controls or MDM, so the user cannot change it.
  - `permanentlyDenied`: **our own** `AlertDialog` "Camera access is off" with "Open settings", which calls `openAppSettings()`.
- **`pickImage` returns `null` on Cancel.** The three lines from week 6: `if (picked == null) return;`, `if (!mounted) return;`, `setState(...)`. There is no `!` after any device `await`: `pickImage` → `XFile?`, `showDialog` → `bool?` (checked as `open != true`), `launchUrl` → `bool`.
- **The picked file is copied into Documents** as `avatar.jpg`. The picker's own copy lives in a temporary folder.
- **shared_preferences remembers the file *name*, not the absolute path.** On iOS the app container path changes on every reinstall or update, so an absolute path would point at nothing. `main()` resolves the name against `getApplicationDocumentsDirectory()` before `runApp`, so the photo is on screen from the first frame after a restart.

## Android: how many No's

1. Tap Take photo → system dialog → **Don't allow** → `denied` → SnackBar.
2. Tap again → system dialog again → **Don't allow** → now `permanentlyDenied` → our dialog.
3. Tap a third time → **no system dialog at all**, our dialog at once → "Open settings" lands on the app's permission page.

Since Android 11, two denials mean "don't ask again". Pressing Back or tapping outside the system dialog does not count as a No.

## iOS: the same sequence

- **One No is enough.** iOS shows its camera dialog exactly once per install. After the first "Don't Allow", `request()` returns `permanentlyDenied` immediately and the system dialog never appears again. Only Settings → *app* → Camera can change it, or deleting the app.
- **Photos has a fourth state besides not determined, allowed and denied: `limited`** ("Selected Photos" / "Limit Access…", iOS 14+). The user shares only the pictures they pick. `permission_handler` reports it as `PermissionStatus.limited`.
- There is also `restricted`: parental controls or MDM forbid it, and the user cannot change it.

## Links

The user detail screen opens:

- **email:** `Uri(scheme: 'mailto', path: email)`
- **phone:** `Uri(scheme: 'tel', path: user.phoneDigits)`
- **website:** `Uri.parse('https://$website')`

Every link goes through `launchUrl`, and the returned `bool` is checked: `false` (or a `PlatformException`) shows the SnackBar "No app can open this".

**Break it on purpose:** `launchUrl(Uri.parse('kbtu.edu.kz'))`. Without a scheme it is just a relative path: no app is registered for it, `launchUrl` returns `false` and nothing opens. With `https://` the browser opens. That is why the website value gets `https://` in front.

## The tip, in one sentence

Every device API answers with an `await` and a "no": `pickImage` → `null`, `launchUrl` → `false`, `request()` → `denied` or `permanentlyDenied`. Handle the No, and the feature keeps working without the photo.

---

# Practice 13 — Level 1: Feature-first

The project already had `lib/core/` and `lib/features/<name>/` from Practice 11, but
`users_screen.dart` was 522 lines with 13 classes in it. I split it one move per
commit, ran `tool/check_layers.sh` before every commit, and `git log --oneline` is
now the list of the moves.

- One class per file, the file named after the class. Renamed on the way:
  `StaleDataBanner` → `OfflineBanner`, `Offline` → `OfflineView`, the private
  `_ErrorMessage`, `_DetailRow`, `_CopyTokenButton` became public widgets in
  `users/widgets/`. `SettingsKeys`, `ProfileKeys` and `InvalidCredentialsException`
  left their model files.
- There was no `utils.dart` or `helpers.dart`. There was a stray `1.txt` in
  `features/auth/` (not code) — it is gone from the project.
- `test/` mirrors `lib/`: `widget_test.dart` became
  `test/features/users/users_screen_test.dart`, the in-memory cache went to
  `test/fakes/fake_users_cache.dart`.

**Break it on purpose.** I added `import 'package:http/http.dart' as http;` to
`users_screen.dart`. It compiled and the app ran (only an "unused import" warning).
`./tool/check_layers.sh` printed `lib/features/users/users_screen.dart`. The compiler
has no opinion about layers — the script does. Import removed.

# Practice 13 — Level 2: Interfaces and fakes

- `abstract interface class UserRepository` with `getAll`, `getById`, `create`.
- `HttpUserRepository implements UserRepository` — the old class.
- `FakeUserRepository({fail, delay, plantBadLat})` — two users built in Dart. It lives in
  `lib/features/users/` because `main.dart` uses it for the demo mode, and
  `test/fakes/fake_user_repository.dart` exports it for the tests.
- `UsersModel(this._repo)` takes the interface. `AuthModel(SecureStore)`,
  `SettingsModel(SharedPreferencesAsync)`, `ProfileModel(SharedPreferencesAsync)` —
  everything that touches the disk or the wire comes through the constructor.
- `main.dart` is the composition root. `grep -rn "HttpUserRepository(" lib/` prints two
  lines: the call in `main.dart` and the constructor declaration itself in
  `http_user_repository.dart` (that one is the class, not a use).

**The arrange step.** My model already took the repository in the constructor, but it
was the concrete HTTP class. To test "NoConnection sets error" against that version, the
first line I could not write simply was the arrange step: I needed a `MockClient` that
throws `SocketException`, an `ApiClient`, a `SecureStore` with mocked storage and a
cache — four objects about HTTP to test one rule of the model. With the interface it is
`UsersModel(FakeUserRepository(fail: true))`.

# Practice 13 — Level 3: Tests

- `user_test.dart` — user 1 parses (name, city, `lat` is a `double`); `"id": "1"` throws
  `TypeError`.
- `users_model_test.dart` — items from the fake (length 2, not loading, no error);
  `NoConnection` sets `error`; a good load clears the old error; `createUser` puts the new
  user on top.
- `user_repository_test.dart` — `MockClient`: 404 → `NotFoundException`, 500 →
  `ServerException`, `SocketException` → `NoConnectionException`.
- No test touches the network, the disk or the clock. The file tests use a temp folder
  that is deleted in `tearDown`.

**Break it on purpose.** In `UsersModel.load` I replaced
`on ApiException catch (exception) { error = exception; }` with `catch (e) {}`.

Output of `flutter test test/features/users/users_model_test.dart`:

```
00:00 +1: UsersModel load → NoConnection sets error
00:00 +1 -1: UsersModel load → NoConnection sets error [E]
  Expected: <Instance of 'NoConnectionException'>
    Actual: <null>
     Which: is not an instance of 'NoConnectionException'
  
  package:matcher                                     expect
  package:flutter_test/src/widget_tester.dart 473:18  expect
  test/features/users/users_model_test.dart 25:7      main.<fn>.<fn>
```

One test red. It names the test, the Expected, the Actual and the line of the `expect` (`users_model_test.dart 25:7`).

Restored → green.

# Practice 13 — Level 4: Extract widgets

`UsersScreen.build` was ~90 lines. Now it only wires: `UsersAppBar`, `CityFilterRow`
(a chip when a city filter is on), `EmptyUsersView`, `UsersErrorView` (the exhaustive
switch over `ApiException`), `OfflineBanner`, `UserList` → `UserTile`. Also
`ProfileAvatar` and `CityDropdown`. `python3 tool/check_build_length.py` prints nothing —
no `build()` over 60 lines.

**Why a widget and not a `_buildHeader()` method:** a widget can be `const`, so Flutter
skips rebuilding it; it has its own `BuildContext` and rebuild scope; it shows up by name
in DevTools; and it can be pumped in a test alone. A method is just code pasted into the
parent's `build`.

**Break it on purpose.** I changed `Retry` to `Try again` in `ErrorMessage`.

Output of the widget test:

```
00:00 +0: shows the offline view and Retry
══╡ EXCEPTION CAUGHT BY FLUTTER TEST FRAMEWORK ╞════════════════════════════════════════════════════
The following assertion was thrown running a test:
The finder "Found 0 widgets with text "Retry": []" (used in a call to "tap()") could not find any
matching widgets.

When the exception was thrown, this was the stack:
#0      WidgetController._getElementPoint (package:flutter_test/src/controller.dart:2095:7)
#1      WidgetController.getCenter (package:flutter_test/src/controller.dart:1947:12)
#2      WidgetController.tap (package:flutter_test/src/controller.dart:1080:7)
#3      main.<anonymous closure> (file:///Users/ruslanmyrzabaev/development/users_api/test/features/users/users_screen_test.dart:319:18)
```

The test did not even get to the `expect` — `tap()` could not find a widget with the text "Retry".

The screen changed and a test noticed. Changed back.

# Practice 13 — Level 5: Read a trace

I planted the bug in the fake: `FakeUserRepository(plantBadLat: true)` sends user 2 with
`"lat": -43.9509` (a number) instead of `"-43.9509"` (a string), and ran it through the
real model: `await UsersModel(FakeUserRepository(plantBadLat: true)).load();`

```
00:00 +0 -1: planted lat bug [E]
  type 'double' is not a subtype of type 'String' in type cast
  package:users_api/features/users/user.dart 9:37                   new Geo.fromJson
  package:users_api/features/users/user.dart 41:16                  new Address.fromJson
  package:users_api/features/users/user.dart 85:24                  new User.fromJson
  package:users_api/features/users/fake_user_repository.dart 31:49  FakeUserRepository._users
  package:users_api/features/users/fake_user_repository.dart        FakeUserRepository._users
  package:users_api/features/users/fake_user_repository.dart 42:44  FakeUserRepository.getAll
```

Reading it top-down:

1. **The message:** `type 'double' is not a subtype of type 'String' in type cast`.
2. **My first frame:** `package:users_api/features/users/user.dart 9:37 new Geo.fromJson` —
   line 9, column 37 is `json['lat'] as String`. That is where it threw.
3. **The path:** `Geo.fromJson` ← `Address.fromJson` ← `User.fromJson` ←
   `FakeUserRepository._users` ← `FakeUserRepository.getAll`, which `UsersModel.load` awaits.
   `flutter test` prints the short (terse) trace and hides the test framework frames, so
   the `<asynchronous suspension>` after `getAll` is folded; in the app's console it shows
   between `getAll` and `UsersModel.load`.
4. **The data:** user 2 (`Ervin Howell`), field `address.geo.lat`.

Reproduced in `user_test.dart`: `Geo.fromJson({'lat': -37.3159, 'lng': '81.1496'})` →
`throwsA(isA<TypeError>())`.

**The fix.** The server broke the contract, so the repository is the place that decides
what it means: `HttpUserRepository` catches the `TypeError` and throws
`BadResponseException('users: type 'double' is not a subtype of type 'String' ...')`, and
the screen shows `GenericErrorView` instead of crashing. This mapping was already there
from Practice 11; now a test pins it: `"lat" as a number → BadResponseException, not a
crash` in `user_repository_test.dart`.

**Why #0 was the right place to throw and the wrong place to fix:** `Geo.fromJson` is
where the wrong type is first noticed, so it must throw there loudly; but `Geo` does not
know where the JSON came from or what the user should see — only the repository knows it
talked to a server, so it turns the throw into an `ApiException` the screen understands.

`print` in `lib/`: none (`grep -rn "print(" lib/` is empty). `avoid_print` is on in
`analysis_options.yaml`; the API client logs with `log(..., name: 'api')` from
`dart:developer`.

---

# Practice 14 — Level 1: Identity and version

`version: 1.0.1+2` — the part before `+` (`1.0.1`, versionName) is for **people**: it is
shown in the store and in About. The part after `+` (`2`, versionCode) is for **the store**:
an integer that must go up on **every upload**, or the upload is refused. Both are read
from pubspec by `flutter.versionName` / `flutter.versionCode` in Gradle — never typed there.

applicationId is `kz.myrzabayev.users` (namespace the same, `MainActivity.kt` moved to the
new package). It never changes after the first install: a new id is a new app.

# Practice 14 — Level 2: A key you never commit

`.gitignore` got `*.jks`, `*.keystore`, `android/key.properties`, `env/*.local.json` in its
own commit, before any key existed. `android/key.properties.example` shows the format.
The release build type uses `signingConfigs.getByName("release")` (not `"debug"`).

**If I had committed the key and its password:** anyone who clones the repo could sign an
APK with my applicationId and my key, and phones would install it as an *update* of my app —
with their code inside. **Play App Signing** changes that: Google keeps the real app-signing
key, mine is only an upload key, and a leaked upload key can be reset by Google support.
**Scrubbing a file from history:** `git filter-repo --path android/key.properties --invert-paths`
and then `git push --force` — and the key must still be treated as leaked and replaced.

# Practice 14 — Level 3: Environments

`Env.host`, `Env.useFakes`, `Env.name` come from `--dart-define`; `env/local.json` and
`env/prod.json` hold the values. `main.dart` picks `FakeUserRepository` or
`HttpUserRepository` with `Env.useFakes`.

**Why the developer host switch cannot be done with `fromEnvironment`:** `fromEnvironment`
is a compile-time constant — it is baked into the binary at build time, so it cannot change
while the app runs. A tester picking a host at runtime needs a value read from
shared_preferences when the app starts. **Why never in release:** a user (or anyone) could
point the app at their own server and read the token in the `Authorization` header. It sits
behind `kDebugMode`, a const, so a release build does not contain the tile at all.

# Practice 14 — Level 5: Symbols

Without the symbols an obfuscated crash log has no names, only addresses like
`#00 abs 000000000016a5b3 virt ... _kDartIsolateSnapshotInstructions+0x...`.
`flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols`
turns it back into file names and lines. Symbols are per build, so they are archived with
the APK they belong to.

# Practice 14 — Level 5 on a Mac (no Android SDK)

I work only on macOS and the Android SDK is not installed, so the APK, `keytool -printcert`
and the real Android phone are not possible here. The same release steps on the platform I
have:

```
$ flutter build macos --release --obfuscate --split-debug-info=build/symbols \
    --dart-define-from-file=env/prod.json
✓ Built build/macos/Build/Products/Release/Users.app (42.9MB)
```

| build | size of `Users.app` |
|---|---|
| `flutter build macos --debug` | 131 MB |
| `flutter build macos --release --obfuscate` | 41 MB (17 MB zipped) |

Archived together in `releases/1.0.1+2/` (gitignored, symbols are per build):
`Users-1.0.1+2-macos.zip` and `symbols/app.darwin-arm64.symbols`, `app.darwin-x86_64.symbols`.

The macOS target got the same identity as Android: `PRODUCT_NAME = Users`,
`PRODUCT_BUNDLE_IDENTIFIER = kz.myrzabayev.users` in `macos/Runner/Configs/AppInfo.xcconfig`.
The macOS twin of the INTERNET permission is `com.apple.security.network.client` in
`Release.entitlements` — already there.

## The bug the release build found

The first `flutter build macos --release` failed — and not only with `--obfuscate`, and
not only on this branch (Practice 13 fails too), while `flutter run` (debug, JIT) worked:

```
Unexpected object (Class with illegal cid, full-aot): ...
  Library:'package:flutter/src/widgets/_window_macos.dart' Class: _Rect@215353218
Dart snapshot generator failed with exit code -6
```

How I found it: a blank `flutter create` app builds; the blank app with all my plugins
builds; my app with `main.dart` swapped for the blank one builds; my app without
`ProfileScreen` builds; `ProfileScreen` without its `showDialog` builds. In Flutter 3.47.9,
`showDialog` → `showRawDialog` also references the experimental multi-window code, and the
AOT compiler crashes on the FFI struct `_Rect` in it. The fix in my code:
`lib/core/ui/show_app_dialog.dart` pushes a `DialogRoute` directly (same barrier, themes and
Esc-to-close), used by the profile camera dialog and the developer host dialog.
The lesson of the lab in one line: "it runs" is debug; only the release build proves it ships.
