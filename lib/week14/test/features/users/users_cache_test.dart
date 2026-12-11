import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/users_cache.dart';

void main() {
  late Directory dir;
  late UsersCache cache;

  const user = User(
    id: 1,
    name: 'Leanne Graham',
    username: 'Bret',
    email: 'Sincere@april.biz',
    address: Address(
      street: 'Kulas Light',
      suite: 'Apt. 556',
      city: 'Gwenborough',
      zipcode: '92998-3874',
      geo: Geo(lat: -37.3159, lng: 81.1496),
    ),
    phone: '1-770-736-8031 x56442',
    website: null,
    company: (name: 'Romaguera-Crona', catchPhrase: 'x', bs: 'y'),
  );

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('users_cache_test');
    cache = UsersCache(directory: () async => dir);
  });

  tearDown(() => dir.delete(recursive: true));

  test('load returns null when nothing was saved', () async {
    expect(await cache.load(), isNull);
  });

  test('save then load is a full JSON round trip', () async {
    await cache.save([user]);

    expect(File('${dir.path}/users.json').existsSync(), isTrue);
    final loaded = await cache.load();
    expect(loaded, hasLength(1));
    final u = loaded!.single;
    expect(u.name, user.name);
    expect(u.website, isNull);
    expect(u.address.city, 'Gwenborough');
    expect(u.address.geo.lat, -37.3159);
    expect(u.company.name, 'Romaguera-Crona');
  });

  test('a corrupted file counts as no cache, not a crash', () async {
    await File('${dir.path}/users.json').writeAsString('{not json');
    expect(await cache.load(), isNull);
  });
}
