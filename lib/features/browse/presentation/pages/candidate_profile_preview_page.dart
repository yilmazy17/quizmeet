import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/router/fade_page_route.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/app_secondary_button.dart';
import '../../../../shared/widgets/step_progress_bar.dart';
import '../../../../shared/widgets/zoomable_photo_viewer.dart';
import '../../../onboarding/presentation/extended_info_labels.dart';
import '../../../premium/domain/entities/premium_status.dart';
import '../../../premium/domain/repositories/premium_repository.dart';
import '../../../premium/presentation/pages/daily_limit_paywall_page.dart';
import '../../../premium/presentation/pages/photo_unlock_paywall_page.dart';
import '../../../premium/presentation/pages/quiz_credits_paywall_page.dart';
import '../../../premium/presentation/widgets/paywall_sheet.dart';
import '../../../quiz_builder/data/category_cache_service.dart';
import '../../../quiz_builder/domain/entities/category.dart';
import '../../../quiz_solve/presentation/pages/quiz_solve_page.dart';
import '../../domain/entities/browse_candidate.dart';

/// Shown before a solve attempt starts — a blurred main photo (photos only
/// reveal on a chat reply per spec §2.1, not built yet), the extended-info
/// fields collected at onboarding, and this candidate's top-level interest
/// categories — so tapping a browse row isn't an immediate commitment to
/// solving their quiz.
///
/// Note: spec §2.1 says extended info should stay hidden until a
/// solve-match/reply reveal fires — shown unconditionally here per explicit
/// product direction (2026-08-01), ahead of Chat landing the real reveal
/// mechanism. Revisit once that exists.
///
/// Just a `Scaffold`+`AppBar` wrapper around [CandidateProfileBody] — that
/// widget is the reusable part, also embedded directly (no Scaffold) as the
/// "Profile" tab on `ChatThreadPage`.
class CandidateProfilePreviewPage extends StatelessWidget {
  const CandidateProfilePreviewPage({
    super.key,
    required this.candidate,
    this.alreadyMatched = false,
    this.onMatchCreated,
  });

  final BrowseCandidate candidate;

  /// True when opened from a Chat thread rather than Browse — the solver
  /// already passed this person's quiz, so the photo shows unblurred and
  /// there's no "solve their quiz" action to offer.
  final bool alreadyMatched;

  /// Called right before popping back to Browse after a new match is
  /// created (via the "solve their quiz" flow this page leads to) — Browse
  /// can't discover this on its own since a match created several pushed
  /// pages deep isn't visible to its own `BrowseBloc` through `Provider`.
  /// Unused when [alreadyMatched] is true (no solve action to offer then).
  final VoidCallback? onMatchCreated;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(candidate.displayName)),
      body: SafeArea(
        child: CandidateProfileBody(
          candidate: candidate,
          alreadyMatched: alreadyMatched,
          onMatchCreated: onMatchCreated,
        ),
      ),
    );
  }
}

/// The actual profile content (photo, name/age, location, extended info,
/// interests, and — unless [alreadyMatched] — a "solve their quiz" button).
/// Self-contained (brings its own padding) so it can be dropped into any
/// body: [CandidateProfilePreviewPage]'s `Scaffold`, or a `TabBarView` page.
class CandidateProfileBody extends StatefulWidget {
  const CandidateProfileBody({
    super.key,
    required this.candidate,
    this.alreadyMatched = false,
    this.onMatchCreated,
    this.onTryNextPerson,
    this.onSolveFinished,
    this.onReportProfile,
  });

  final BrowseCandidate candidate;
  final bool alreadyMatched;
  final VoidCallback? onMatchCreated;
  final VoidCallback? onTryNextPerson;
  final VoidCallback? onSolveFinished;
  final VoidCallback? onReportProfile;

  @override
  State<CandidateProfileBody> createState() => _CandidateProfileBodyState();
}

class _CandidateProfileBodyState extends State<CandidateProfileBody> {
  List<Category>? _categories;
  bool _isPremium = false;
  StreamSubscription<PremiumStatus>? _premiumSubscription;

  @override
  void initState() {
    super.initState();
    sl<CategoryCacheService>().categories().then((categories) {
      if (mounted) setState(() => _categories = categories);
    });
    // Live listener, not a one-shot fetch — the blur/lock overlay below
    // should lift the instant `isPremium` actually changes (a purchase's
    // webhook landing, or an expiration), not only after this page is
    // reopened.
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

  Future<void> _openPhotoPaywall(BuildContext context) async {
    await showPaywallSheet<bool>(
      context,
      (_) => PhotoUnlockPaywallPage(
        candidateDisplayName: widget.candidate.displayName,
      ),
    );
  }

  /// Checks the free daily solve cap before committing to the quiz — shows
  /// the daily-limit paywall instead of navigating in if it's already hit.
  /// This is the proactive client-side check for good UX; `submitQuizAttempt`
  /// still enforces the same cap authoritatively server-side regardless.
  Future<void> _handleSolveQuizTap(BuildContext context) async {
    final onSolveFinished = widget.onSolveFinished;
    final statusResult = await sl<PremiumRepository>().fetchStatus();
    if (!context.mounted) return;

    // `isBlockedFromSolving` already accounts for purchased `extraQuizCredits`
    // — if the user has one banked, this is false and the attempt proceeds
    // straight through (the server spends the credit automatically).
    final blocked = statusResult.when(
      ok: (status) => status.isBlockedFromSolving,
      err: (_) => false,
    );
    if (blocked) {
      // Which paywall to show is randomized each time — subscription vs.
      // one-time quiz credits — per product decision, rather than always
      // defaulting to the same offer.
      final showCreditsPaywall = Random().nextBool();
      await showPaywallSheet<bool>(
        context,
        (_) => showCreditsPaywall
            ? const QuizCreditsPaywallPage()
            : const DailyLimitPaywallPage(),
      );
      return;
    }

    await Navigator.of(context).push(
      FadePageRoute(
        builder: (_) => QuizSolvePage(
          targetId: widget.candidate.uid,
          targetDisplayName: widget.candidate.displayName,
          onMatchCreated: widget.onMatchCreated,
        ),
      ),
    );
    onSolveFinished?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final locale = Localizations.localeOf(context).languageCode;
    final candidate = widget.candidate;
    final categories = _categories;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: AppRadii.card,
                        child: SizedBox(
                          width: double.infinity,
                          height: 320,
                          child: candidate.mainPhotoUrl == null
                              ? const _NoVerifiedPhotosPlaceholder()
                              : ((widget.alreadyMatched || _isPremium) &&
                                    candidate.photoUrls.length > 1)
                              ? _PhotoGallery(
                                  photoUrls: candidate.photoUrls,
                                  onPhotoTap: (index) =>
                                      showZoomablePhotoViewer(
                                        context,
                                        photoUrls: candidate.photoUrls,
                                        initialIndex: index,
                                      ),
                                )
                              : _buildMaybeBlurredPhoto(context, brand),
                        ),
                      ),
                      if (widget.onReportProfile != null)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Material(
                            color: Colors.black.withValues(alpha: 0.55),
                            shape: const CircleBorder(),
                            child: IconButton(
                              tooltip: l10n.reportProfileAction,
                              onPressed: widget.onReportProfile,
                              icon: const Icon(
                                Icons.more_horiz,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    candidate.age == null
                        ? candidate.displayName
                        : '${candidate.displayName}, ${candidate.age}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (candidate.locationDisplayName != null) ...[
                    const SizedBox(height: 4),
                    _InfoRow(
                      icon: Icons.location_on_outlined,
                      text: candidate.locationDisplayName!,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    l10n.commonInterestsCount(candidate.commonCategoryCount),
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: brand.muted),
                  ),
                  ..._extendedInfoRows(context, l10n, candidate),
                  const SizedBox(height: 16),
                  Text(
                    l10n.browseInterestsLabel,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 9),
                  if (categories == null)
                    const AppLoadingIndicator()
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final categoryId in candidate.categoryIds)
                          AppChip(
                            label: _nameFor(categories, categoryId, locale),
                            selected: false,
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          if (!widget.alreadyMatched) ...[
            const SizedBox(height: 12),
            if (widget.onTryNextPerson != null)
              Row(
                children: [
                  Expanded(
                    child: AppSecondaryButton(
                      label: l10n.browseNextAction,
                      onPressed: widget.onTryNextPerson,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppPrimaryButton(
                      label: l10n.browseSolveQuizShortAction,
                      onPressed: () => _handleSolveQuizTap(context),
                    ),
                  ),
                ],
              )
            else
              AppPrimaryButton(
                label: l10n.browseSolveQuizShortAction,
                onPressed: () => _handleSolveQuizTap(context),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildMaybeBlurredPhoto(BuildContext context, QuizmeetColors brand) {
    final photo = Image.network(
      widget.candidate.mainPhotoUrl!,
      fit: BoxFit.cover,
      // Browse precaches this URL before the page ever opens, so the
      // common case is `wasSynchronouslyLoaded: true` (cache hit) — paint
      // immediately, no fade. On a cache miss (precache lost the race,
      // e.g. tapped in before it finished), show the same tinted
      // placeholder as the no-photo case instead of a blank/white gap,
      // then fade the photo in.
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : ColoredBox(
              color: brand.elevatedSurface,
              child: const AppLoadingIndicator(),
            ),
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: const Duration(milliseconds: 200),
          child: child,
        );
      },
    );
    if (widget.alreadyMatched || _isPremium) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showZoomablePhotoViewer(
          context,
          photoUrls: widget.candidate.photoUrls,
        ),
        child: photo,
      );
    }

    final l10n = AppLocalizations.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        ImageFiltered(
          imageFilter: ImageFilter.blur(
            sigmaX: 30,
            sigmaY: 30,
            tileMode: TileMode.decal,
          ),
          child: photo,
        ),
        Positioned.fill(
          child: Material(
            color: Colors.black.withValues(alpha: 0.25),
            child: InkWell(
              onTap: () => _openPhotoPaywall(context),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: brand.gradient,
                          borderRadius: AppRadii.avatar,
                        ),
                        child: Icon(
                          Icons.lock_outline,
                          color: brand.onGradient,
                          size: 22,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.photoPaywallTapToUnlock,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.photoPaywallTitle(widget.candidate.displayName),
                        textAlign: TextAlign.center,
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _extendedInfoRows(
    BuildContext context,
    AppLocalizations l10n,
    BrowseCandidate candidate,
  ) {
    final rows = <Widget>[
      if (candidate.job != null)
        _InfoRow(icon: Icons.work_outline, text: candidate.job!),
      if (candidate.school != null)
        _InfoRow(icon: Icons.school_outlined, text: candidate.school!),
      if (candidate.height != null)
        _InfoRow(
          icon: Icons.height,
          text: l10n.browseHeightValue(candidate.height!),
        ),
      if (candidate.relationshipGoal != null)
        _InfoRow(
          icon: Icons.favorite_border,
          text: relationshipGoalLabel(l10n, candidate.relationshipGoal!),
        ),
      if (candidate.smoking != null)
        _InfoRow(
          icon: Icons.local_bar_outlined,
          text: smokingLabel(l10n, candidate.smoking!),
        ),
      if (candidate.drinking != null)
        _InfoRow(
          icon: Icons.local_bar_outlined,
          text: drinkingLabel(l10n, candidate.drinking!),
        ),
      if (candidate.religion != null)
        _InfoRow(
          icon: Icons.self_improvement_outlined,
          text: candidate.religion!,
        ),
      if (candidate.zodiacSign != null)
        _InfoRow(
          icon: Icons.star_border,
          text: zodiacSignLabel(l10n, candidate.zodiacSign!),
        ),
    ];
    return rows.isEmpty ? const [] : [const SizedBox(height: 14), ...rows];
  }

  String _nameFor(List<Category> categories, String categoryId, String locale) {
    for (final category in categories) {
      if (category.id == categoryId) return category.localizedName(locale);
    }
    return categoryId;
  }
}

/// Shown instead of a photo when this person has none that have cleared
/// moderation yet — `mapUserDocToBrowseCandidate` only ever surfaces
/// verified photos (see its doc comment), so a `null` `mainPhotoUrl` means
/// "still pending review", not "no photos uploaded". Applies equally to
/// Browse and to an already-matched Chat counterparty — an unverified
/// photo must stay hidden from the other person either way.
class _NoVerifiedPhotosPlaceholder extends StatelessWidget {
  const _NoVerifiedPhotosPlaceholder();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    return ColoredBox(
      color: brand.elevatedSurface,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: brand.gradient,
                  borderRadius: AppRadii.avatar,
                ),
                child: Icon(
                  Icons.hourglass_top_outlined,
                  color: brand.onGradient,
                  size: 22,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.candidatePhotosUnderVerificationTitle,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.candidatePhotosUnderVerificationSubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: brand.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Swipeable gallery for visible photos (premium Discover or an existing
/// match). Only shown when `photoUrls.length > 1`, so there are always at
/// least two segments in the progress bar.
class _PhotoGallery extends StatefulWidget {
  const _PhotoGallery({required this.photoUrls, required this.onPhotoTap});

  final List<String> photoUrls;
  final ValueChanged<int> onPhotoTap;

  @override
  State<_PhotoGallery> createState() => _PhotoGalleryState();
}

class _PhotoGalleryState extends State<_PhotoGallery> {
  final _controller = PageController();
  int _index = 0;
  bool _precached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Warms every photo (not just the first, visible one) into the image
    // cache as soon as the gallery mounts, so swiping ahead doesn't wait on
    // a fresh network fetch — same `precacheImage` pattern already used for
    // Browse's candidate list and Chat's counterparty photos. Precaching
    // page 0 too is harmless: it resolves to the same cache entry
    // `PageView` is already loading, no duplicate request.
    if (_precached) return;
    _precached = true;
    for (final url in widget.photoUrls) {
      precacheImage(NetworkImage(url), context, onError: (_, _) {});
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    return Stack(
      children: [
        PageView.builder(
          controller: _controller,
          itemCount: widget.photoUrls.length,
          onPageChanged: (index) => setState(() => _index = index),
          // Without this, PageView disposes a page once it's swiped a
          // couple of positions away, so swiping back rebuilds a fresh
          // `Image.network` — even though the bytes are still in Flutter's
          // image cache, that rebuild briefly shows the loading state
          // again. `_KeepAlivePage` keeps every visited page's element
          // (and its already-resolved image stream) alive for the gallery's
          // lifetime instead, so once a photo has loaded once, it stays
          // loaded — Instagram-post style.
          itemBuilder: (context, index) => _KeepAlivePage(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => widget.onPhotoTap(index),
              child: Image.network(
                widget.photoUrls[index],
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                // No `loadingBuilder` here used to mean a blank/white frame
                // while each photo fetched — this swaps it for a tinted
                // placeholder with a spinner, then fades the photo in once
                // it's actually decoded.
                loadingBuilder: (context, child, progress) => progress == null
                    ? child
                    : ColoredBox(
                        color: brand.elevatedSurface,
                        child: const AppLoadingIndicator(),
                      ),
                frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                  if (wasSynchronouslyLoaded) return child;
                  return AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: child,
                  );
                },
              ),
            ),
          ),
        ),
        Positioned(
          top: 10,
          left: 10,
          right: 10,
          child: StepProgressBar(
            current: _index + 1,
            total: widget.photoUrls.length,
          ),
        ),
      ],
    );
  }
}

/// Keeps [child] mounted for as long as its `PageView` ancestor is alive,
/// even once scrolled off-screen far enough that it would otherwise be
/// disposed and rebuilt on returning to it.
class _KeepAlivePage extends StatefulWidget {
  const _KeepAlivePage({required this.child});

  final Widget child;

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage>
    with AutomaticKeepAliveClientMixin<_KeepAlivePage> {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: brand.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
