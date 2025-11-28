import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/api_service.dart';
import '../api/dio_client.dart';
import '../models/models.dart';
import '../utils/storage_service.dart';

/// Sessions State
@immutable
class SessionsState {
  final bool isLoading;
  final List<ChatSessionListItem> sessions;
  final String? error;

  const SessionsState({
    this.isLoading = false,
    this.sessions = const [],
    this.error,
  });

  SessionsState copyWith({
    bool? isLoading,
    List<ChatSessionListItem>? sessions,
    String? error,
  }) {
    return SessionsState(
      isLoading: isLoading ?? this.isLoading,
      sessions: sessions ?? this.sessions,
      error: error,
    );
  }
}

/// Sessions Provider
class SessionsNotifier extends StateNotifier<SessionsState> {
  final ApiService _apiService;

  SessionsNotifier(this._apiService) : super(const SessionsState());

  /// Load all sessions
  Future<void> loadSessions() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final sessions = await _apiService.getSessions();
      // Sort by updated_at descending
      sessions.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      state = SessionsState(sessions: sessions);
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load sessions',
      );
    }
  }

  /// Create new session
  Future<ChatSession?> createSession({String? title}) async {
    try {
      final session = await _apiService.createSession(title: title);
      await loadSessions(); // Refresh list
      return session;
    } on ApiException catch (e) {
      state = state.copyWith(error: e.message);
      return null;
    } catch (e) {
      state = state.copyWith(error: 'Failed to create session');
      return null;
    }
  }

  /// Delete session
  Future<bool> deleteSession(String id) async {
    try {
      await _apiService.deleteSession(id);
      state = state.copyWith(
        sessions: state.sessions.where((s) => s.id != id).toList(),
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(error: e.message);
      return false;
    } catch (e) {
      state = state.copyWith(error: 'Failed to delete session');
      return false;
    }
  }

  /// Update session in list
  void updateSessionInList(ChatSessionListItem session) {
    final index = state.sessions.indexWhere((s) => s.id == session.id);
    if (index != -1) {
      final newList = List<ChatSessionListItem>.from(state.sessions);
      newList[index] = session;
      newList.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      state = state.copyWith(sessions: newList);
    }
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

/// Sessions Provider instance
final sessionsProvider =
    StateNotifierProvider<SessionsNotifier, SessionsState>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return SessionsNotifier(apiService);
});

// ==================== Current Chat State ====================

/// Chat State - for current active chat
@immutable
class ChatState {
  final bool isLoading;
  final bool isSending;
  final ChatSession? session;
  final List<ChatMessage> messages;
  final List<FileInfo> currentFiles;
  final String? error;

  const ChatState({
    this.isLoading = false,
    this.isSending = false,
    this.session,
    this.messages = const [],
    this.currentFiles = const [],
    this.error,
  });

  ChatState copyWith({
    bool? isLoading,
    bool? isSending,
    ChatSession? session,
    List<ChatMessage>? messages,
    List<FileInfo>? currentFiles,
    String? error,
  }) {
    return ChatState(
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      session: session ?? this.session,
      messages: messages ?? this.messages,
      currentFiles: currentFiles ?? this.currentFiles,
      error: error,
    );
  }
}

/// Chat Notifier
class ChatNotifier extends StateNotifier<ChatState> {
  final ApiService _apiService;
  final StorageService _storageService;

  ChatNotifier(this._apiService, this._storageService)
      : super(const ChatState());

  /// Load session with messages
  Future<void> loadSession(String sessionId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final session = await _apiService.getSession(sessionId);
      await _storageService.saveLastSessionId(sessionId);
      state = ChatState(
        session: session,
        messages: session.messages,
      );
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Failed to load chat');
    }
  }

  /// Start new chat
  Future<void> startNewChat() async {
    state = const ChatState();
  }

  /// Send message
  Future<bool> sendMessage(String message) async {
    if (message.trim().isEmpty) return false;

    state = state.copyWith(isSending: true, error: null);

    // Add user message optimistically
    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      role: MessageRole.user,
      content: message,
      createdAt: DateTime.now(),
    );

    final currentMessages = List<ChatMessage>.from(state.messages);
    currentMessages.add(userMessage);
    state = state.copyWith(messages: currentMessages);

    try {
      final response = await _apiService.sendMessage(
        message: message,
        sessionId: state.session?.id,
      );

      if (response.success) {
        // Add assistant message
        final assistantMessage = ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString() + '_ai',
          role: MessageRole.assistant,
          content: response.response,
          createdAt: DateTime.now(),
        );

        final newMessages = List<ChatMessage>.from(state.messages);
        newMessages.add(assistantMessage);

        // Update or set session
        final session = state.session?.copyWith(
              title: response.sessionTitle,
              messages: newMessages,
              messageCount: newMessages.length,
            ) ??
            ChatSession(
              id: response.sessionId,
              title: response.sessionTitle,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
              messages: newMessages,
              messageCount: newMessages.length,
            );

        await _storageService.saveLastSessionId(response.sessionId);

        state = ChatState(
          session: session,
          messages: newMessages,
          currentFiles: response.files ?? [],
        );
        return true;
      } else {
        // Remove optimistic message on failure
        currentMessages.removeLast();
        state = state.copyWith(
          isSending: false,
          messages: currentMessages,
          error: 'Failed to send message',
        );
        return false;
      }
    } on ApiException catch (e) {
      // Remove optimistic message on error
      currentMessages.removeLast();
      state = state.copyWith(
        isSending: false,
        messages: currentMessages,
        error: e.message,
      );
      return false;
    } catch (e) {
      currentMessages.removeLast();
      state = state.copyWith(
        isSending: false,
        messages: currentMessages,
        error: 'Failed to send message',
      );
      return false;
    }
  }

  /// Clear current chat messages
  Future<bool> clearChat() async {
    if (state.session == null) return false;

    try {
      await _apiService.clearSession(state.session!.id);
      state = state.copyWith(messages: []);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(error: e.message);
      return false;
    } catch (e) {
      state = state.copyWith(error: 'Failed to clear chat');
      return false;
    }
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Clear current files
  void clearCurrentFiles() {
    state = state.copyWith(currentFiles: []);
  }
}

/// Chat Provider instance
final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  final storageService = ref.watch(storageServiceProvider);
  return ChatNotifier(apiService, storageService);
});

// ==================== Config Provider ====================

/// Config State
@immutable
class ConfigState {
  final bool isLoading;
  final OdooConfig? config;
  final String? error;

  const ConfigState({
    this.isLoading = false,
    this.config,
    this.error,
  });

  ConfigState copyWith({
    bool? isLoading,
    OdooConfig? config,
    String? error,
  }) {
    return ConfigState(
      isLoading: isLoading ?? this.isLoading,
      config: config ?? this.config,
      error: error,
    );
  }
}

/// Config Notifier
class ConfigNotifier extends StateNotifier<ConfigState> {
  final ApiService _apiService;

  ConfigNotifier(this._apiService) : super(const ConfigState());

  /// Load user's config
  Future<void> loadConfig() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final config = await _apiService.getMyConfig();
      state = ConfigState(config: config);
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Failed to load config');
    }
  }
}

/// Config Provider instance
final configProvider =
    StateNotifierProvider<ConfigNotifier, ConfigState>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return ConfigNotifier(apiService);
});
