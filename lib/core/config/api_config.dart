
class ApiConfig {
  // Backend base URL
  static const String baseUrl =
      'http://127.0.0.1:8001/api';

  // Authentication endpoints
  static const String login = '/login';

  // Admin endpoints
  static const String books = '/admin/books';
  static const String authors = '/admin/authors';
  static const String categories = '/admin/categories';

  // Request timeout
  static const Duration timeout = Duration(seconds: 30);
}
