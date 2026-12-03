import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
    this._client,
    this._store, {
    this.host = 'jsonplaceholder.typicode.com',
  });

  factory ApiClient.createDefault(
    SecureStore store, {
    String host = 'jsonplaceholder.typicode.com',
  }) {
    return ApiClient(http.Client(), store, host: host);
  }

  final http.Client _client;
  final SecureStore _store;
  final String host;

  /// Built fresh for every request, so a login or logout takes effect on
  /// the very next call. The repository never sees the token, and the
  /// screen never sees this header. Never log the result.
  Future<Map<String, String>> _headers() async => {
    'Accept': 'application/json',
    if (await _store.readToken() case final t?) 'Authorization': 'Bearer $t',
  };

  void close() => _client.close();

  Future<dynamic> send(http.Request request) async {
    request.headers.addAll(await _headers());
    final response = await _send(
      () async => http.Response.fromStream(await _client.send(request)),
    );
    _check(response);
    return _decode(response);
  }

  Future<http.Response> _send(Future<http.Response> Function() call) async {
    try {
      final response = await call().timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        developer.log('HTTP ${response.statusCode}', name: 'api');
      }
      return response;
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    }
  }

  void _check(http.Response response) {
    if (response.statusCode == 401) {
      throw const UnauthorizedException();
    }
    if (response.statusCode == 404) {
      throw const NotFoundException();
    }
    if (response.statusCode >= 500) {
      throw ServerException(response.statusCode);
    }
    if (response.statusCode >= 400) {
      throw BadResponseException(
        'Unexpected HTTP status code: ${response.statusCode}',
      );
    }
  }

  dynamic _decode(http.Response response) {
    try {
      return jsonDecode(response.body);
    } on FormatException catch (error) {
      throw BadResponseException(error.message);
    }
  }
}
