/// The only file that knows the --dart-define names. Values are baked into
/// the binary at build time — `grep -rn fromEnvironment lib/` prints only
/// this file.
///
///   flutter run                                          → local, public host
///   flutter run --dart-define=USE_FAKES=true             → no network at all
///   flutter run --dart-define-from-file=env/local.json
///   flutter build apk --release --dart-define-from-file=env/prod.json
abstract final class Env {
  static const host = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'jsonplaceholder.typicode.com',
  );
  static const useFakes = bool.fromEnvironment('USE_FAKES');
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
}
