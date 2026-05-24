// Boot splash for the operator app — shown while OpsAuthController resolves.
//
// Watches [opsAuthControllerProvider] so that if the provider enters hasError
// (Firebase unavailable, token-refresh timeout, etc.) the operator sees an
// error message + retry button instead of spinning forever.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_core/lib_core.dart';

import 'auth_controller.dart';

class OpsBootSplash extends ConsumerStatefulWidget {
  const OpsBootSplash({super.key});

  @override
  ConsumerState<OpsBootSplash> createState() => _OpsBootSplashState();
}

class _OpsBootSplashState extends ConsumerState<OpsBootSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(curved);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authAsync = ref.watch(opsAuthControllerProvider);
    final hasError = authAsync.hasError;

    return Scaffold(
      backgroundColor: YugmaColors.background,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  const AppStringsHi().shopDisplayName,
                  style: const TextStyle(
                    fontFamily: YugmaFonts.devaDisplay,
                    fontSize: YugmaTypeScale.display,
                    height: YugmaLineHeights.tight,
                    color: YugmaColors.primary,
                  ),
                ),
                const SizedBox(height: YugmaSpacing.s2),
                Text(
                  'Ops',
                  style: TextStyle(
                    fontFamily: YugmaFonts.enDisplay,
                    fontSize: YugmaTypeScale.h3,
                    fontStyle: FontStyle.italic,
                    color: YugmaColors.textSecondary,
                  ),
                ),
                const SizedBox(height: YugmaSpacing.s8),
                if (hasError) ...[
                  const Text(
                    'कुछ गड़बड़ हो गई',
                    style: TextStyle(
                      fontFamily: YugmaFonts.devaBody,
                      fontSize: 14,
                      color: YugmaColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () =>
                        ref.invalidate(opsAuthControllerProvider),
                    child: const Text(
                      'फिर कोशिश कीजिए',
                      style: TextStyle(
                        fontFamily: YugmaFonts.devaBody,
                        fontSize: 14,
                        color: YugmaColors.accent,
                      ),
                    ),
                  ),
                ] else ...[
                  CircularProgressIndicator(
                    color: YugmaColors.primary,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
