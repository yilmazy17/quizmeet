import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/domain/moderation_types.dart';
import '../../../../shared/domain/quiz_language.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/premium_app_bar.dart';
import '../../../../shared/widgets/premium_status_builder.dart';
import '../../../../shared/widgets/report_modal.dart';
import '../../domain/entities/browse_candidate.dart';
import '../bloc/browse_bloc.dart';
import '../bloc/browse_event.dart';
import '../bloc/browse_state.dart';
import 'candidate_profile_preview_page.dart';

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

    // Sign out now lives in Profile, not here — this app bar just wears
    // the same premium gradient treatment as the bottom nav bar.
    return PremiumStatusBuilder(
      builder: (context, isPremium) => Scaffold(
        appBar: PremiumAppBar(
          title: l10n.browsePageTitle,
          isPremium: isPremium,
        ),
        body: SafeArea(
          child: Column(
            children: [
              const _FilterBar(),
              const Expanded(child: _CandidateList()),
            ],
          ),
        ),
      ),
    );
  }
}

/// Horizontally scrollable row of filter chips — distance and age today,
/// laid out so more filters can sit alongside them once Profile ships more
/// preference data.
class _FilterBar extends StatelessWidget {
  const _FilterBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: const [
            _DistanceFilterChip(),
            SizedBox(width: 8),
            _AgeFilterChip(),
            SizedBox(width: 8),
            _QuizLanguageFilterChip(),
          ],
        ),
      ),
    );
  }
}

class _QuizLanguageFilterChip extends StatelessWidget {
  const _QuizLanguageFilterChip();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<BrowseBloc>();
    final languages = context.select(
      (BrowseBloc bloc) => bloc.state.quizLanguages,
    );
    final allSelected = languages.length == QuizLanguage.values.length;
    final label = allSelected
        ? l10n.browseQuizLanguagesAll
        : languages
              .map(
                (language) => language == QuizLanguage.turkish
                    ? l10n.quizLanguageTurkish
                    : l10n.quizLanguageEnglish,
              )
              .join(', ');

    return AppChip(
      label: label,
      selected: !allSelected,
      onTap: () => showModalBottomSheet<void>(
        context: context,
        backgroundColor: context.quizmeetColors.canvas,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: _QuizLanguageFilterSheet(initialLanguages: languages),
        ),
      ),
    );
  }
}

class _QuizLanguageFilterSheet extends StatefulWidget {
  const _QuizLanguageFilterSheet({required this.initialLanguages});

  final Set<QuizLanguage> initialLanguages;

  @override
  State<_QuizLanguageFilterSheet> createState() =>
      _QuizLanguageFilterSheetState();
}

class _QuizLanguageFilterSheetState extends State<_QuizLanguageFilterSheet> {
  late final Set<QuizLanguage> _languages = {...widget.initialLanguages};

  void _toggle(QuizLanguage language) {
    setState(() {
      if (_languages.contains(language)) {
        if (_languages.length > 1) _languages.remove(language);
      } else {
        _languages.add(language);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.browseQuizLanguagesFilterLabel,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.quizLanguageTurkish),
              value: _languages.contains(QuizLanguage.turkish),
              onChanged: (_) => _toggle(QuizLanguage.turkish),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.quizLanguageEnglish),
              value: _languages.contains(QuizLanguage.english),
              onChanged: (_) => _toggle(QuizLanguage.english),
            ),
            const SizedBox(height: 12),
            AppPrimaryButton(
              label: l10n.browseFilterDoneAction,
              onPressed: () {
                context.read<BrowseBloc>().add(
                  BrowseQuizLanguagesChanged({..._languages}),
                );
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DistanceFilterChip extends StatelessWidget {
  const _DistanceFilterChip();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<BrowseBloc>();
    final range = context.select(
      (BrowseBloc bloc) => (bloc.state.minDistanceKm, bloc.state.maxDistanceKm),
    );
    final (minDistanceKm, maxDistanceKm) = range;
    final isActive =
        minDistanceKm != kDefaultMinDistanceKm ||
        maxDistanceKm != kDefaultMaxDistanceKm;

    return AppChip(
      label: l10n.browseDistanceRangeValue(minDistanceKm, maxDistanceKm),
      selected: isActive,
      onTap: () => showModalBottomSheet<void>(
        context: context,
        backgroundColor: context.quizmeetColors.canvas,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: _DistanceFilterSheet(
            initialMinDistanceKm: minDistanceKm,
            initialMaxDistanceKm: maxDistanceKm,
          ),
        ),
      ),
    );
  }
}

/// Dragging only moves this sheet's own local [_values] so the thumb tracks
/// the finger smoothly — the bloc event (Firestore save + candidate
/// refetch) only fires once, when "Done" is tapped, not on every drag frame
/// or even on release.
class _DistanceFilterSheet extends StatefulWidget {
  const _DistanceFilterSheet({
    required this.initialMinDistanceKm,
    required this.initialMaxDistanceKm,
  });

  final int initialMinDistanceKm;
  final int initialMaxDistanceKm;

  @override
  State<_DistanceFilterSheet> createState() => _DistanceFilterSheetState();
}

class _DistanceFilterSheetState extends State<_DistanceFilterSheet> {
  late RangeValues _values = RangeValues(
    widget.initialMinDistanceKm.toDouble(),
    widget.initialMaxDistanceKm.toDouble(),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final minDistanceKm = _values.start.round();
    final maxDistanceKm = _values.end.round();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.browseDistanceFilterLabel,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  l10n.browseDistanceRangeValue(minDistanceKm, maxDistanceKm),
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: brand.muted),
                ),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(trackHeight: 4),
              child: RangeSlider(
                values: _values,
                min: kDistanceSliderMinKm.toDouble(),
                max: kDistanceSliderMaxKm.toDouble(),
                divisions: (kDistanceSliderMaxKm - kDistanceSliderMinKm) ~/ 10,
                labels: RangeLabels(
                  l10n.browseDistanceValueKm(minDistanceKm),
                  l10n.browseDistanceValueKm(maxDistanceKm),
                ),
                onChanged: (values) => setState(() => _values = values),
              ),
            ),
            const SizedBox(height: 12),
            AppPrimaryButton(
              label: l10n.browseFilterDoneAction,
              onPressed: () {
                context.read<BrowseBloc>().add(
                  BrowseDistanceRangeChanged(
                    minDistanceKm: minDistanceKm,
                    maxDistanceKm: maxDistanceKm,
                  ),
                );
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AgeFilterChip extends StatelessWidget {
  const _AgeFilterChip();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<BrowseBloc>();
    final range = context.select(
      (BrowseBloc bloc) => (bloc.state.minAgeYears, bloc.state.maxAgeYears),
    );
    final (minAgeYears, maxAgeYears) = range;
    final isActive =
        minAgeYears != kDefaultMinAgeYears ||
        maxAgeYears != kDefaultMaxAgeYears;

    return AppChip(
      label: l10n.browseAgeRangeValue(minAgeYears, maxAgeYears),
      selected: isActive,
      onTap: () => showModalBottomSheet<void>(
        context: context,
        backgroundColor: context.quizmeetColors.canvas,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: _AgeFilterSheet(
            initialMinAgeYears: minAgeYears,
            initialMaxAgeYears: maxAgeYears,
          ),
        ),
      ),
    );
  }
}

/// Same "drag locally, apply once on Done" shape as `_DistanceFilterSheet`.
class _AgeFilterSheet extends StatefulWidget {
  const _AgeFilterSheet({
    required this.initialMinAgeYears,
    required this.initialMaxAgeYears,
  });

  final int initialMinAgeYears;
  final int initialMaxAgeYears;

  @override
  State<_AgeFilterSheet> createState() => _AgeFilterSheetState();
}

class _AgeFilterSheetState extends State<_AgeFilterSheet> {
  late RangeValues _values = RangeValues(
    widget.initialMinAgeYears.toDouble(),
    widget.initialMaxAgeYears.toDouble(),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final minAgeYears = _values.start.round();
    final maxAgeYears = _values.end.round();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.browseAgeFilterLabel,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  l10n.browseAgeRangeValue(minAgeYears, maxAgeYears),
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: brand.muted),
                ),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(trackHeight: 4),
              child: RangeSlider(
                values: _values,
                min: kAgeSliderMinYears.toDouble(),
                max: kAgeSliderMaxYears.toDouble(),
                divisions: kAgeSliderMaxYears - kAgeSliderMinYears,
                labels: RangeLabels(
                  l10n.browseAgeValueYears(minAgeYears),
                  l10n.browseAgeValueYears(maxAgeYears),
                ),
                onChanged: (values) => setState(() => _values = values),
              ),
            ),
            const SizedBox(height: 12),
            AppPrimaryButton(
              label: l10n.browseFilterDoneAction,
              onPressed: () {
                context.read<BrowseBloc>().add(
                  BrowseAgeRangeChanged(
                    minAgeYears: minAgeYears,
                    maxAgeYears: maxAgeYears,
                  ),
                );
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CandidateList extends StatelessWidget {
  const _CandidateList();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;

    return BlocConsumer<BrowseBloc, BrowseState>(
      listenWhen: (previous, current) =>
          previous.candidates != current.candidates,
      listener: (context, state) {
        // Warm candidate photos before they become the active profile so
        // moving to the next person feels immediate.
        for (final candidate in state.candidates) {
          final url = candidate.mainPhotoUrl;
          if (url != null) {
            precacheImage(NetworkImage(url), context, onError: (_, _) {});
          }
        }
      },
      builder: (context, state) {
        if (state.isLoading && state.candidates.isEmpty) {
          return const AppLoadingIndicator();
        }

        final Widget content;
        if (state.failure != null && state.candidates.isEmpty) {
          content = Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.genericErrorTitle, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  AppPrimaryButton(
                    label: l10n.retryAction,
                    onPressed: () => context.read<BrowseBloc>().add(
                      const BrowseRefreshRequested(),
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (state.candidates.isEmpty) {
          content = Center(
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
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: brand.muted),
                  ),
                ],
              ),
            ),
          );
        } else {
          final index = state.currentCandidateIndex.clamp(
            0,
            state.candidates.length - 1,
          );
          final candidate = state.candidates[index];
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.06, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: CandidateProfileBody(
              key: ValueKey(candidate.uid),
              candidate: candidate,
              onMatchCreated: () => context.read<BrowseBloc>().add(
                const BrowseRefreshRequested(),
              ),
              onTryNextPerson: () => context.read<BrowseBloc>().add(
                const BrowseNextCandidateRequested(),
              ),
              onSolveFinished: () => context.read<BrowseBloc>().add(
                const BrowseRefreshRequested(),
              ),
              onReportProfile: () async {
                final submitted = await ReportModal.show(
                  context,
                  targetUserId: candidate.uid,
                  sourceScreen: ReportSource.discover,
                  reportTypes: ReportType.values,
                );
                if (submitted == true && context.mounted) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(content: Text(l10n.reportSuccessMessage)),
                    );
                }
              },
            ),
          );
        }

        // Error/empty states above aren't naturally scrollable, so wrap
        // them in an always-scrollable list too — otherwise
        // `RefreshIndicator` has nothing to register the pull gesture on
        // and pull-to-refresh silently does nothing.
        return RefreshIndicator(
          onRefresh: () async =>
              context.read<BrowseBloc>().add(const BrowseRefreshRequested()),
          child: LayoutBuilder(
            builder: (context, constraints) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(height: constraints.maxHeight, child: content),
              ],
            ),
          ),
        );
      },
    );
  }
}
