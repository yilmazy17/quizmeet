import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../domain/entities/premium_status.dart';
import '../bloc/premium_bloc.dart';
import '../bloc/premium_event.dart';
import '../bloc/premium_state.dart';
import '../widgets/paywall_benefit_row.dart';
import '../widgets/paywall_gradient_icon.dart';
import '../widgets/paywall_sheet.dart';
import '../widgets/subscription_purchase_footer.dart';
import '../widgets/subscription_tier_picker.dart';
import 'quiz_credits_paywall_page.dart';

/// Shown instead of navigating into `QuizSolvePage` once the free daily
/// solve cap is hit (`PremiumStatus.dailyLimitReached`) — see
/// `CandidateProfileBody`'s "solve quiz" tap handler (screen 2). Also
/// reachable standalone from Profile ([standalone]`: true`, screen 6), in
/// which case the limit-specific framing (progress bar, "X/5 used",
/// countdown, and the "buy credits instead" link) is hidden since it isn't
/// necessarily why the user opened it.
///
/// Note: this widget only ever needs a `BlocProvider<PremiumBloc>` — it
/// doesn't own a full page (still presented via `showPaywallSheet`'s modal
/// bottom sheet, not pushed), but does wrap itself in a local transparent
/// [Scaffold] so `ScaffoldMessenger.of` can show an error [SnackBar] that's
/// actually visible above the sheet — see the comment on the `build` method.
class DailyLimitPaywallPage extends StatelessWidget {
  const DailyLimitPaywallPage({super.key, this.standalone = false});

  final bool standalone;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PremiumBloc>()..add(const PremiumStarted()),
      child: _DailyLimitView(standalone: standalone),
    );
  }
}

class _DailyLimitView extends StatefulWidget {
  const _DailyLimitView({required this.standalone});

  final bool standalone;

  @override
  State<_DailyLimitView> createState() => _DailyLimitViewState();
}

class _DailyLimitViewState extends State<_DailyLimitView> {
  Timer? _ticker;
  Duration? _remaining;
  int _selectedIndex = -1;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _startTicker(Duration? initial) {
    _remaining ??= initial;
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
      final current = _remaining;
      if (current == null || current.inSeconds <= 0) return;
      setState(() => _remaining = current - const Duration(seconds: 1));
    });
  }

  /// Screen 2's "buy quiz credits instead" link — opens screen 4. If that
  /// purchase succeeds, this screen is also done (the caller just wanted
  /// *a* way past the daily cap), so it pops itself with `true` too.
  Future<void> _openQuizCredits(BuildContext context) async {
    final purchased = await showPaywallSheet<bool>(
      context,
      (_) => const QuizCreditsPaywallPage(),
    );
    if (purchased == true && context.mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;

    // A local `Scaffold` here (not just `SafeArea`) so `ScaffoldMessenger.of`
    // below finds one that's actually part of this modal bottom sheet's own
    // subtree — without it, the messenger bubbles up to whatever Scaffold
    // sits on the page *underneath* the sheet, whose SnackBar renders
    // behind the (now full-screen) sheet and is never actually seen.
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: BlocConsumer<PremiumBloc, PremiumState>(
          listenWhen: (previous, current) =>
              (current.isComplete && !previous.isComplete) ||
              (current.actionFailure != null &&
                  current.actionFailure != previous.actionFailure),
          listener: (context, state) {
            if (state.isComplete) {
              Navigator.of(context).pop(true);
              return;
            }
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.genericErrorTitle)));
          },
          builder: (context, state) {
            if (state.isLoading) return const AppLoadingIndicator();
            final status = state.status;
            if (!widget.standalone && status != null) {
              _startTicker(status.timeUntilDailyReset);
            }

            final isPremium = status?.isPremium == true;
            // Already-premium solvers only reach this screen via the
            // standalone Profile entry point, to switch plans — their
            // current plan shouldn't be offered back to them.
            final plans = isPremium
                ? state.subscriptionPlans
                      .where(
                        (p) =>
                            p.productIdentifier !=
                            state.activeSubscriptionProductId,
                      )
                      .toList()
                : state.subscriptionPlans;
            final selectedIndex = _selectedIndex == -1
                ? (plans.isEmpty ? 0 : plans.length - 1)
                : _selectedIndex.clamp(0, plans.isEmpty ? 0 : plans.length - 1);
            final used = status == null
                ? kFreeDailySolveLimit
                : status.dailySolveCount.clamp(0, kFreeDailySolveLimit);

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: widget.standalone
                        ? Alignment.topRight
                        : Alignment.topRight,
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      icon: const Icon(Icons.close),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          if (widget.standalone) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                gradient: brand.gradient,
                                borderRadius: AppRadii.card,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.premiumPaywallTitle,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          color: brand.onGradient,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.premiumHeroTagline,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: brand.onGradient.withValues(
                                            alpha: 0.9,
                                          ),
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                          ] else ...[
                            const PaywallGradientIcon(icon: Icons.bolt),
                            const SizedBox(height: 16),
                            Text(
                              l10n.dailyLimitPaywallTitle,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l10n.dailyLimitPaywallSubtitle(
                                kFreeDailySolveLimit,
                              ),
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: brand.muted),
                            ),
                          ],
                          if (!widget.standalone) ...[
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Text(
                                  l10n.dailyLimitTodayLabel,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const Spacer(),
                                Text(
                                  l10n.dailyLimitUsedCount(
                                    used,
                                    kFreeDailySolveLimit,
                                  ),
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: LinearProgressIndicator(
                                value: kFreeDailySolveLimit == 0
                                    ? 0
                                    : used / kFreeDailySolveLimit,
                                minHeight: 7,
                                backgroundColor: brand.elevatedSurface,
                                valueColor: AlwaysStoppedAnimation(
                                  Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          PaywallBenefitRow(
                            text: l10n.premiumBenefitUnlimitedSolve,
                          ),
                          PaywallBenefitRow(text: l10n.photoPaywallBenefit1),
                          PaywallBenefitRow(
                            text: l10n.premiumBenefitUnlimitedRetries,
                          ),
                          const SizedBox(height: 20),
                          if (plans.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            SubscriptionTierPicker(
                              plans: plans,
                              selectedIndex: selectedIndex,
                              onSelect: (i) =>
                                  setState(() => _selectedIndex = i),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (plans.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    AppPrimaryButton(
                      label: isPremium
                          ? l10n.changePlanAction
                          : l10n.subscribeAction,
                      isLoading: state.isPurchasing,
                      onPressed: () => context.read<PremiumBloc>().add(
                        PremiumPurchaseRequested(plans[selectedIndex]),
                      ),
                    ),
                  ] else
                    Text(
                      l10n.paywallUnavailableMessage,
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: brand.muted),
                    ),
                  if (_remaining != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      l10n.dailyLimitResetCountdown(
                        _formatDuration(_remaining!),
                      ),
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: brand.muted),
                    ),
                  ],
                  const SizedBox(height: 4),
                  SubscriptionPurchaseFooter(
                    isLoading: state.isPurchasing,
                    onRestore: () => context.read<PremiumBloc>().add(
                      const PremiumRestoreRequested(),
                    ),
                  ),
                  if (!widget.standalone) ...[
                    const SizedBox(height: 4),
                    TextButton(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(vertical: 3),
                      ),
                      onPressed: state.isPurchasing
                          ? null
                          : () => _openQuizCredits(context),
                      child: Text(l10n.dailyLimitBuyCreditsPrompt),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}
