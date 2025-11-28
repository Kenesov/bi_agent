import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import 'api_constants.dart';
import 'dio_client.dart';

/// API Service provider
final apiServiceProvider = Provider<ApiService>((ref) {
  final dio = ref.watch(dioProvider);
  return ApiService(dio);
});

/// API Service - All API calls
class ApiService {
  final Dio _dio;

  ApiService(this._dio);

  // ==================== Auth ====================

  /// Login and get JWT tokens
  Future<TokenModel> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.login,
        data: {
          'username': username,
          'password': password,
        },
      );
      return TokenModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Refresh access token
  Future<TokenModel> refreshToken(String refreshToken) async {
    try {
      final response = await _dio.post(
        ApiConstants.refreshToken,
        data: {'refresh': refreshToken},
      );
      return TokenModel(
        access: response.data['access'],
        refresh: response.data['refresh'] ?? refreshToken,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  // ==================== Sessions ====================

  /// Get all chat sessions
  Future<List<ChatSessionListItem>> getSessions() async {
    try {
      final response = await _dio.get(ApiConstants.sessions);
      return (response.data as List)
          .map((json) => ChatSessionListItem.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Get a single session with messages
  Future<ChatSession> getSession(String id) async {
    try {
      final response = await _dio.get(ApiConstants.sessionById(id));
      return ChatSession.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Create a new session
  Future<ChatSession> createSession({String? title}) async {
    try {
      final response = await _dio.post(
        ApiConstants.sessions,
        data: title != null ? {'title': title} : {},
      );
      return ChatSession.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Update session (e.g., title)
  Future<ChatSession> updateSession(String id, {String? title}) async {
    try {
      final response = await _dio.patch(
        ApiConstants.sessionById(id),
        data: {'title': title},
      );
      return ChatSession.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Delete a session
  Future<void> deleteSession(String id) async {
    try {
      await _dio.delete(ApiConstants.sessionById(id));
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Clear all messages in a session
  Future<void> clearSession(String id) async {
    try {
      await _dio.post(ApiConstants.clearSession(id));
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Get messages for a session
  Future<List<ChatMessage>> getSessionMessages(String sessionId) async {
    try {
      final response = await _dio.get(ApiConstants.sessionMessages(sessionId));
      return (response.data as List)
          .map((json) => ChatMessage.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Send a message to the AI agent
  Future<SendMessageResponse> sendMessage({
    required String message,
    String? sessionId,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.sendMessage,
        data: {
          'message': message,
          if (sessionId != null) 'session_id': sessionId,
        },
      );
      return SendMessageResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  // ==================== Messages ====================

  /// Get all messages
  Future<List<ChatMessage>> getMessages() async {
    try {
      final response = await _dio.get(ApiConstants.messages);
      return (response.data as List)
          .map((json) => ChatMessage.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Get a single message
  Future<ChatMessage> getMessage(String id) async {
    try {
      final response = await _dio.get(ApiConstants.messageById(id));
      return ChatMessage.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  // ==================== Config ====================

  /// Get all configs
  Future<List<OdooConfig>> getConfigs() async {
    try {
      final response = await _dio.get(ApiConstants.config);
      return (response.data as List)
          .map((json) => OdooConfig.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Get current user's config
  Future<OdooConfig> getMyConfig() async {
    try {
      final response = await _dio.get(ApiConstants.configMe);
      return OdooConfig.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Get config by ID
  Future<OdooConfig> getConfig(int id) async {
    try {
      final response = await _dio.get(ApiConstants.configById(id));
      return OdooConfig.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
