//المسؤول عن حالة تسجيل الدخول، والشاشات بتسمعلو.

import 'package:flutter/foundation.dart';
import 'package:book_lending_app/core/storage/session_storage.dart';
import 'package:book_lending_app/features/auth/models/app_user.dart';
import 'package:book_lending_app/features/auth/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _service;
  final SessionStorage? _storage;

  AuthProvider(this._service, this._storage);

  AppUser? _user;
  bool _isLoading = false;
  AuthError? _error;

  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isOwner => _user?.isOwner ?? false;
  bool get isLoading => _isLoading;
  AuthError? get error => _error;

  Future<void> init() async {
    _user = await _storage?.read();
  }

  Future<bool> login({required String phone, required String password}) {
    return _run(() => _service.login(phone: phone, password: password));
  }

  Future<bool> register({
    required String name,
    required String phone,
    required String password,
  }) {
    return _run(
      () => _service.register(name: name, phone: phone, password: password),
    );
  }

  Future<void> logout() async {
    await _storage?.clear();
    _user = null;
    notifyListeners();
  }

  Future<bool> _run(Future<AppUser> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final user = await action();
      await _storage?.save(user);
      _user = user;
      return true;
    } on AuthException catch (e) {
      _error = e.error;
      return false;
    } catch (_) {
      _error = AuthError.network;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}