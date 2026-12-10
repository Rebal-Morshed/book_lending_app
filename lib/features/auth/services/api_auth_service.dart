import 'package:book_lending_app/features/auth/models/app_user.dart';
import 'package:book_lending_app/features/auth/services/auth_service.dart';
import 'package:dio/dio.dart';

class ApiAuthService implements AuthService {
  ApiAuthService(this._dio, {required AuthService registrationService})
      : _registrationService = registrationService;

  final Dio _dio;
  final AuthService _registrationService;

  @override
  Future<AppUser> login({
    required String phone,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/login',
        data: {'phone': phone, 'password': password},
      );

      final data = response.data;
      final token = data?['access_token'];
      final user = data?['user'];

      if (token is! String || token.isEmpty || user is! Map<String, dynamic>) {
        throw const AuthException(AuthError.network);
      }

      final id = user['id'];
      final firstName = user['first_name'];
      final lastName = user['last_name'];
      final userPhone = user['phone'];

      if (id == null ||
          firstName is! String ||
          lastName is! String ||
          userPhone is! String) {
        throw const AuthException(AuthError.network);
      }

      final role = switch (user['role']) {
        'admin' || 'librarian' => UserRole.owner,
        _ => UserRole.borrower,
      };

      return AppUser(
        id: id.toString(),
        name: '$firstName $lastName'.trim(),
        phone: userPhone,
        role: role,
        token: token,
      );
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) {
        throw const AuthException(AuthError.invalidCredentials);
      }
      throw const AuthException(AuthError.network);
    }
  }

  @override
  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
  }) {
    return _registrationService.register(
      name: name,
      phone: phone,
      password: password,
    );
  }
}