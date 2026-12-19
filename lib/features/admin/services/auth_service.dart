import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';

class AuthService {
  // Shared authentication service instance
  static final AuthService instance = AuthService._();

  AuthService._();

  final ApiClient _apiClient = ApiClient.instance;

  // Check authentication status
  bool get isAuthenticated => _apiClient.isAuthenticated;

  // Authenticate user
  Future<void> login({
    required String phone,
    required String password,
  }) async {
    // Clear any previous authentication token
    _apiClient.clearToken();

    final response = await _apiClient.post(
      ApiConfig.login,
      body: {
        'phone': phone,
        'password': password,
      },
    );

    // Validate response structure
    if (response is! Map<String, dynamic>) {
      throw const FormatException(
        'Invalid authentication response.',
      );
    }

    // Extract authentication token
    final token = response['access_token'] ?? response['token'];

    if (token is! String || token.trim().isEmpty) {
      throw const FormatException(
        'Authentication token not found.',
      );
    }

    // Store token in API client
    _apiClient.setToken(token);
  }

  // Clear local authentication session
  void logout() {
    _apiClient.clearToken();
  }
}