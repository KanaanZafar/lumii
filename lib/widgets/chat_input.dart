import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme.dart';

class ChatInput extends StatefulWidget {
  final void Function(String) onSend;
  final bool isLoading;

  const ChatInput({
    super.key,
    required this.onSend,
    required this.isLoading,
  });

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final _controller = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final next = _controller.text.trim().isNotEmpty;
    if (next != _hasText) setState(() => _hasText = next);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    if (!_hasText || widget.isLoading) return;
    final text = _controller.text.trim();
    _controller.clear();
    widget.onSend(text);
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.background,
        border: Border(
          top: BorderSide(color: AppTheme.border, width: 1),
        ),
      ),
      padding: EdgeInsets.fromLTRB(14, 10, 14, bottomPadding + 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // ── Text field ───────────────────────────────
          Expanded(
            child: Container(
              constraints: const BoxConstraints(maxHeight: 130),
              decoration: BoxDecoration(
                color:        AppTheme.surface,
                borderRadius: BorderRadius.circular(26),
                border:       Border.all(color: AppTheme.border),
              ),
              child: TextField(
                controller:      _controller,
                maxLines:        null,
                keyboardType:    TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                style: GoogleFonts.inter(
                  color:    AppTheme.textPrimary,
                  fontSize: 15,
                ),
                decoration: InputDecoration(
                  hintText: 'Message Lumii…',
                  hintStyle: GoogleFonts.inter(
                    color:    AppTheme.textSecondary.withOpacity(0.55),
                    fontSize: 15,
                  ),
                  border:         InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical:   11,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 10),

          // ── Send button ──────────────────────────────
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve:    Curves.easeInOut,
            width:  46,
            height: 46,
            decoration: BoxDecoration(
              color: (_hasText && !widget.isLoading)
                  ? AppTheme.primary
                  : AppTheme.surface,
              shape:  BoxShape.circle,
              border: Border.all(
                color: (_hasText && !widget.isLoading)
                    ? AppTheme.primary
                    : AppTheme.border,
              ),
            ),
            child: Material(
              color:        Colors.transparent,
              shape:        const CircleBorder(),
              clipBehavior: Clip.hardEdge,
              child: InkWell(
                onTap: (_hasText && !widget.isLoading) ? _send : null,
                child: Center(
                  child: widget.isLoading
                      ? const SizedBox(
                          width:  18,
                          height: 18,
                          child:  CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppTheme.textSecondary,
                          ),
                        )
                      : Icon(
                          Icons.arrow_upward_rounded,
                          size:  20,
                          color: _hasText
                              ? Colors.white
                              : AppTheme.textSecondary,
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
