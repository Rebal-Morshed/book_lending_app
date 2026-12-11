//خدمة تجريبية، كلمة السر الصحيحة فيها دايماً 123456، والرقم 0900000000 بيدخل كمالك.

import 'package:book_lending_app/features/auth/models/app_user.dart';
import 'package:book_lending_app/features/auth/services/auth_service.dart';

class MockAuthService implements AuthService {
  static const ownerPhone = '0900000000';
  static const _validPassword = '123456';
  final _accounts = <String, ({String name, String password})>{};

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
  Future<void> register({
    required String firstName,
    required String lastName,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (phone == ownerPhone || _accounts.containsKey(phone)) {
      throw const AuthException(AuthError.phoneTaken);
    }
    if (password != passwordConfirmation) {
      throw const AuthException(AuthError.invalidRegistration);
    }
    _accounts[phone] = (name: '$firstName $lastName', password: password);
  }
}
