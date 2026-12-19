
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class ApiClient {
  // Shared API client instance
  static final ApiClient instance = ApiClient._();

  ApiClient._();

  final http.Client _client = http.Client();

  // Authentication token
  String? _token;

  bool get isAuthenticated => _token != null;

  // Store authentication token
  void setToken(String token) {
    _token = token;
  }

  // Clear authentication token
  void clearToken() {
    _token = null;
  }

  // Build request headers
  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (_token != null)
          'Authorization': 'Bearer $_token',
      };

  // Build request URL
  Uri _buildUri(
    String endpoint, {
    Map<String, String>? queryParameters,
  }) {
    return Uri.parse(
      '${ApiConfig.baseUrl}$endpoint',
    ).replace(
      queryParameters: queryParameters,
    );
  }

  // GET request
  Future<dynamic> get(
    String endpoint, {
    Map<String, String>? queryParameters,
  }) async {
    final response = await _client
        .get(
          _buildUri(
            endpoint,
            queryParameters: queryParameters,
          ),
          headers: _headers,
        )
        .timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  // POST request
  Future<dynamic> post(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final response = await _client
        .post(
          _buildUri(endpoint),
          headers: _headers,
          body: jsonEncode(body ?? {}),
        )
        .timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  // PUT request
  Future<dynamic> put(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final response = await _client
        .put(
          _buildUri(endpoint),
          headers: _headers,
          body: jsonEncode(body ?? {}),
        )
        .timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  // DELETE request
  Future<dynamic> delete(String endpoint) async {
    final response = await _client
        .delete(
          _buildUri(endpoint),
          headers: _headers,
        )
        .timeout(ApiConfig.timeout);

    return _handleResponse(response);
  }

  // Handle API responses
  dynamic _handleResponse(http.Response response) {
    dynamic data;

    if (response.body.isNotEmpty) {
      try {
        data = jsonDecode(
          utf8.decode(response.bodyBytes),
        );
      } on FormatException {
        data = null;
      }
    }

    // Successful response
    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      if (response.body.isNotEmpty && data == null) {
        throw ApiException(
          statusCode: response.statusCode,
          message: 'Invalid JSON response.',
        );
      }

      return data;
    }

    // Handle expired or invalid authentication
    if (response.statusCode == 401) {
      clearToken();
    }

    // Extract backend error message
    final message = data is Map
        ? data['message']?.toString() ?? 'Request failed.'
        : 'Request failed (${response.statusCode}).';

    throw ApiException(
      statusCode: response.statusCode,
      message: message,
      errors: data is Map ? data['errors'] : null,
    );
  }
}

// Custom API exception
class ApiException implements Exception {
  final int statusCode;
  final String message;
  final dynamic errors;

  const ApiException({
    required this.statusCode,
    required this.message,
    this.errors,
  });

  @override
  String toString() {
    return 'API Error ($statusCode): $message';
  }
}
