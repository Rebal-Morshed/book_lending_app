import 'package:book_lending_app/features/auth/models/app_user.dart';
import 'package:book_lending_app/features/auth/services/auth_service.dart';
import 'package:dio/dio.dart';

class ApiAuthService implements AuthService {
  ApiAuthService(this._dio);

  final Dio _dio;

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

      return _parseUser(user, token: token);
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) {
        throw const AuthException(AuthError.invalidCredentials);
      }
      throw const AuthException(AuthError.network);
    }
  }

  @override
  Future<AppUser?> restoreSession(AppUser savedUser) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/user',
        options: Options(
          headers: {'Authorization': 'Bearer ${savedUser.token}'},
        ),
      );
      final data = response.data;
      if (response.statusCode != 200 || data == null) {
        throw const AuthException(AuthError.network);
      }

      final user = _parseUser(
        data,
        token: savedUser.token,
        savedRole: savedUser.role,
      );
      if (user.id != savedUser.id) return null;
      return user;
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) return null;
      throw const AuthException(AuthError.network);
    }
  }

  @override
  Future<void> logout(String token) async {
    try {
      await _dio.post<void>(
        '/api/logout',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) return;
      throw const AuthException(AuthError.network);
    }
  }

  AppUser _parseUser(
    Map<String, dynamic> data, {
    required String token,
    UserRole? savedRole,
  }) {
    final id = data['id'];
    final firstName = data['first_name'];
    final lastName = data['last_name'];
    final phone = data['phone'];

    if (id == null ||
        firstName is! String ||
        lastName is! String ||
        phone is! String) {
      throw const AuthException(AuthError.network);
    }

    final role = switch (data['role']) {
      'admin' || 'librarian' => UserRole.owner,
      'member' => UserRole.borrower,
      null => savedRole ?? UserRole.borrower,
      _ => UserRole.borrower,
    };

    return AppUser(
      id: id.toString(),
      name: '$firstName $lastName'.trim(),
      phone: phone,
      role: role,
      token: token,
    );
  }

  @override
  Future<void> register({
    required String firstName,
    required String lastName,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/register',
        data: {
          'first_name': firstName,
          'last_name': lastName,
          'phone': phone,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );

      if (response.statusCode != 201) {
        throw const AuthException(AuthError.network);
      }
    } on DioException catch (error) {
      if (error.response?.statusCode == 422) {
        final data = error.response?.data;
        final errors = data is Map ? data['errors'] : null;
        final phoneErrors = errors is Map ? errors['phone'] : null;

        if (phoneErrors is List &&
            phoneErrors.contains('This phone number is already registered.')) {
          throw const AuthException(AuthError.phoneTaken);
        }

        throw const AuthException(AuthError.invalidRegistration);
      }

      throw const AuthException(AuthError.network);
    }
  }
}
