import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/models/models.dart';
import '../../../core/utils/app_theme.dart';
import 'file_attachment.dart';

class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final List<FileInfo>? files;

  const MessageBubble({
    super.key,
    required this.message,
    this.files,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment:
        message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Assistant Avatar
          if (message.isAssistant) ...[
            _buildAvatar(isDark),
            const SizedBox(width: 12),
          ],

          // Message Content
          Flexible(
            child: Column(
              crossAxisAlignment: message.isUser
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                // Message Bubble
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.75,
                  ),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: message.isUser
                        ? AppColors.userBubble
                        : (isDark
                        ? AppColors.assistantBubbleDark
                        : AppColors.assistantBubbleLight),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(message.isUser ? 16 : 4),
                      bottomRight: Radius.circular(message.isUser ? 4 : 16),
                    ),
                  ),
                  child: message.isUser
                      ? Text(
                    message.content,
                    style: const TextStyle(
                      color: AppColors.userBubbleText,
                      fontSize: 15,
                    ),
                  )
                      : _buildMarkdownContent(context, isDark),
                ),

                // File Attachments
                if (files != null && files!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: files!
                        .map((file) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: FileAttachment(file: file),
                    ))
                        .toList(),
                  ),
                ],

                // Timestamp & Actions
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      DateFormat('HH:mm').format(message.createdAt),
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark
                            ? AppColors.textTertiaryDark
                            : AppColors.textTertiaryLight,
                      ),
                    ),
                    if (message.isAssistant) ...[
                      const SizedBox(width: 8),
                      _buildCopyButton(context),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // User Avatar
          if (message.isUser) ...[
            const SizedBox(width: 12),
            _buildUserAvatar(isDark),
          ],
        ],
      ),
    );
  }

  Widget _buildAvatar(bool isDark) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.smart_toy_outlined,
        color: Colors.white,
        size: 20,
      ),
    );
  }

  Widget _buildUserAvatar(bool isDark) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.backgroundLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Icon(
        Icons.person_outline,
        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
        size: 20,
      ),
    );
  }

  Widget _buildMarkdownContent(BuildContext context, bool isDark) {
    return MarkdownBody(
      data: message.content,
      selectable: true,
      styleSheet: MarkdownStyleSheet(
        p: TextStyle(
          color: isDark
              ? AppColors.assistantBubbleTextDark
              : AppColors.assistantBubbleTextLight,
          fontSize: 15,
          height: 1.5,
        ),
        h1: TextStyle(
          color: isDark
              ? AppColors.assistantBubbleTextDark
              : AppColors.assistantBubbleTextLight,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        h2: TextStyle(
          color: isDark
              ? AppColors.assistantBubbleTextDark
              : AppColors.assistantBubbleTextLight,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        h3: TextStyle(
          color: isDark
              ? AppColors.assistantBubbleTextDark
              : AppColors.assistantBubbleTextLight,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
        code: TextStyle(
          backgroundColor:
          isDark ? Colors.black26 : AppColors.primary.withOpacity(0.1),
          color: AppColors.primary,
          fontFamily: 'monospace',
          fontSize: 13,
        ),
        codeblockDecoration: BoxDecoration(
          color: isDark ? Colors.black26 : AppColors.primary.withOpacity(0.05),
          borderRadius: BorderRadius.circular(8),
        ),
        codeblockPadding: const EdgeInsets.all(12),
        blockquoteDecoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: AppColors.primary,
              width: 3,
            ),
          ),
        ),
        blockquotePadding: const EdgeInsets.only(left: 12),
        listBullet: TextStyle(
          color: isDark
              ? AppColors.assistantBubbleTextDark
              : AppColors.assistantBubbleTextLight,
        ),
        tableHead: TextStyle(
          fontWeight: FontWeight.bold,
          color: isDark
              ? AppColors.assistantBubbleTextDark
              : AppColors.assistantBubbleTextLight,
        ),
        tableBody: TextStyle(
          color: isDark
              ? AppColors.assistantBubbleTextDark
              : AppColors.assistantBubbleTextLight,
        ),
        tableBorder: TableBorder.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
          width: 1,
        ),
        tableCellsPadding: const EdgeInsets.all(8),
      ),
      onTapLink: (text, href, title) async {
        if (href != null) {
          final uri = Uri.parse(href);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          }
        }
      },
    );
  }

  Widget _buildCopyButton(BuildContext context) {
    return InkWell(
      onTap: () {
        Clipboard.setData(ClipboardData(text: message.content));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Copied to clipboard'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(
          Icons.copy,
          size: 14,
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.textTertiaryDark
              : AppColors.textTertiaryLight,
        ),
      ),
    );
  }
}