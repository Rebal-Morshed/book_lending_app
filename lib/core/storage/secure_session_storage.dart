import 'dart:convert';

import 'package:book_lending_app/core/storage/session_storage.dart';
import 'package:book_lending_app/features/auth/models/app_user.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureSessionStorage implements SessionStorage {
  SecureSessionStorage(String apiBaseUrl)
    : _key = 'api_session_${base64Url.encode(utf8.encode(apiBaseUrl))}';

  final String _key;
  final _secureStorage = FlutterSecureStorage();

  @override
  Future<AppUser?> read() async {
    final raw = await _secureStorage.read(key: _key);
    if (raw == null) return null;

    try {
      final user = AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (user.token.isNotEmpty) return user;
    } on FormatException {
      // The record cannot be decoded.
    } on TypeError {
      // The decoded record does not match the stored user format.
    }

    await clear();
    return null;
  }

  @override
  Future<void> save(AppUser user) {
    return _secureStorage.write(key: _key, value: jsonEncode(user.toJson()));
  }

  @override
  Future<void> clear() => _secureStorage.delete(key: _key);
}
