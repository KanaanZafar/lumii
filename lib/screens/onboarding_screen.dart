import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme.dart';
import '../providers/chat_provider.dart';
import 'chat_screen.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = TextEditingController();
  final _focusNode  = FocusNode();
  bool   _obscure   = true;
  bool   _saving    = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final key = _controller.text.trim();
    if (key.isEmpty) {
      setState(() => _error = 'Please enter your Gemini API key.');
      return;
    }
    // Basic format sanity check
    if (!key.startsWith('AIza') || key.length < 20) {
      setState(() => _error = 'That doesn\'t look like a valid Gemini API key.');
      return;
    }

    setState(() { _saving = true; _error = null; });
    await ref.read(apiKeyProvider.notifier).save(key);

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const ChatScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: GestureDetector(
          onTap: _focusNode.unfocus,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 52, 28, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Logo ────────────────────────────────
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.primary, AppTheme.primaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(17),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    size: 28,
                    color: Colors.white,
                  ),
                )
                    .animate()
                    .scale(duration: 550.ms, curve: Curves.elasticOut),

                const SizedBox(height: 36),

                // ── Headline ─────────────────────────────
                Text(
                  'Welcome to\nLumii.',
                  style: GoogleFonts.inter(
                    fontSize: 38,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                    height: 1.1,
                    letterSpacing: -1,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 200.ms)
                    .slideY(begin: 0.2, end: 0, delay: 200.ms, duration: 450.ms, curve: Curves.easeOut),

                const SizedBox(height: 14),

                Text(
                  'Your AI assistant, powered by Google Gemini.\nPaste your API key below to get started.',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    color: AppTheme.textSecondary,
                    height: 1.55,
                  ),
                ).animate().fadeIn(delay: 380.ms),

                const SizedBox(height: 48),

                // ── Field label ──────────────────────────
                Text(
                  'GEMINI API KEY',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textSecondary,
                    letterSpacing: 1.8,
                  ),
                ),

                const SizedBox(height: 8),

                // ── Text field ───────────────────────────
                TextField(
                  controller:  _controller,
                  focusNode:   _focusNode,
                  obscureText: _obscure,
                  style: GoogleFonts.inter(
                    color:    AppTheme.textPrimary,
                    fontSize: 15,
                  ),
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    hintText: 'AIzaSy...',
                    hintStyle: GoogleFonts.inter(
                      color:    AppTheme.textSecondary.withOpacity(0.45),
                      fontSize: 15,
                    ),
                    filled:    true,
                    fillColor: AppTheme.surface,
                    errorText: _error,
                    errorStyle: GoogleFonts.inter(
                      color:    AppTheme.error,
                      fontSize: 12,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical:   16,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppTheme.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppTheme.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppTheme.primary,
                        width: 1.5,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppTheme.error),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppTheme.error,
                        width: 1.5,
                      ),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppTheme.textSecondary,
                        size: 20,
                      ),
                      onPressed: () =>
                          setState(() => _obscure = !_obscure),
                    ),
                  ),
                ).animate().fadeIn(delay: 500.ms),

                const SizedBox(height: 10),

                // ── Link ─────────────────────────────────
                Text(
                  'Get a free key at aistudio.google.com →',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppTheme.primary,
                    decoration: TextDecoration.underline,
                    decorationColor: AppTheme.primary.withOpacity(0.5),
                  ),
                ).animate().fadeIn(delay: 580.ms),

                const SizedBox(height: 52),

                // ── CTA button ───────────────────────────
                SizedBox(
                  width:  double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          AppTheme.primary.withOpacity(0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: _saving
                        ? const SizedBox(
                            width:  20,
                            height: 20,
                            child:  CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Start chatting',
                            style: GoogleFonts.inter(
                              fontSize:   16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 650.ms)
                    .slideY(
                      begin: 0.3,
                      end:   0,
                      delay: 650.ms,
                      duration: 450.ms,
                      curve: Curves.easeOut,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
