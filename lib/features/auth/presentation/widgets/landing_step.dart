import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_legal_notice.dart';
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
        const AppLegalNotice(),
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
