import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/router/fade_page_route.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/premium_app_bar.dart';
import '../../../../shared/widgets/premium_status_builder.dart';
import '../../../premium/domain/entities/premium_status.dart';
import '../../../premium/domain/repositories/premium_repository.dart';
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

class _CandidateList extends StatefulWidget {
  const _CandidateList();

  @override
  State<_CandidateList> createState() => _CandidateListState();
}

class _CandidateListState extends State<_CandidateList> {
  bool _isPremium = false;
  StreamSubscription<PremiumStatus>? _premiumSubscription;

  @override
  void initState() {
    super.initState();
    // Live listener so a change in `isPremium` (purchase, expiration, or a
    // manual Firestore edit) shows/hides every row's photo instantly
    // instead of only after the list is rebuilt some other way.
    _premiumSubscription = sl<PremiumRepository>().watchStatus().listen((
      status,
    ) {
      if (mounted) setState(() => _isPremium = status.isPremium);
    });
  }

  @override
  void dispose() {
    _premiumSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;

    return BlocConsumer<BrowseBloc, BrowseState>(
      listenWhen: (previous, current) =>
          previous.candidates != current.candidates,
      listener: (context, state) {
        // Warm the image cache for each candidate's (still-blurred) main
        // photo as soon as the list loads, so CandidateProfilePreviewPage
        // doesn't show a blank loading gap when opened — the blur itself is
        // applied at render time (ImageFiltered), so a precached decode is
        // all that's needed for it to paint instantly.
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
          content = ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: state.candidates.length,
            separatorBuilder: (_, _) => const SizedBox(height: 9),
            itemBuilder: (context, index) => _CandidateCard(
              candidate: state.candidates[index],
              isPremium: _isPremium,
            ),
          );
          return RefreshIndicator(
            onRefresh: () async =>
                context.read<BrowseBloc>().add(const BrowseRefreshRequested()),
            child: content,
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

class _CandidateCard extends StatelessWidget {
  const _CandidateCard({required this.candidate, required this.isPremium});

  final BrowseCandidate candidate;

  /// Premium unlocks photos everywhere, not just the preview page — a
  /// premium browser sees the candidate's actual (unblurred) main photo
  /// here instead of the initial-letter placeholder.
  final bool isPremium;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final distanceKm = candidate.distanceKm;

    return AppCard(
      borderRadius: AppRadii.listRow,
      onTap: () {
        // Captured as a plain Dart reference, not read again later — a page
        // pushed via `Navigator.push` from here sits in the same Navigator
        // but outside this widget's `Provider` scope, so `context.read` from
        // deep inside the solve flow can't reach this `BrowseBloc` on its
        // own once a match is created several pages down.
        final browseBloc = context.read<BrowseBloc>();
        Navigator.of(context).push(
          FadePageRoute(
            builder: (_) => CandidateProfilePreviewPage(
              candidate: candidate,
              onMatchCreated: () =>
                  browseBloc.add(const BrowseRefreshRequested()),
            ),
          ),
        );
      },
      child: Row(
        children: [
          AppAvatar(
            label: candidate.displayName.isEmpty
                ? '?'
                : candidate.displayName.substring(0, 1).toUpperCase(),
            size: 44,
            child: (isPremium && candidate.mainPhotoUrl != null)
                ? Image.network(
                    candidate.mainPhotoUrl!,
                    fit: BoxFit.cover,
                    width: 44,
                    height: 44,
                    // Already warmed by this list's own `precacheImage` pass
                    // above, so this is a cache hit in the common case —
                    // same tinted-placeholder/fade-in fallback used
                    // elsewhere for the rare miss.
                    loadingBuilder: (context, child, progress) =>
                        progress == null
                        ? child
                        : ColoredBox(color: brand.elevatedSurface),
                    frameBuilder:
                        (context, child, frame, wasSynchronouslyLoaded) {
                          if (wasSynchronouslyLoaded) return child;
                          return AnimatedOpacity(
                            opacity: frame == null ? 0 : 1,
                            duration: const Duration(milliseconds: 200),
                            child: child,
                          );
                        },
                  )
                : null,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  candidate.displayName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  distanceKm == null
                      ? l10n.commonInterestsCount(candidate.commonCategoryCount)
                      : '${l10n.commonInterestsCount(candidate.commonCategoryCount)} · '
                            '${l10n.browseDistanceAwayLabel(distanceKm.round())}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: brand.muted),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            color: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }
}
