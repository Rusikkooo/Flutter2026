import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

const userJson = '''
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
''';

void main() {
  group('User.fromJson', () {
    test('the real JSON of user 1 parses into the right fields', () {
      final json = jsonDecode(userJson) as Map<String, dynamic>;

      final user = User.fromJson(json);

      expect(user.name, 'Leanne Graham');
      expect(user.address.city, 'Gwenborough');
      expect(user.address.geo.lat, isA<double>());
      expect(user.address.geo.lat, -37.3159);
    });

    test('"id": "1" (a string) throws — the cast is a claim', () {
      final json = jsonDecode(userJson) as Map<String, dynamic>;
      json['id'] = '1';

      expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
    });
  });

  group('User JSON mapping', () {
    test('parses nested user data and preserves the JSON shape', () {
      final json = jsonDecode(userJson) as Map<String, dynamic>;
      final user = User.fromJson(json);

      expect(user.id, 1);
      expect(user.address.geo.lat, -37.3159);
      expect(user.address.geo.lng, 81.1496);
      expect(user.company.bs, 'harness real-time e-markets');
      expect(user.toJson(), json);
      expect(User.fromJson(user.toJson()), user);
    });

    test('allows a missing website and normalizes phone digits', () {
      final json = jsonDecode(userJson) as Map<String, dynamic>
        ..remove('website');
      final user = User.fromJson(json);

      expect(user.website, isNull);
      expect(user.phoneDigits, '1770736803156442');
      expect(user.toJson()['website'], isNull);
    });

    test('compares users by id', () {
      final json = jsonDecode(userJson) as Map<String, dynamic>;
      final first = User.fromJson(json);
      final sameId = User.fromJson({...json, 'name': 'Different name'});

      expect(first, sameId);
      expect(first.hashCode, sameId.hashCode);
    });
  });

  group('Practice 13, Level 5: the planted lat bug', () {
    test('Geo.fromJson with "lat" as a number throws a TypeError', () {
      // The server sent -37.3159 (a double) where the contract says "-37.3159".
      final json = <String, dynamic>{'lat': -37.3159, 'lng': '81.1496'};

      expect(() => Geo.fromJson(json), throwsA(isA<TypeError>()));
    });
  });
}
