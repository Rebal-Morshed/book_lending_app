//المسؤول عن حالة تسجيل الدخول، والشاشات بتسمعلو.

import 'package:flutter/foundation.dart';
import 'package:book_lending_app/core/storage/session_storage.dart';
import 'package:book_lending_app/features/auth/models/app_user.dart';
import 'package:book_lending_app/features/auth/models/registration_details.dart';
import 'package:book_lending_app/features/auth/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _service;
  final SessionStorage _storage;

  AuthProvider(this._service, this._storage);

  AppUser? _user;
  bool _isLoading = false;
  AuthError? _error;
  Duration? _retryAfter;
  bool _sessionCheckFailed = false;

  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isOwner => _user?.isOwner ?? false;
  bool get isLoading => _isLoading;
  AuthError? get error => _error;
  Duration? get retryAfter => _retryAfter;
  bool get sessionCheckFailed => _sessionCheckFailed;

  Future<void> init() async {
    if (_isLoading || isLoggedIn) return;

    _isLoading = true;
    _sessionCheckFailed = false;
    notifyListeners();

    try {
      final savedUser = await _storage.read();
      if (savedUser == null) return;

      final restoredUser = await _service.restoreSession(savedUser);
      if (restoredUser == null) {
        await _storage.clear();
        return;
      }

      _user = restoredUser;
    } catch (_) {
      _sessionCheckFailed = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login({required String phone, required String password}) {
    return _run(() async {
      final user = await _service.login(phone: phone, password: password);
      await _storage.save(user);
      _user = user;
      _sessionCheckFailed = false;
    });
  }

  Future<RegistrationOutcome?> register(
    RegistrationDetails details, {
    String? otp,
  }) async {
    RegistrationOutcome? outcome;
    final success = await _run(() async {
      outcome = await _service.register(details, otp: otp);
    });
    return success ? outcome : null;
  }

  Future<bool> forgotPassword(String phone) {
    return _run(() => _service.forgotPassword(phone));
  }

  Future<bool> resetPassword({
    required String phone,
    required String otp,
    required String password,
    required String passwordConfirmation,
  }) {
    return _run(
      () => _service.resetPassword(
        phone: phone,
        otp: otp,
        password: password,
        passwordConfirmation: passwordConfirmation,
      ),
    );
  }

  Future<bool> logout() async {
    final user = _user;
    if (user == null) return true;

    return _run(() async {
      await _service.logout(user.token);
      await _storage.clear();
      _user = null;
    });
  }

  Future<bool> _run(Future<void> Function() action) async {
    if (_isLoading) return false;
    _isLoading = true;
    _error = null;
    _retryAfter = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AuthException catch (e) {
      _error = e.error;
      _retryAfter = e.retryAfter;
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
