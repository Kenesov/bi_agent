import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../models/sse_models.dart';
import '../utils/storage_service.dart';
import 'api_constants.dart';

/// SSE Service Provider
final sseServiceProvider = Provider<SSEService>((ref) {
  final storageService = ref.watch(storageServiceProvider);
  return SSEService(storageService);
});

/// SSE Service for handling Server-Sent Events streaming
class SSEService {
  final StorageService _storageService;
  http.Client? _client;

  SSEService(this._storageService);

  /// Send a message and receive SSE stream
  Stream<SSEEvent> sendMessageStream({
    required String message,
    String? sessionId,
  }) async* {
    _client = http.Client();

    try {
      final token = await _storageService.getAccessToken();
      if (token == null) {
        yield SSEEvent(
          type: 'error',
          data: {'step': 'auth', 'message': 'Not authenticated'},
        );
        return;
      }

      final request = http.Request(
        'POST',
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.sendMessageStream}'),
      );

      request.headers.addAll({
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
        'Accept': 'text/event-stream',
        'Cache-Control': 'no-cache',
      });

      request.body = jsonEncode({
        'message': message,
        if (sessionId != null) 'session_id': sessionId,
      });

      if (kDebugMode) {
        debugPrint('SSE Request: ${request.url}');
        debugPrint('SSE Body: ${request.body}');
      }

      final response = await _client!.send(request);

      if (response.statusCode != 200) {
        final body = await response.stream.bytesToString();
        if (kDebugMode) {
          debugPrint('SSE Error Response: $body');
        }
        yield SSEEvent(
          type: 'error',
          data: {
            'step': 'connection',
            'message': 'Failed to connect: ${response.statusCode}',
          },
        );
        return;
      }

      String buffer = '';

      await for (final chunk in response.stream.transform(utf8.decoder)) {
        buffer += chunk;

        // Parse SSE events from buffer
        while (buffer.contains('\n\n')) {
          final eventEnd = buffer.indexOf('\n\n');
          final eventData = buffer.substring(0, eventEnd);
          buffer = buffer.substring(eventEnd + 2);

          final event = _parseSSEEvent(eventData);
          if (event != null) {
            if (kDebugMode) {
              debugPrint('SSE Event: ${event.type} - ${event.data}');
            }
            yield event;

            // Stop streaming on complete or error
            if (event.isComplete || event.isError) {
              return;
            }
          }
        }
      }
    } catch (e, stackTrace) {
      if (kDebugMode) {
        debugPrint('SSE Error: $e');
        debugPrint('Stack trace: $stackTrace');
      }
      yield SSEEvent(
        type: 'error',
        data: {
          'step': 'connection',
          'message': _getErrorMessage(e),
        },
      );
    } finally {
      _client?.close();
      _client = null;
    }
  }

  /// Parse a single SSE event from raw data
  SSEEvent? _parseSSEEvent(String eventData) {
    String? eventType;
    String? data;

    for (final line in eventData.split('\n')) {
      if (line.startsWith('event: ')) {
        eventType = line.substring(7).trim();
      } else if (line.startsWith('data: ')) {
        data = line.substring(6).trim();
      }
    }

    if (eventType != null && data != null) {
      try {
        final jsonData = jsonDecode(data) as Map<String, dynamic>;
        return SSEEvent(
          type: eventType,
          data: jsonData,
        );
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Failed to parse SSE data: $data');
        }
        return null;
      }
    }
    return null;
  }

  /// Get user-friendly error message
  String _getErrorMessage(dynamic error) {
    final errorStr = error.toString().toLowerCase();
    if (errorStr.contains('socketexception') ||
        errorStr.contains('connection refused')) {
      return 'No internet connection';
    } else if (errorStr.contains('timeout')) {
      return 'Connection timeout';
    } else if (errorStr.contains('handshake')) {
      return 'SSL/TLS error';
    }
    return 'Connection error: ${error.toString()}';
  }

  /// Cancel the current stream
  void cancel() {
    _client?.close();
    _client = null;
  }
}
