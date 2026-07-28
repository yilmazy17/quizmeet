import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_secondary_button.dart';
import '../../../../shared/widgets/quizmeet_logo.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

/// `1. GİRİŞ` in the design system: logo, tagline, Google/Apple sign-in.
///
/// Note: the design file's OAuth buttons use abstract placeholder icons
/// (a small gradient/ink square), which is what's reproduced here. Before
/// App Store submission, Apple's Sign in with Apple button must follow
/// Apple's HIG button styling requirements (App Review Guideline 4.8) —
/// swap the Apple button for `sign_in_with_apple`'s `SignInWithAppleButton`
/// widget, or verify this custom styling still satisfies those guidelines.
class SignInPage extends StatelessWidget {
  const SignInPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;

    return Scaffold(
      body: SafeArea(
        child: BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) => current.failure != null,
          listener: (context, state) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.genericErrorTitle)));
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              children: [
                const Spacer(flex: 3),
                const QuizmeetLogo(),
                const SizedBox(height: 8),
                Text(
                  l10n.appTagline,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: brand.muted),
                ),
                const Spacer(flex: 4),
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    return Column(
                      children: [
                        AppSecondaryButton(
                          label: l10n.continueWithGoogle,
                          isLoading: state.isAuthenticating,
                          leading: _ProviderDot(color: null),
                          onPressed: () => context.read<AuthBloc>().add(const AuthGoogleSignInRequested()),
                        ),
                        const SizedBox(height: 10),
                        AppSecondaryButton(
                          label: l10n.continueWithApple,
                          isLoading: state.isAuthenticating,
                          leading: _ProviderDot(color: Theme.of(context).colorScheme.onSurface),
                          onPressed: () => context.read<AuthBloc>().add(const AuthAppleSignInRequested()),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.authTermsNote,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: brand.muted),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The design's abstract `.dot-ic` OAuth button icon: a gradient-filled
/// square for Google, or a solid `ink`-colored one (`.dark-ic`) for Apple.
class _ProviderDot extends StatelessWidget {
  const _ProviderDot({required this.color});

  /// Null renders the brand gradient (Google); a color renders solid
  /// (Apple's `.dark-ic` variant).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        gradient: color == null ? brand.gradient : null,
        color: color,
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }
}
