import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../providers/chat_provider.dart';
import '../widgets/chat_input.dart';
import '../widgets/message_bubble.dart';
import 'onboarding_screen.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ── Dialogs / sheets ──────────────────────────────────────
  void _confirmClear() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Clear conversation?',
          style: GoogleFonts.inter(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'All messages will be deleted and a new session will begin.',
          style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: Navigator.of(ctx).pop,
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(color: AppTheme.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              ref.read(chatProvider.notifier).clearChat();
              Navigator.of(ctx).pop();
            },
            child: Text(
              'Clear',
              style: GoogleFonts.inter(
                color: AppTheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openSettings() {
    showModalBottomSheet<void>(
      context:          context,
      backgroundColor:  AppTheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _SettingsSheet(),
    );
  }

  // ── Build ─────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);

    // Auto-scroll whenever messages update
    ref.listen<ChatState>(chatProvider, (prev, next) {
      final prevLen  = prev?.messages.length ?? 0;
      final nextLen  = next.messages.length;
      final streaming = next.messages.isNotEmpty && next.messages.last.isStreaming;

      if (nextLen != prevLen || streaming) {
        _scrollToBottom();
      }
    });

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: _buildAppBar(chatState),
      body: Column(
        children: [
          // ── Message list / empty state ─────────────────
          Expanded(
            child: chatState.messages.isEmpty
                ? _EmptyState(
                    onSuggestion: (s) =>
                        ref.read(chatProvider.notifier).send(s),
                  )
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                    itemCount: chatState.messages.length,
                    itemBuilder: (_, i) => MessageBubble(
                      message: chatState.messages[i],
                    ),
                  ),
          ),

          // ── Input bar ──────────────────────────────────
          ChatInput(
            onSend:    (text) => ref.read(chatProvider.notifier).send(text),
            isLoading: chatState.isLoading,
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(ChatState chatState) {
    return AppBar(
      backgroundColor: AppTheme.background,
      titleSpacing: 0,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width:  34,
            height: 34,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 16,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'Lumii',
            style: GoogleFonts.inter(
              fontSize:   19,
              fontWeight: FontWeight.w700,
              color:      AppTheme.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
      actions: [
        if (chatState.messages.isNotEmpty)
          IconButton(
            tooltip: 'Clear chat',
            icon:    const Icon(Icons.delete_outline_rounded, size: 22),
            color:   AppTheme.textSecondary,
            onPressed: _confirmClear,
          ),
        IconButton(
          tooltip: 'Settings',
          icon:    const Icon(Icons.settings_outlined, size: 22),
          color:   AppTheme.textSecondary,
          onPressed: _openSettings,
        ),
        const SizedBox(width: 4),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppTheme.border),
      ),
    );
  }
}

// ── Empty / welcome state ─────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final void Function(String) onSuggestion;
  const _EmptyState({required this.onSuggestion});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width:  76,
              height: 76,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primary.withOpacity(0.18),
                    AppTheme.primaryDark.withOpacity(0.08),
                  ],
                  begin: Alignment.topLeft,
                  end:   Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                size:  34,
                color: AppTheme.primary,
              ),
            )
                .animate()
                .scale(duration: 500.ms, curve: Curves.elasticOut),

            const SizedBox(height: 20),

            Text(
              'How can I help?',
              style: GoogleFonts.inter(
                fontSize:   23,
                fontWeight: FontWeight.w600,
                color:      AppTheme.textPrimary,
                letterSpacing: -0.3,
              ),
            ).animate().fadeIn(delay: 150.ms),

            const SizedBox(height: 8),

            Text(
              'Ask me anything — I\'m here to think alongside you.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color:    AppTheme.textSecondary,
                height:   1.55,
              ),
            ).animate().fadeIn(delay: 250.ms),

            const SizedBox(height: 36),

            ...AppConstants.suggestions.asMap().entries.map(
              (entry) => _SuggestionTile(
                text:    entry.value,
                delay:   350 + entry.key * 80,
                onTap:   () => onSuggestion(entry.value),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  final String text;
  final int    delay;
  final VoidCallback onTap;

  const _SuggestionTile({
    required this.text,
    required this.delay,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            color:        AppTheme.surface,
            borderRadius: BorderRadius.circular(13),
            border:       Border.all(color: AppTheme.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color:    AppTheme.textPrimary,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size:  12,
                color: AppTheme.textSecondary,
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: delay))
        .slideY(
          begin:    0.15,
          end:      0,
          delay:    Duration(milliseconds: delay),
          duration: 380.ms,
          curve:    Curves.easeOut,
        );
  }
}

// ── Settings bottom sheet ─────────────────────────────────────
class _SettingsSheet extends ConsumerStatefulWidget {
  @override
  ConsumerState<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends ConsumerState<_SettingsSheet> {
  late final TextEditingController _ctrl;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: ref.read(apiKeyProvider) ?? '');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24, 24, 24,
        MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width:  36,
              height: 4,
              decoration: BoxDecoration(
                color:        AppTheme.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          const SizedBox(height: 20),

          Text(
            'Settings',
            style: GoogleFonts.inter(
              fontSize:   20,
              fontWeight: FontWeight.w700,
              color:      AppTheme.textPrimary,
            ),
          ),

          const SizedBox(height: 22),

          Text(
            'GEMINI API KEY',
            style: GoogleFonts.inter(
              fontSize:    10,
              fontWeight:  FontWeight.w700,
              color:       AppTheme.textSecondary,
              letterSpacing: 1.8,
            ),
          ),

          const SizedBox(height: 8),

          TextField(
            controller: _ctrl,
            obscureText: _obscure,
            style: GoogleFonts.inter(
              color: AppTheme.textPrimary,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              hintText: 'AIzaSy...',
              hintStyle: GoogleFonts.inter(
                color: AppTheme.textSecondary.withOpacity(0.4),
              ),
              filled:    true,
              fillColor: AppTheme.surfaceVariant,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical:   14,
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppTheme.textSecondary,
                  size:  18,
                ),
                onPressed: () =>
                    setState(() => _obscure = !_obscure),
              ),
            ),
          ),

          const SizedBox(height: 16),

          SizedBox(
            width:  double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () async {
                await ref
                    .read(apiKeyProvider.notifier)
                    .save(_ctrl.text.trim());
                if (mounted) Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                'Save key',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600),
              ),
            ),
          ),

          const SizedBox(height: 8),

          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () async {
                await ref.read(apiKeyProvider.notifier).clear();
                if (mounted) {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => const OnboardingScreen(),
                    ),
                  );
                }
              },
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.error,
                minimumSize: const Size(double.infinity, 44),
              ),
              child: Text(
                'Remove API key',
                style: GoogleFonts.inter(fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
