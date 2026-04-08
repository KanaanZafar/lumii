import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme.dart';
import '../models/message.dart';
import 'typing_indicator.dart';

class MessageBubble extends StatelessWidget {
  final Message message;

  const MessageBubble({super.key, required this.message});

  bool get _isUser => message.role == MessageRole.user;
  bool get _isError => message.role == MessageRole.error;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment:
            _isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // AI avatar (left side only)
          if (!_isUser) ...[
            _AiAvatar(),
            const SizedBox(width: 8),
          ],

          // Bubble
          Flexible(
            child: GestureDetector(
              onLongPress: () => _copyToClipboard(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical:   11,
                ),
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.75,
                ),
                decoration: BoxDecoration(
                  gradient: _isUser
                      ? const LinearGradient(
                          colors: [AppTheme.primary, AppTheme.primaryDark],
                          begin:  Alignment.topLeft,
                          end:    Alignment.bottomRight,
                        )
                      : null,
                  color: _isUser ? null : _bubbleColor,
                  borderRadius: _borderRadius,
                  border: _isError
                      ? Border.all(
                          color: AppTheme.error.withOpacity(0.4),
                        )
                      : null,
                ),
                child: _buildContent(),
              ),
            ),
          ),

          if (_isUser) const SizedBox(width: 8),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 280.ms)
        .slideY(
          begin:    0.08,
          end:      0,
          duration: 280.ms,
          curve:    Curves.easeOut,
        );
  }

  Widget _buildContent() {
    // Show animated dots while waiting for first token
    if (message.isStreaming && message.content.isEmpty) {
      return const TypingIndicator();
    }

    return SelectableText(
      message.content,
      style: GoogleFonts.inter(
        fontSize: 15,
        color:    _isUser ? Colors.white : _textColor,
        height:   1.55,
      ),
    );
  }

  Color get _bubbleColor {
    if (_isError) return AppTheme.error.withOpacity(0.08);
    return AppTheme.aiBubble;
  }

  Color get _textColor {
    if (_isError) return AppTheme.error;
    return AppTheme.textPrimary;
  }

  BorderRadius get _borderRadius {
    if (_isUser) {
      return const BorderRadius.only(
        topLeft:     Radius.circular(18),
        topRight:    Radius.circular(18),
        bottomLeft:  Radius.circular(18),
        bottomRight: Radius.circular(5),
      );
    }
    return const BorderRadius.only(
      topLeft:     Radius.circular(5),
      topRight:    Radius.circular(18),
      bottomLeft:  Radius.circular(18),
      bottomRight: Radius.circular(18),
    );
  }

  void _copyToClipboard(BuildContext context) {
    if (message.content.isEmpty) return;
    Clipboard.setData(ClipboardData(text: message.content));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content:  Text('Copied to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}

class _AiAvatar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width:  28,
      height: 28,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, AppTheme.primaryDark],
          begin:  Alignment.topLeft,
          end:    Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(
        Icons.auto_awesome_rounded,
        size:  13,
        color: Colors.white,
      ),
    );
  }
}
