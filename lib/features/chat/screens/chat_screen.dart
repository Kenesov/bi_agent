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
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);

    // Scroll to bottom when new messages arrive
    ref.listen<ChatState>(chatProvider, (previous, next) {
      if (previous?.messages.length != next.messages.length) {
        _scrollToBottom();
      }
    });

    return Column(
      children: [
        // Messages Area
        Expanded(
          child: chatState.isLoading
              ? const Center(child: CircularProgressIndicator())
              : chatState.messages.isEmpty
                  ? const WelcomeView()
                  : _buildMessagesList(chatState),
        ),

        // Error Banner
        if (chatState.error != null) _buildErrorBanner(chatState.error!),

        // Chat Input
        ChatInput(
          onSend: (message) async {
            // Use streaming for better UX
            await ref.read(chatProvider.notifier).sendMessageStream(message);
          },
          isEnabled: !chatState.isProcessing,
        ),
      ],
    );
  }

  Widget _buildMessagesList(ChatState chatState) {
    // Show progress indicator when streaming or sending
    final showProgress = chatState.isStreaming || chatState.isSending;

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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

        return MessageBubble(
          message: message,
          files: isLast && message.isAssistant ? chatState.currentFiles : null,
        ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0);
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
