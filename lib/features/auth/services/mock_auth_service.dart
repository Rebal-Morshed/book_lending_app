//خدمة تجريبية، كلمة السر الصحيحة فيها دايماً 123456، والرقم 0900000000 بيدخل كمالك.

import 'package:book_lending_app/features/auth/models/app_user.dart';
import 'package:book_lending_app/features/auth/services/auth_service.dart';

class MockAuthService implements AuthService {
  static const ownerPhone = '0900000000';
  static const _validPassword = '123456';

  @override
  Future<AppUser> login({
    required String phone,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (password != _validPassword) {
      throw const AuthException(AuthError.invalidCredentials);
    }
    final isOwner = phone == ownerPhone;
    return AppUser(
      id: phone,
      name: isOwner ? 'Library Owner' : 'Test Reader',
      phone: phone,
      role: isOwner ? UserRole.owner : UserRole.borrower,
      token: 'mock-token-$phone',
    );
  }

  @override
  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (phone == ownerPhone) {
      throw const AuthException(AuthError.phoneTaken);
    }
    return AppUser(
      id: phone,
      name: name,
      phone: phone,
      role: UserRole.borrower,
      token: 'mock-token-$phone',
    );
  }
}