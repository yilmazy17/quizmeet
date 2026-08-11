import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../bloc/premium_bloc.dart';
import '../bloc/premium_event.dart';
import '../bloc/premium_state.dart';
import '../widgets/paywall_benefit_row.dart';
import '../widgets/paywall_gradient_icon.dart';
import '../widgets/paywall_sheet.dart';
import '../widgets/subscription_purchase_footer.dart';
import '../widgets/subscription_tier_picker.dart';
import 'retry_credits_paywall_page.dart';

/// Screen 3 — shown from `QuizSolvePage`'s failed-result "Retry" action
/// when the solver has no `extraRetryCredits` banked (and isn't premium,
/// which never needs this at all — `submitQuizAttempt`'s cooldown check is
/// skipped entirely for premium solvers). Offers a subscription (unlimited
/// retries with everyone), or a link to screen 5 to buy a one-time retry
/// scoped to just [targetId].
///
/// Pops `true` once the caller can retry [targetId] right now — either a
/// subscription purchase completed here, or screen 5 bought-and-spent a
/// credit on it (bubbled back up by popping this screen too).
class RetryPaywallPage extends StatelessWidget {
  const RetryPaywallPage({
    super.key,
    required this.targetId,
    required this.targetDisplayName,
    this.targetMainPhotoUrl,
    required this.score,
    required this.questionCount,
    required this.threshold,
  });

  final String targetId;
  final String targetDisplayName;
  final String? targetMainPhotoUrl;
  final int score;
  final int questionCount;
  final int threshold;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PremiumBloc>()..add(const PremiumStarted()),
      child: _RetryPaywallView(
        targetId: targetId,
        targetDisplayName: targetDisplayName,
        targetMainPhotoUrl: targetMainPhotoUrl,
        score: score,
        questionCount: questionCount,
        threshold: threshold,
      ),
    );
  }
}

class _RetryPaywallView extends StatefulWidget {
  const _RetryPaywallView({
    required this.targetId,
    required this.targetDisplayName,
    this.targetMainPhotoUrl,
    required this.score,
    required this.questionCount,
    required this.threshold,
  });

  final String targetId;
  final String targetDisplayName;
  final String? targetMainPhotoUrl;
  final int score;
  final int questionCount;
  final int threshold;

  @override
  State<_RetryPaywallView> createState() => _RetryPaywallViewState();
}

class _RetryPaywallViewState extends State<_RetryPaywallView> {
  int _selectedIndex = -1;

  Future<void> _openRetryCredits(BuildContext context) async {
    final unlocked = await showPaywallSheet<bool>(
      context,
      (_) => RetryCreditsPaywallPage(targetId: widget.targetId),
    );
    if (unlocked == true && context.mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;

    // Local `Scaffold` (not just `SafeArea`) so `ScaffoldMessenger.of` below
    // finds one inside this modal bottom sheet's own subtree — otherwise it
    // bubbles up to the page underneath, whose SnackBar renders behind the
    // (full-screen) sheet and is never actually seen.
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
            final plans = state.subscriptionPlans;
            final selectedIndex = _selectedIndex == -1
                ? (plans.isEmpty ? 0 : plans.length - 1)
                : _selectedIndex.clamp(0, plans.isEmpty ? 0 : plans.length - 1);

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      icon: const Icon(Icons.close),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          widget.targetMainPhotoUrl == null
                              ? const PaywallGradientIcon(icon: Icons.replay)
                              : ClipRRect(
                                  borderRadius: AppRadii.card,
                                  child: SizedBox(
                                    width: 160,
                                    height: 160,
                                    child: Image.network(
                                      widget.targetMainPhotoUrl!,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.retryPaywallTitle,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.retryPaywallSubtitle(
                              widget.score,
                              widget.questionCount,
                              widget.targetDisplayName,
                              widget.threshold,
                            ),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: brand.muted),
                          ),
                          const SizedBox(height: 14),
                          PaywallBenefitRow(
                            text: l10n.premiumBenefitUnlimitedRetries,
                          ),
                          PaywallBenefitRow(
                            text: l10n.premiumBenefitUnlimitedSolve,
                          ),
                          PaywallBenefitRow(text: l10n.photoPaywallBenefit1),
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
                      label: l10n.subscribeAction,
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
                  const SizedBox(height: 4),
                  SubscriptionPurchaseFooter(
                    isLoading: state.isPurchasing,
                    onRestore: () => context.read<PremiumBloc>().add(
                      const PremiumRestoreRequested(),
                    ),
                  ),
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
                        : () => _openRetryCredits(context),
                    child: Text(l10n.retryBuyCreditsPrompt),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
