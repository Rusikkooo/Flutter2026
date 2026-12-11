import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

/// Two users built in Dart — no network, no disk, no clock.
///
/// Used by the tests (through `test/fakes/`) and as the demo mode for the
/// defence machine: swap one line in `main.dart` and the app runs offline.
///
/// The fields are not final on purpose: a test can say "the next answer is
/// slow" or "now the network is back" between two calls.
class FakeUserRepository implements UserRepository {
  FakeUserRepository({
    this.fail = false,
    this.delay = Duration.zero,
    this.plantBadLat = false,
  });

  /// When true every call throws [NoConnectionException], like airplane mode.
  bool fail;

  /// How long every call "takes". Zero means no timer at all, so a plain
  /// `await model.load()` works inside `testWidgets`.
  Duration delay;

  /// Practice 13, Level 5: user 2 arrives with `"lat": -37.3159` (a number)
  /// instead of a string — the server breaking its contract.
  bool plantBadLat;

  late final List<User> _users = [
    for (final json in _json(plantBadLat)) User.fromJson(json),
  ];

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<UsersResult> getAll() async {
    await _wait();
    return (items: List<User>.unmodifiable(_users), fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    await _wait();
    for (final u in _users) {
      if (u.id == id) return u;
    }
    throw const NotFoundException();
  }

  @override
  Future<User> create(User draft) async {
    await _wait();
    final created = User.fromJson({...draft.toJson(), 'id': _users.length + 1});
    _users.insert(0, created);
    return created;
  }
}

List<Map<String, dynamic>> _json(bool plantBadLat) => [
  {
    'id': 1,
    'name': 'Leanne Graham',
    'username': 'Bret',
    'email': 'Sincere@april.biz',
    'address': {
      'street': 'Kulas Light',
      'suite': 'Apt. 556',
      'city': 'Gwenborough',
      'zipcode': '92998-3874',
      'geo': {'lat': '-37.3159', 'lng': '81.1496'},
    },
    'phone': '1-770-736-8031 x56442',
    'website': 'hildegard.org',
    'company': {
      'name': 'Romaguera-Crona',
      'catchPhrase': 'Multi-layered client-server neural-net',
      'bs': 'harness real-time e-markets',
    },
  },
  {
    'id': 2,
    'name': 'Ervin Howell',
    'username': 'Antonette',
    'email': 'Shanna@melissa.tv',
    'address': {
      'street': 'Victor Plains',
      'suite': 'Suite 879',
      'city': 'Wisokyburgh',
      'zipcode': '90566-7771',
      'geo': {'lat': plantBadLat ? -43.9509 : '-43.9509', 'lng': '-34.4618'},
    },
    'phone': '010-692-6593 x09125',
    'website': 'anastasia.net',
    'company': {
      'name': 'Deckow-Crist',
      'catchPhrase': 'Proactive didactic contingency',
      'bs': 'synergize scalable supply-chains',
    },
  },
];
