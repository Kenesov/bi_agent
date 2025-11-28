import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/api_service.dart';
import '../api/dio_client.dart';
import '../api/sse_service.dart';
import '../models/models.dart';
import '../models/sse_models.dart';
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
  final bool isStreaming;
  final ChatSession? session;
  final List<ChatMessage> messages;
  final List<FileInfo> currentFiles;
  final String? error;
  // Streaming state
  final String? currentStep;
  final String? stepMessage;
  final List<String> completedSteps;

  const ChatState({
    this.isLoading = false,
    this.isSending = false,
    this.isStreaming = false,
    this.session,
    this.messages = const [],
    this.currentFiles = const [],
    this.error,
    this.currentStep,
    this.stepMessage,
    this.completedSteps = const [],
  });

  ChatState copyWith({
    bool? isLoading,
    bool? isSending,
    bool? isStreaming,
    ChatSession? session,
    List<ChatMessage>? messages,
    List<FileInfo>? currentFiles,
    String? error,
    String? currentStep,
    String? stepMessage,
    List<String>? completedSteps,
  }) {
    return ChatState(
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      isStreaming: isStreaming ?? this.isStreaming,
      session: session ?? this.session,
      messages: messages ?? this.messages,
      currentFiles: currentFiles ?? this.currentFiles,
      error: error,
      currentStep: currentStep,
      stepMessage: stepMessage,
      completedSteps: completedSteps ?? this.completedSteps,
    );
  }

  /// Check if currently processing (either sending or streaming)
  bool get isProcessing => isSending || isStreaming;
}

/// Chat Notifier
class ChatNotifier extends StateNotifier<ChatState> {
  final ApiService _apiService;
  final StorageService _storageService;
  final SSEService _sseService;
  StreamSubscription<SSEEvent>? _sseSubscription;

  ChatNotifier(this._apiService, this._storageService, this._sseService)
      : super(const ChatState());

  @override
  void dispose() {
    _sseSubscription?.cancel();
    super.dispose();
  }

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

  /// Send message with SSE streaming
  Future<bool> sendMessageStream(String message) async {
    if (message.trim().isEmpty) return false;

    // Cancel any existing subscription
    await _sseSubscription?.cancel();

    // Reset streaming state and add user message optimistically
    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      role: MessageRole.user,
      content: message,
      createdAt: DateTime.now(),
    );

    final currentMessages = List<ChatMessage>.from(state.messages);
    currentMessages.add(userMessage);

    state = state.copyWith(
      isStreaming: true,
      isSending: false,
      error: null,
      messages: currentMessages,
      currentStep: null,
      stepMessage: null,
      completedSteps: [],
    );

    final completer = Completer<bool>();

    _sseSubscription = _sseService
        .sendMessageStream(
      message: message,
      sessionId: state.session?.id,
    )
        .listen(
      (event) {
        _handleSSEEvent(event, currentMessages);
      },
      onError: (error) {
        debugPrint('SSE Stream error: $error');
        // Remove optimistic message on error
        currentMessages.removeLast();
        state = state.copyWith(
          isStreaming: false,
          messages: currentMessages,
          error: error.toString(),
          currentStep: null,
          stepMessage: null,
        );
        if (!completer.isCompleted) {
          completer.complete(false);
        }
      },
      onDone: () {
        if (!completer.isCompleted) {
          completer.complete(!state.error.toString().isNotEmpty);
        }
      },
      cancelOnError: true,
    );

    return completer.future;
  }

  /// Handle individual SSE events
  void _handleSSEEvent(SSEEvent event, List<ChatMessage> originalMessages) {
    if (event.isStepStarted) {
      final stepData = event.stepData;
      if (stepData != null) {
        state = state.copyWith(
          currentStep: stepData.step,
          stepMessage: stepData.message,
        );
      }
    } else if (event.isStepCompleted) {
      final stepData = event.stepData;
      if (stepData != null) {
        final completedSteps = List<String>.from(state.completedSteps);
        if (!completedSteps.contains(stepData.step)) {
          completedSteps.add(stepData.step);
        }
        state = state.copyWith(
          completedSteps: completedSteps,
          stepMessage: stepData.message,
        );
      }
    } else if (event.isComplete) {
      final completeData = event.completeData;
      if (completeData != null) {
        // Add assistant message
        final assistantMessage = ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString() + '_ai',
          role: MessageRole.assistant,
          content: completeData.response,
          createdAt: DateTime.now(),
        );

        final newMessages = List<ChatMessage>.from(state.messages);
        newMessages.add(assistantMessage);

        // Update or set session
        final session = state.session?.copyWith(
              title: completeData.sessionTitle,
              messages: newMessages,
              messageCount: newMessages.length,
            ) ??
            ChatSession(
              id: completeData.sessionId,
              title: completeData.sessionTitle,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
              messages: newMessages,
              messageCount: newMessages.length,
            );

        _storageService.saveLastSessionId(completeData.sessionId);

        state = ChatState(
          session: session,
          messages: newMessages,
          currentFiles: completeData.files,
        );
      }
    } else if (event.isError) {
      final errorData = event.errorData;
      // Remove optimistic message on error
      originalMessages.removeLast();
      state = state.copyWith(
        isStreaming: false,
        messages: originalMessages,
        error: errorData?.message ?? 'Unknown error occurred',
        currentStep: null,
        stepMessage: null,
      );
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
  final sseService = ref.watch(sseServiceProvider);
  return ChatNotifier(apiService, storageService, sseService);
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
