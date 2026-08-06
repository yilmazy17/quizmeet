import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../../features/auth/presentation/bloc/auth_state.dart';
import '../../../features/profile/domain/repositories/profile_repository.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../widgets/app_loading_indicator.dart';
import '../../widgets/quizmeet_logo.dart';

/// Shown while the app boots: DI/services initializing, then auth state
/// resolving to route into onboarding, quiz-builder, or the main app shell.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  bool _precached = false;

  /// Warms the image cache with the signed-in user's own photos while the
  /// app is otherwise idle here (bootstrapping) — by the time they actually
  /// open the Profile tab later, its photo grid should already be cached
  /// instead of loading from scratch. Same `precacheImage` pattern already
  /// used for Browse candidate photos/Chat counterparty photos; fire-
  /// and-forget, doesn't block or affect the gate's own redirect.
  ///
  /// Triggered off `AuthBloc` (already provided app-wide, see `app.dart`)
  /// rather than reading `AuthService`/`ProfileRepository` at `initState`
  /// time — the auth stream hasn't necessarily resolved that early, so this
  /// waits for the state that actually carries a uid. `ProfileRepository`
  /// is still called directly (not via a dedicated bloc) since this is a
  /// one-off side effect with nothing to render, not app state.
  Future<void> _precacheOwnPhotos(String uid) async {
    if (_precached) return;
    _precached = true;
    final result = await sl<ProfileRepository>().fetchProfile();
    if (!mounted) return;
    result.when(
      ok: (profile) {
        for (final photo in profile.photos) {
          if (photo != null) {
            precacheImage(NetworkImage(photo.url), context, onError: (_, _) {});
          }
        }
      },
      err: (_) {},
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          current.status == AuthStatus.authenticated && current.user != null,
      listener: (context, state) => _precacheOwnPhotos(state.user!.uid),
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const QuizmeetLogo(),
                const SizedBox(height: 8),
                Text(
                  l10n.appTagline,
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: muted),
                ),
                const SizedBox(height: 40),
                const AppLoadingIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
