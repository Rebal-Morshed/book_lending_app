//خدمة تجريبية، كلمة السر الصحيحة فيها دايماً 123456، والرقم 0900000000 بيدخل كمالك.

import 'package:book_lending_app/features/auth/models/app_user.dart';
import 'package:book_lending_app/features/auth/models/registration_details.dart';
import 'package:book_lending_app/features/auth/services/auth_service.dart';

class MockAuthService implements AuthService {
  static const ownerPhone = '0900000000';
  static const _validPassword = '123456';
  static const _otp = '012345';
  final _accounts = <String, ({String name, String password, String? email})>{};
  final _pendingRegistration = <String, String>{};
  final _pendingReset = <String>{};

  @override
  Future<AppUser> login({
    required String phone,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final account = _accounts[phone];
    if (password != (account?.password ?? _validPassword)) {
      throw const AuthException(AuthError.invalidCredentials);
    }
    final isOwner = phone == ownerPhone;
    return AppUser(
      id: phone,
      name: isOwner ? 'Library Owner' : (account?.name ?? 'Test Reader'),
      phone: phone,
      role: isOwner ? UserRole.owner : UserRole.borrower,
      token: 'mock-token-$phone',
    );
  }

  @override
  Future<AppUser?> restoreSession(AppUser savedUser) async => savedUser;

  @override
  Future<void> logout(String token) async {}

  @override
  Future<RegistrationOutcome> register(
    RegistrationDetails details, {
    String? otp,
  }) async {
    final phone = details.phone;
    final email = details.email;
    if (phone == ownerPhone || _accounts.containsKey(phone)) {
      throw const AuthException(AuthError.phoneTaken);
    }
    if (details.password != details.passwordConfirmation) {
      throw const AuthException(AuthError.invalidRegistration);
    }
    if (email != null && email.isNotEmpty) {
      if (_accounts.values.any((account) => account.email == email)) {
        throw const AuthException(AuthError.emailTaken);
      }
      if (otp == null) {
        _pendingRegistration[phone] = email;
        return RegistrationOutcome.otpRequired;
      }
      if (otp != _otp || _pendingRegistration[phone] != email) {
        throw const AuthException(AuthError.invalidOtp);
      }
    }

    _pendingRegistration.remove(phone);
    _accounts[phone] = (
      name: '${details.firstName} ${details.lastName}',
      password: details.password,
      email: email,
    );
    return RegistrationOutcome.created;
  }

  @override
  Future<void> forgotPassword(String phone) async {
    if (_accounts[phone]?.email != null) _pendingReset.add(phone);
  }

  @override
  Future<void> resetPassword({
    required String phone,
    required String otp,
    required String password,
    required String passwordConfirmation,
  }) async {
    final account = _accounts[phone];
    if (otp != _otp || account == null || !_pendingReset.contains(phone)) {
      throw const AuthException(AuthError.invalidOtp);
    }
    if (password.runes.length < 8 || password != passwordConfirmation) {
      throw const AuthException(AuthError.invalidPasswordReset);
    }

    _pendingReset.remove(phone);
    _accounts[phone] = (
      name: account.name,
      password: password,
      email: account.email,
    );
  }
}
