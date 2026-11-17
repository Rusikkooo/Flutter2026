import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';

class UserRepository {
  UserRepository(this._api);

  final ApiClient _api;

  Future<List<User>> getAll() async {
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
    final request = http.Request(method, Uri.https(_api.host, path))
      ..headers.addAll(_api.headers);
    if (body != null) {
      request
        ..headers['Content-Type'] = 'application/json'
        ..body = body;
    }
    return _api.send(request);
  }
}
