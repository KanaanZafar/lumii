import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme.dart';
import '../providers/chat_provider.dart';
import 'chat_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    // Give the provider time to load the API key from prefs
    await Future.delayed(const Duration(milliseconds: 2400));
    if (!mounted) return;

    final apiKey = ref.read(apiKeyProvider);
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) =>
            (apiKey != null && apiKey.isNotEmpty)
                ? const ChatScreen()
                : const OnboardingScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ── Logo ────────────────────────────────────
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primary, AppTheme.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withOpacity(0.35),
                    blurRadius: 28,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                size: 40,
                color: Colors.white,
              ),
            )
                .animate()
                .scale(
                  duration: 650.ms,
                  curve: Curves.elasticOut,
                  begin: const Offset(0.4, 0.4),
                )
                .fadeIn(duration: 400.ms),

            const SizedBox(height: 22),

            // ── Wordmark ─────────────────────────────────
            Text(
              'Lumii',
              style: GoogleFonts.inter(
                fontSize: 38,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
                letterSpacing: -1,
              ),
            )
                .animate()
                .fadeIn(delay: 350.ms, duration: 500.ms)
                .slideY(
                  begin: 0.25,
                  end: 0,
                  delay: 350.ms,
                  duration: 500.ms,
                  curve: Curves.easeOut,
                ),

            const SizedBox(height: 6),

            Text(
              'Powered by Gemini',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppTheme.textSecondary,
                letterSpacing: 0.5,
              ),
            ).animate().fadeIn(delay: 700.ms, duration: 500.ms),
          ],
        ),
      ),
    );
  }
}
