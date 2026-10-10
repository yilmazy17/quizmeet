import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/quizmeet_colors.dart';
import '../../l10n/generated/app_localizations.dart';

class AppLegalNotice extends StatefulWidget {
  const AppLegalNotice({super.key, this.linksOnly = false});

  final bool linksOnly;

  @override
  State<AppLegalNotice> createState() => _AppLegalNoticeState();
}

class _AppLegalNoticeState extends State<AppLegalNotice> {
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
    final language = Localizations.localeOf(context).languageCode == 'tr'
        ? 'tr'
        : 'en';
    final page = isTerms ? 'terms-of-use' : 'privacy-policy';
    await launchUrl(
      Uri.parse('https://www.triviameet.com/website/$page-$language'),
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
    if (widget.linksOnly) {
      final style = TextButton.styleFrom(
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        minimumSize: const Size(0, 34),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        children: [
          TextButton(
            style: style,
            onPressed: () => _openLegalPage(isTerms: false),
            child: const Text('Privacy Policy'),
          ),
          TextButton(
            style: style,
            onPressed: () => _openLegalPage(isTerms: true),
            child: const Text('Terms'),
          ),
        ],
      );
    }
    final baseStyle = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: context.quizmeetColors.muted);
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
