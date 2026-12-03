import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';
import 'users_cache.dart';

/// The real one: the network through [ApiClient], with the file cache as
/// a fallback when there is no connection.
class HttpUserRepository implements UserRepository {
  HttpUserRepository(this._api, this._cache);

  final ApiClient _api;
  final UsersCache _cache;

  /// Fresh from the network when possible (and remembered); the last good
  /// list when there is no connection; and the honest
  /// [NoConnectionException] when there is no connection *and* nothing
  /// saved — never an empty list pretending to be data.
  @override
  Future<UsersResult> getAll() async {
    try {
      final fresh = await _fetch();
      await _cache.save(fresh);
      return (items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  Future<List<User>> _fetch() async {
    final response = await _request('GET', '/users');
    try {
      return (response as List<dynamic>)
          .map((item) => User.fromJson(item as Map<String, dynamic>))
          .toList();
    } on TypeError catch (error) {
      throw BadResponseException('users: $error');
    } on FormatException catch (error) {
      throw BadResponseException('users: $error');
    }
  }

  @override
  Future<User> getById(int id) async {
    final response = await _request('GET', '/users/$id');
    try {
      return User.fromJson(response as Map<String, dynamic>);
    } on TypeError catch (error) {
      throw BadResponseException('users/$id: $error');
    } on FormatException catch (error) {
      throw BadResponseException('users/$id: $error');
    }
  }

  @override
  Future<User> create(User draft) async {
    final response = await _request(
      'POST',
      '/users',
      body: jsonEncode(draft.toJson()),
    );
    try {
      return User.fromJson(response as Map<String, dynamic>);
    } on TypeError catch (error) {
      throw BadResponseException('users: $error');
    } on FormatException catch (error) {
      throw BadResponseException('users: $error');
    }
  }

  Future<dynamic> _request(String method, String path, {String? body}) async {
    final request = http.Request(method, Uri.https(_api.host, path));
    if (body != null) {
      request
        ..headers['Content-Type'] = 'application/json'
        ..body = body;
    }
    return _api.send(request);
  }
}
