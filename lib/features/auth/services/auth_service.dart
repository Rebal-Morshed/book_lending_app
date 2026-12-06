//العقد اللي أي خدمة (تجريبية أو حقيقية) لازم تلتزم فيه.

import 'package:book_lending_app/features/auth/models/app_user.dart';

enum AuthError { invalidCredentials, phoneTaken, network }

class AuthException implements Exception {
  final AuthError error;
  const AuthException(this.error);
}

abstract class AuthService {
  Future<AppUser> login({required String phone, required String password});

  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
  });
}