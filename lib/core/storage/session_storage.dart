//حفظ المستخدم على الجهاز حتى ما يضطر يسجّل دخول كل مرة.

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:book_lending_app/features/auth/models/app_user.dart';

class SessionStorage {
  static const _key = 'session_user';

  Future<AppUser?> read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      return AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      await prefs.remove(_key);
      return null;
    }
  }

  Future<void> save(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(user.toJson()));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}