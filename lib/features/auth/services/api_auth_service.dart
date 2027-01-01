import 'package:book_lending_app/features/auth/models/app_user.dart';
import 'package:book_lending_app/features/auth/models/registration_details.dart';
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
  Future<RegistrationOutcome> register(
    RegistrationDetails details, {
    String? otp,
  }) async {
    final email = details.email;
    try {
      final response = await _dio.post<void>(
        '/api/register',
        data: {
          'first_name': details.firstName,
          'last_name': details.lastName,
          'phone': details.phone,
          'password': details.password,
          'password_confirmation': details.passwordConfirmation,
          if (email != null && email.isNotEmpty) 'email': email,
          if (otp != null) 'otp': otp,
        },
      );
      return switch (response.statusCode) {
        201 => RegistrationOutcome.created,
        202 when otp == null => RegistrationOutcome.otpRequired,
        _ => throw const AuthException(AuthError.invalidRegistration),
      };
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 422) {
        final data = error.response?.data;
        final fields = data is Map ? data['errors'] : null;
        final phoneErrors = fields is Map ? fields['phone'] : null;
        final emailErrors = fields is Map ? fields['email'] : null;
        if (phoneErrors is List &&
            phoneErrors.contains('This phone number is already registered.')) {
          throw const AuthException(AuthError.phoneTaken);
        }
        if (emailErrors is List &&
            emailErrors.contains('This email is already registered.')) {
          throw const AuthException(AuthError.emailTaken);
        }
      }
      throw _otpError(
        error,
        verifying: otp != null,
        validationError: AuthError.invalidRegistration,
      );
    }
  }

  @override
  Future<void> forgotPassword(String phone) async {
    try {
      await _dio.post<void>('/api/forgot-password', data: {'phone': phone});
    } on DioException catch (error) {
      throw _otpError(error, validationError: AuthError.invalidPasswordReset);
    }
  }

  @override
  Future<void> resetPassword({
    required String phone,
    required String otp,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      await _dio.post<void>(
        '/api/reset-password',
        data: {
          'phone': phone,
          'otp': otp,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );
    } on DioException catch (error) {
      throw _otpError(
        error,
        verifying: true,
        validationError: AuthError.invalidPasswordReset,
      );
    }
  }

  AuthException _otpError(
    DioException error, {
    required AuthError validationError,
    bool verifying = false,
  }) {
    final response = error.response;
    final status = response?.statusCode;
    if (status == 429) {
      final retryAfter = int.tryParse(
        response?.headers.value('retry-after') ?? '',
      );
      return AuthException(
        verifying ? AuthError.otpAttemptLimit : AuthError.otpRateLimited,
        retryAfter: retryAfter != null && retryAfter > 0
            ? Duration(seconds: retryAfter)
            : null,
      );
    }
    if (verifying && status == 410) {
      return const AuthException(AuthError.expiredOtp);
    }
    if (status == 422 || status == 400 || (verifying && status == 401)) {
      final data = response?.data;
      final fields = data is Map ? data['errors'] : null;
      if (verifying &&
          (fields is! Map || fields.isEmpty || fields.containsKey('otp'))) {
        return const AuthException(AuthError.invalidOtp);
      }
      return AuthException(validationError);
    }
    return const AuthException(AuthError.network);
  }
}
