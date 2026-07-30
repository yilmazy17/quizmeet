import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/router/fade_page_route.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../domain/entities/browse_candidate.dart';
import '../bloc/browse_bloc.dart';
import '../bloc/browse_event.dart';
import '../bloc/browse_state.dart';
import 'quiz_solve_placeholder_page.dart';

class BrowsePage extends StatelessWidget {
  const BrowsePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BrowseBloc>()..add(const BrowseStarted()),
      child: const _BrowseView(),
    );
  }
}

class _BrowseView extends StatelessWidget {
  const _BrowseView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.browsePageTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: l10n.signOut,
            onPressed: () => context.read<AuthBloc>().add(const AuthSignOutRequested()),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<BrowseBloc, BrowseState>(
          builder: (context, state) {
            if (state.isLoading && state.candidates.isEmpty) {
              return const AppLoadingIndicator();
            }

            if (state.failure != null && state.candidates.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.genericErrorTitle, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      AppPrimaryButton(
                        label: l10n.retryAction,
                        onPressed: () => context.read<BrowseBloc>().add(const BrowseRefreshRequested()),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (state.candidates.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.browseEmptyTitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.browseEmptySubtitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: brand.muted),
                      ),
                    ],
                  ),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async => context.read<BrowseBloc>().add(const BrowseRefreshRequested()),
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: state.candidates.length,
                separatorBuilder: (_, _) => const SizedBox(height: 9),
                itemBuilder: (context, index) => _CandidateCard(candidate: state.candidates[index]),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CandidateCard extends StatelessWidget {
  const _CandidateCard({required this.candidate});

  final BrowseCandidate candidate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;

    return AppCard(
      borderRadius: AppRadii.listRow,
      onTap: () => Navigator.of(context).push(
        FadePageRoute(
          builder: (_) => QuizSolvePlaceholderPage(candidateName: candidate.displayName),
        ),
      ),
      child: Row(
        children: [
          AppAvatar(
            label: candidate.displayName.isEmpty ? '?' : candidate.displayName.substring(0, 1).toUpperCase(),
            size: 44,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(candidate.displayName, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  l10n.commonInterestsCount(candidate.commonCategoryCount),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: brand.muted),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.primary),
        ],
      ),
    );
  }
}
