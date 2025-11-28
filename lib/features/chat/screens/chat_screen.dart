import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/providers/chat_provider.dart';
import '../../../core/utils/app_theme.dart';
import '../widgets/chat_input.dart';
import '../widgets/message_bubble.dart';
import '../widgets/step_progress_indicator.dart';
import '../widgets/typing_indicator.dart';
import '../widgets/welcome_view.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Listen for message changes to scroll to bottom
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.listen<ChatState>(chatProvider, (previous, next) {
        if (previous?.messages.length != next.messages.length) {
          _scrollToBottom();
        }
      });
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final target = _scrollController.position.maxScrollExtent;
      _scrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;

    return Stack(
      children: [
        // Messages Area - fills the screen with bottom padding for input
        Positioned.fill(
          bottom: 76 + bottomPadding + keyboardHeight,
          child: chatState.isLoading
              ? const Center(child: CircularProgressIndicator())
              : chatState.messages.isEmpty
                  ? const WelcomeView()
                  : _buildMessagesList(chatState),
        ),

        // Error Banner
        if (chatState.error != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 76 + bottomPadding + keyboardHeight,
            child: _buildErrorBanner(chatState.error!),
          ),

        // Chat Input - positioned at bottom with keyboard offset
        Positioned(
          left: 0,
          right: 0,
          bottom: keyboardHeight,
          child: ChatInput(
            onSend: (message) async {
              await ref.read(chatProvider.notifier).sendMessageStream(message);
            },
            isEnabled: !chatState.isProcessing,
          ),
        ),
      ],
    );
  }

  Widget _buildMessagesList(ChatState chatState) {
    // Show progress indicator when streaming or sending
    final showProgress = chatState.isStreaming || chatState.isSending;

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemCount: chatState.messages.length + (showProgress ? 1 : 0),
      itemBuilder: (context, index) {
        // Show progress indicator while streaming/sending
        if (index == chatState.messages.length && showProgress) {
          // Use StepProgressIndicator for streaming, TypingIndicator for regular sending
          if (chatState.isStreaming) {
            return StepProgressIndicator(
              currentStep: chatState.currentStep,
              stepMessage: chatState.stepMessage,
              completedSteps: chatState.completedSteps,
            );
          } else {
            return const TypingIndicator();
          }
        }

        final message = chatState.messages[index];

        final isLast = index == chatState.messages.length - 1;
        final bubble = MessageBubble(message: message);

        if (isLast) {
          return bubble.animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0);
        }
        return bubble;

      },
    );
  }

  Widget _buildErrorBanner(String error) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: AppColors.error.withOpacity(0.1),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              error,
              style: const TextStyle(color: AppColors.error, fontSize: 14),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            color: AppColors.error,
            onPressed: () => ref.read(chatProvider.notifier).clearError(),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.5);
  }
}
