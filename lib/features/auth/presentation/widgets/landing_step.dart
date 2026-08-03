import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/app_secondary_button.dart';
import '../../../../shared/widgets/quizmeet_logo.dart';
import '../bloc/auth_flow_bloc.dart';
import '../bloc/auth_flow_event.dart';

class LandingStep extends StatelessWidget {
  const LandingStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;

    return Column(
      children: [
        const Spacer(flex: 3),
        const QuizmeetLogo(),
        const SizedBox(height: 8),
        Text(
          l10n.appTagline,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: brand.muted),
        ),
        const Spacer(flex: 4),
        AppPrimaryButton(
          label: l10n.landingCreateAccountAction,
          onPressed: () => context.read<AuthFlowBloc>().add(
            const AuthFlowCreateAccountTapped(),
          ),
        ),
        const SizedBox(height: 10),
        AppSecondaryButton(
          label: l10n.landingSignInAction,
          onPressed: () =>
              context.read<AuthFlowBloc>().add(const AuthFlowSignInTapped()),
        ),
        const SizedBox(height: 14),
        const _LegalNotice(),
        const SizedBox(height: 8),
        const _AppVersionLabel(),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _AppVersionLabel extends StatefulWidget {
  const _AppVersionLabel();

  @override
  State<_AppVersionLabel> createState() => _AppVersionLabelState();
}

class _AppVersionLabelState extends State<_AppVersionLabel> {
  late final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    return FutureBuilder<PackageInfo>(
      future: _packageInfo,
      builder: (context, snapshot) {
        final info = snapshot.data;
        if (info == null) return const SizedBox.shrink();
        return Text(
          'v${info.version} (${info.buildNumber})',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: brand.muted.withValues(alpha: 0.55),
          ),
        );
      },
    );
  }
}

class _LegalNotice extends StatefulWidget {
  const _LegalNotice();

  @override
  State<_LegalNotice> createState() => _LegalNoticeState();
}

class _LegalNoticeState extends State<_LegalNotice> {
  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () => _openLegalPage(isTerms: true);
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () => _openLegalPage(isTerms: false);
  }

  Future<void> _openLegalPage({required bool isTerms}) async {
    final isTurkish = Localizations.localeOf(context).languageCode == 'tr';
    final language = isTurkish ? 'tr' : 'en';
    final page = isTerms ? 'terms-of-use' : 'privacy-policy';
    await launchUrl(
      Uri.parse('https://yigitemreyilmaz.com/triviameet/$page-$language'),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final baseStyle = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: brand.muted);
    final linkStyle = baseStyle?.copyWith(
      color: Theme.of(context).colorScheme.primary,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
      decorationColor: Theme.of(context).colorScheme.primary,
    );

    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          TextSpan(text: l10n.authLegalPrefix),
          TextSpan(
            text: l10n.authTermsOfUseLabel,
            style: linkStyle,
            recognizer: _termsRecognizer,
          ),
          TextSpan(text: l10n.authLegalBetween),
          TextSpan(
            text: l10n.authPrivacyPolicyLabel,
            style: linkStyle,
            recognizer: _privacyRecognizer,
          ),
          TextSpan(text: l10n.authLegalSuffix),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
