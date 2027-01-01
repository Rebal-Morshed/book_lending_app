//العقد اللي أي خدمة (تجريبية أو حقيقية) لازم تلتزم فيه.

import 'package:book_lending_app/features/auth/models/app_user.dart';

import 'package:book_lending_app/features/auth/models/registration_details.dart';

enum RegistrationOutcome { created, otpRequired }

enum AuthError {
  invalidCredentials,
  phoneTaken,
  emailTaken,
  invalidRegistration,
  invalidOtp,
  expiredOtp,
  otpAttemptLimit,
  otpRateLimited,
  invalidPasswordReset,
  network,
}

class AuthException implements Exception {
  final AuthError error;
  final Duration? retryAfter;
  const AuthException(this.error, {this.retryAfter});
}

abstract class AuthService {
  Future<AppUser> login({required String phone, required String password});

  Future<AppUser?> restoreSession(AppUser savedUser);

  Future<void> logout(String token);

  Future<RegistrationOutcome> register(
    RegistrationDetails details, {
    String? otp,
  });

  Future<void> forgotPassword(String phone);

  Future<void> resetPassword({
    required String phone,
    required String otp,
    required String password,
    required String passwordConfirmation,
  });
}
