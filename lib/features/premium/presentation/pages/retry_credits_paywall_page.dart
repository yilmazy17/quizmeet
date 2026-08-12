import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../../../shared/widgets/app_legal_notice.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../bloc/premium_bloc.dart';
import '../bloc/premium_event.dart';
import '../bloc/premium_state.dart';
import '../widgets/paywall_gradient_icon.dart';
import '../widgets/plan_option_card.dart';

/// Screen 5 — one-time, non-subscription "buy N retry credits" paywall.
/// Reachable from screen 3's "buy a one-time retry instead" link (with
/// [targetId] set to the locked pair the user actually wants to retry),
/// and directly from Profile ([targetId] null there).
///
/// When [targetId] is set, purchasing immediately spends one of the
/// just-bought credits on it too (`PremiumRetryCreditPurchaseRequested`) —
/// the rest of the pack, if more than one, stays banked in
/// `extraRetryCredits` for later. When it's null, the purchase just banks
/// the whole pack with nothing spent yet.
class RetryCreditsPaywallPage extends StatelessWidget {
  const RetryCreditsPaywallPage({super.key, this.targetId});

  final String? targetId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PremiumBloc>()..add(const PremiumStarted()),
      child: _RetryCreditsView(targetId: targetId),
    );
  }
}

class _RetryCreditsView extends StatefulWidget {
  const _RetryCreditsView({required this.targetId});

  final String? targetId;

  @override
  State<_RetryCreditsView> createState() => _RetryCreditsViewState();
}

class _RetryCreditsViewState extends State<_RetryCreditsView> {
  int _selectedIndex = 0;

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
            final plans = [...state.retryCreditPlans]
              ..sort((a, b) => a.quantity.compareTo(b.quantity));
            final defaultIndex = plans.length >= 3 ? 1 : 0;
            final selectedIndex = _selectedIndex.clamp(
              0,
              plans.isEmpty ? 0 : plans.length - 1,
            );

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
                          const PaywallGradientIcon(icon: Icons.replay),
                          const SizedBox(height: 12),
                          Text(
                            l10n.retryCreditsPaywallTitle,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.retryCreditsPaywallSubtitle,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: brand.muted),
                          ),
                          const SizedBox(height: 14),
                          if (plans.isEmpty)
                            Text(
                              l10n.paywallUnavailableMessage,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: brand.muted),
                            )
                          else
                            for (var i = 0; i < plans.length; i++) ...[
                              if (i > 0) const SizedBox(height: 9),
                              PlanOptionCard(
                                title: l10n.retryCreditsPlanTitle(
                                  plans[i].quantity,
                                ),
                                subtitle: i == defaultIndex
                                    ? l10n.quizCreditsMostPopular
                                    : null,
                                plan: plans[i],
                                highlighted: i == selectedIndex,
                                onTap: () => setState(() => _selectedIndex = i),
                              ),
                            ],
                        ],
                      ),
                    ),
                  ),
                  if (plans.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    AppPrimaryButton(
                      label: l10n.purchaseAction,
                      isLoading: state.isPurchasing,
                      onPressed: () {
                        final plan = plans[selectedIndex];
                        final target = widget.targetId;
                        context.read<PremiumBloc>().add(
                          target == null
                              ? PremiumPurchaseRequested(plan)
                              : PremiumRetryCreditPurchaseRequested(
                                  plan: plan,
                                  targetId: target,
                                ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.quizCreditsOneTimeNote,
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: brand.muted),
                    ),
                  ],
                  const SizedBox(height: 2),
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.symmetric(vertical: 3),
                    ),
                    onPressed: state.isPurchasing
                        ? null
                        : () => context.read<PremiumBloc>().add(
                            const PremiumRestoreRequested(),
                          ),
                    child: Text(l10n.restorePurchasesAction),
                  ),
                  const AppLegalNotice(linksOnly: true),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
