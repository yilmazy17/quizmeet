import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/router/fade_page_route.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/premium_app_bar.dart';
import '../../../../shared/widgets/premium_status_builder.dart';
import '../../../browse/presentation/pages/candidate_profile_preview_page.dart';
import '../../domain/entities/quiz_attempt_candidate.dart';
import '../bloc/quiz_attempts_bloc.dart';
import '../bloc/quiz_attempts_event.dart';
import '../bloc/quiz_attempts_state.dart';

/// `4. Denemeler` — a bottom-nav-level tab: everyone who's tried and
/// failed the viewer's quiz, as a 2-column grid. Free users see every card
/// blurred ("censored") and can only act (solve or remove) on the first
/// one — later cards stay locked until it's cleared. Premium sees every
/// card clearly and can act on any of them in any order.
class QuizAttemptsPage extends StatelessWidget {
  const QuizAttemptsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<QuizAttemptsBloc>()..add(const QuizAttemptsStarted()),
      child: const _QuizAttemptsView(),
    );
  }
}

class _QuizAttemptsView extends StatelessWidget {
  const _QuizAttemptsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PremiumStatusBuilder(
      builder: (context, isPremium) => Scaffold(
        appBar: PremiumAppBar(
          title: l10n.quizAttemptsTabLabel,
          isPremium: isPremium,
        ),
        body: SafeArea(
          child: BlocConsumer<QuizAttemptsBloc, QuizAttemptsState>(
            listenWhen: (previous, current) =>
                current.actionFailure != null &&
                current.actionFailure != previous.actionFailure,
            listener: (context, state) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(l10n.genericErrorTitle)));
            },
            builder: (context, state) {
              if (state.isLoading && !state.hasLoaded) {
                return const AppLoadingIndicator();
              }

              final Widget content;
              if (state.failure != null && state.candidates.isEmpty) {
                content = _CenteredMessage(
                  title: l10n.genericErrorTitle,
                  action: AppPrimaryButton(
                    label: l10n.retryAction,
                    onPressed: () => context.read<QuizAttemptsBloc>().add(
                      const QuizAttemptsRefreshRequested(),
                    ),
                  ),
                );
              } else if (state.candidates.isEmpty) {
                content = _CenteredMessage(
                  title: l10n.quizAttemptsEmptyTitle,
                  subtitle: l10n.quizAttemptsEmptySubtitle,
                );
              } else {
                content = GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.7,
                  ),
                  itemCount: state.candidates.length,
                  itemBuilder: (context, index) {
                    final entry = state.candidates[index];
                    final actionable = isPremium || index == 0;
                    return _AttemptCard(
                      entry: entry,
                      censored: !isPremium,
                      actionable: actionable,
                      isBusy: state.busySolverUid == entry.candidate.uid,
                      onDismiss: () => context.read<QuizAttemptsBloc>().add(
                        QuizAttemptsDismissRequested(entry.candidate.uid),
                      ),
                    );
                  },
                );
              }

              // Always an always-scrollable list, even for the centered
              // messages/a shrink-wrapped grid, so pull-to-refresh keeps
              // working regardless of state (see the same fix on My
              // Quizzes and Browse/Chat's list pages).
              return RefreshIndicator(
                onRefresh: () async => context.read<QuizAttemptsBloc>().add(
                  const QuizAttemptsRefreshRequested(),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) => ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    children: [
                      if (state.candidates.isEmpty)
                        SizedBox(height: constraints.maxHeight, child: content)
                      else
                        content,
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({required this.title, this.subtitle, this.action});

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: brand.muted),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

class _AttemptCard extends StatelessWidget {
  const _AttemptCard({
    required this.entry,
    required this.censored,
    required this.actionable,
    required this.isBusy,
    required this.onDismiss,
  });

  final QuizAttemptCandidate entry;

  /// Free-tier "censoring" — blurs the photo regardless of list position.
  final bool censored;

  /// Whether this specific card's solve/remove actions are enabled — true
  /// for every card once premium, but only the first (still-unresolved)
  /// card for a free user, enforcing the "in order" rule.
  final bool actionable;

  final bool isBusy;
  final VoidCallback onDismiss;

  void _openProfile(BuildContext context) {
    Navigator.of(context).push(
      FadePageRoute(
        builder: (_) => CandidateProfilePreviewPage(candidate: entry.candidate),
      ),
    );
  }

  void _showLockedHint(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.quizAttemptsLockedHint)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final candidate = entry.candidate;
    final photoUrl = candidate.mainPhotoUrl;

    Widget photo = photoUrl == null
        ? ColoredBox(
            color: brand.elevatedSurface,
            child: Icon(Icons.person_outline, color: brand.muted, size: 36),
          )
        : Image.network(photoUrl, fit: BoxFit.cover);
    if (censored && photoUrl != null) {
      photo = ImageFiltered(
        imageFilter: ImageFilter.blur(
          sigmaX: 20,
          sigmaY: 20,
          tileMode: TileMode.decal,
        ),
        child: photo,
      );
    }

    return AppCard(
      padding: EdgeInsets.zero,
      borderRadius: AppRadii.card,
      onTap: actionable
          ? () => _openProfile(context)
          : () => _showLockedHint(context),
      child: ClipRRect(
        borderRadius: AppRadii.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  photo,
                  if (!actionable)
                    Container(
                      color: Colors.black.withValues(alpha: 0.4),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.lock_outline,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  if (actionable)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: isBusy
                          ? const Padding(
                              padding: EdgeInsets.all(4),
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              ),
                            )
                          : Material(
                              color: Colors.black.withValues(alpha: 0.55),
                              shape: const CircleBorder(),
                              child: IconButton(
                                iconSize: 16,
                                padding: const EdgeInsets.all(4),
                                constraints: const BoxConstraints(),
                                tooltip: l10n.quizAttemptsRemoveAction,
                                onPressed: onDismiss,
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    candidate.age == null
                        ? candidate.displayName
                        : '${candidate.displayName}, ${candidate.age}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.quizAttemptsTriedCount(entry.attemptCount),
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: brand.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
