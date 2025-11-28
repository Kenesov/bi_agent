/// API Constants for BI Agent
class ApiConstants {
  ApiConstants._();

  /// Base URL
  static const String baseUrl = 'https://localagent.diyarbek.uz';
  static const String apiVersion = '/api/v1';
  static String get apiUrl => '$baseUrl$apiVersion';

  /// Auth Endpoints
  static const String login = '/token/';
  static const String refreshToken = '/token/refresh/';

  /// Sessions Endpoints
  static const String sessions = '/sessions/';
  static String sessionById(String id) => '/sessions/$id/';
  static String sessionMessages(String id) => '/sessions/$id/messages/';
  static String clearSession(String id) => '/sessions/$id/clear/';
  static const String sendMessage = '/sessions/send_message/';

  /// SSE Streaming Endpoint
  static const String sendMessageStream = '/api/v1/sessions/stream/';

  /// Messages Endpoints
  static const String messages = '/messages/';
  static String messageById(String id) => '/messages/$id/';

  /// Config Endpoints
  static const String config = '/config/';
  static const String configMe = '/config/me/';
  static String configById(int id) => '/config/$id/';

  /// Timeouts (faqat connection uchun)
  static const Duration connectTimeout = Duration(seconds: 60);
}

/// Storage Keys
class StorageKeys {
  StorageKeys._();

  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';
  static const String username = 'username';
  static const String isLoggedIn = 'is_logged_in';
  static const String themeMode = 'theme_mode';
  static const String lastSessionId = 'last_session_id';
}