import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../bloc/premium_bloc.dart';
import '../bloc/premium_event.dart';
import '../bloc/premium_state.dart';
import '../widgets/paywall_benefit_row.dart';
import '../widgets/paywall_gradient_icon.dart';
import '../widgets/subscription_tier_picker.dart';

/// Screen 1 — shown when tapping the blurred main photo on a candidate's
/// profile preview (`CandidateProfileBody`). Presented as a full-height
/// bottom sheet via `showPaywallSheet` (see the call site). Pops `true`
/// once a subscription purchase completes, so the caller can refresh its
/// own premium-status check and stop blurring.
class PhotoUnlockPaywallPage extends StatelessWidget {
  const PhotoUnlockPaywallPage({super.key, required this.candidateDisplayName});

  final String candidateDisplayName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PremiumBloc>()..add(const PremiumStarted()),
      child: _PhotoUnlockView(candidateDisplayName: candidateDisplayName),
    );
  }
}

class _PhotoUnlockView extends StatefulWidget {
  const _PhotoUnlockView({required this.candidateDisplayName});

  final String candidateDisplayName;

  @override
  State<_PhotoUnlockView> createState() => _PhotoUnlockViewState();
}

class _PhotoUnlockViewState extends State<_PhotoUnlockView> {
  int _selectedIndex = -1;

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
            // Defaults to the last (best-value, usually annual) tier until the
            // solver taps a different one.
            final selectedIndex = _selectedIndex == -1
                ? (plans.isEmpty ? 0 : plans.length - 1)
                : _selectedIndex.clamp(0, plans.isEmpty ? 0 : plans.length - 1);

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
                          const SizedBox(height: 12),
                          const PaywallGradientIcon(icon: Icons.lock_outline),
                          const SizedBox(height: 18),
                          Text(
                            l10n.photoPaywallTitle(widget.candidateDisplayName),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.photoPaywallSubtitle,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: brand.muted),
                          ),
                          const SizedBox(height: 20),
                          PaywallBenefitRow(text: l10n.photoPaywallBenefit1),
                          PaywallBenefitRow(
                            text: l10n.premiumBenefitUnlimitedSolve,
                          ),
                          PaywallBenefitRow(text: l10n.photoPaywallBenefit2),
                          if (plans.isNotEmpty) ...[
                            const SizedBox(height: 18),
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
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: state.isPurchasing
                        ? null
                        : () => context.read<PremiumBloc>().add(
                            const PremiumRestoreRequested(),
                          ),
                    child: Text(l10n.restorePurchasesAction),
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
