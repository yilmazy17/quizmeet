import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/router/fade_page_route.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/app_secondary_button.dart';
import '../../../../shared/widgets/feedback_modal.dart';
import '../../../../shared/widgets/premium_app_bar.dart';
import '../../../../shared/widgets/premium_status_builder.dart';
import '../../../../shared/domain/user_photo.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/presentation/cubit/link_accounts_cubit.dart';
import '../../../auth/presentation/cubit/link_accounts_state.dart';
import '../../../location/presentation/pages/location_picker_page.dart';
import '../../../onboarding/domain/entities/extended_info_options.dart';
import '../../../onboarding/domain/entities/gender.dart';
import '../../../onboarding/presentation/extended_info_labels.dart';
import '../../../premium/domain/entities/premium_status.dart';
import '../../../premium/domain/repositories/premium_repository.dart';
import '../../../premium/presentation/pages/daily_limit_paywall_page.dart';
import '../../../premium/presentation/pages/quiz_credits_paywall_page.dart';
import '../../../premium/presentation/pages/retry_credits_paywall_page.dart';
import '../../../premium/presentation/widgets/paywall_sheet.dart';
import '../../../../settings_cubit.dart';
import '../../domain/entities/profile.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<ProfileBloc>()..add(const ProfileStarted()),
        ),
        BlocProvider(create: (_) => sl<LinkAccountsCubit>()),
      ],
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PremiumStatusBuilder(
      builder: (context, isPremium) => Scaffold(
        appBar: PremiumAppBar(
          title: l10n.profileTabLabel,
          isPremium: isPremium,
        ),
        body: SafeArea(
          child: BlocConsumer<ProfileBloc, ProfileState>(
            listenWhen: (previous, current) =>
                current.actionFailure != null &&
                current.actionFailure != previous.actionFailure,
            listener: (context, state) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(l10n.genericErrorTitle)));
            },
            builder: (context, state) {
              if (state.isLoading && state.profile == null) {
                return const AppLoadingIndicator();
              }
              if (state.failure != null && state.profile == null) {
                return Center(
                  child: AppPrimaryButton(
                    label: l10n.retryAction,
                    onPressed: () =>
                        context.read<ProfileBloc>().add(const ProfileStarted()),
                  ),
                );
              }
              final profile = state.profile;
              if (profile == null) return const SizedBox.shrink();

              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _ProfileHeader(
                    profile: profile,
                    onTap: () => Navigator.of(context).push(
                      FadePageRoute(
                        builder: (_) => BlocProvider.value(
                          value: context.read<ProfileBloc>(),
                          child: const _ProfileEditPage(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppSecondaryButton(
                    label: l10n.profileSendFeedbackAction,
                    leading: const Icon(Icons.feedback_outlined, size: 20),
                    onPressed: () => _showFeedback(context),
                  ),
                  const SizedBox(height: 28),
                  const _PremiumSection(),
                  const SizedBox(height: 28),
                  const _AccountConnectionsSection(),
                  const SizedBox(height: 28),
                  _SectionLabel(l10n.profileThemeLabel),
                  const SizedBox(height: 8),
                  const _ThemeModeChips(),
                  const SizedBox(height: 16),
                  _SectionLabel(l10n.profileLanguageLabel),
                  const SizedBox(height: 8),
                  const _LanguageChips(),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 16),
                  _SignOutButton(isSigningOut: state.isSigningOut),
                  const SizedBox(height: 12),
                  _DeleteAccountButton(
                    isDeletingAccount: state.isDeletingAccount,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _showFeedback(BuildContext context) async {
    final submitted = await FeedbackModal.show(context);
    if (submitted == true && context.mounted) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.feedbackSuccessMessage)));
    }
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile, required this.onTap});

  final Profile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    final primary = Theme.of(context).colorScheme.primary;
    final mainPhoto = profile.photos.isEmpty ? null : profile.photos.first;
    final photoUrl = mainPhoto?.url;

    return Semantics(
      button: true,
      label: AppLocalizations.of(context).profileEditAction,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(80),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 116,
                    height: 116,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: primary, width: 2.5),
                    ),
                    child: ClipOval(
                      child: photoUrl == null
                          ? ColoredBox(
                              color: brand.elevatedSurface,
                              child: Icon(
                                Icons.person_outline,
                                size: 52,
                                color: brand.muted,
                              ),
                            )
                          : Image.network(
                              photoUrl,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                              errorBuilder: (context, error, stackTrace) =>
                                  ColoredBox(
                                    color: brand.elevatedSurface,
                                    child: Icon(
                                      Icons.person_outline,
                                      size: 52,
                                      color: brand.muted,
                                    ),
                                  ),
                            ),
                    ),
                  ),
                  Positioned(
                    right: -2,
                    bottom: 3,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: primary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          width: 3,
                        ),
                      ),
                      child: Icon(
                        Icons.edit_outlined,
                        size: 17,
                        color: brand.onGradient,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                profile.name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 2),
              Text(
                AppLocalizations.of(context).profileEditAction,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: brand.muted),
              ),
              const SizedBox(height: 8),
              _PhotoModerationNotice(photos: profile.photos),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileEditPage extends StatelessWidget {
  const _ProfileEditPage();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileEditPageTitle)),
      body: SafeArea(
        child: BlocConsumer<ProfileBloc, ProfileState>(
          listenWhen: (previous, current) =>
              current.actionFailure != null &&
              current.actionFailure != previous.actionFailure,
          listener: (context, _) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.genericErrorTitle)));
          },
          builder: (context, state) {
            final profile = state.profile;
            if (profile == null) return const AppLoadingIndicator();
            return _ProfileEditFields(profile: profile, state: state);
          },
        ),
      ),
    );
  }
}

class _ProfileEditFields extends StatelessWidget {
  const _ProfileEditFields({required this.profile, required this.state});

  final Profile profile;
  final ProfileState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _SectionLabel(l10n.fullNameLabel),
        _ReadOnlyTextRow(value: profile.name),
        const SizedBox(height: 16),
        _PhotoGrid(
          photos: profile.photos,
          uploadingSlots: state.uploadingSlots,
        ),
        const SizedBox(height: 10),
        _PhotoModerationNotice(photos: profile.photos),
        const SizedBox(height: 24),
        _SectionLabel(l10n.birthdayLabel),
        _BirthdayRow(birthday: profile.birthday),
        const SizedBox(height: 16),
        _SectionLabel(l10n.genderLabel),
        const SizedBox(height: 8),
        _GenderChips(gender: profile.gender),
        const SizedBox(height: 28),
        Text(
          l10n.profileAboutSectionTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        _SectionLabel(l10n.jobLabel),
        _EditableTextRow(
          value: profile.extendedInfo.job,
          placeholder: l10n.jobPlaceholder,
          onEdit: () => _editProfileText(
            context,
            title: l10n.jobLabel,
            initialValue: profile.extendedInfo.job,
            hintText: l10n.jobPlaceholder,
            onSave: (value) => context.read<ProfileBloc>().add(
              ProfileExtendedInfoChanged(job: value),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _SectionLabel(l10n.schoolLabel),
        _EditableTextRow(
          value: profile.extendedInfo.school,
          placeholder: l10n.schoolPlaceholder,
          onEdit: () => _editProfileText(
            context,
            title: l10n.schoolLabel,
            initialValue: profile.extendedInfo.school,
            hintText: l10n.schoolPlaceholder,
            onSave: (value) => context.read<ProfileBloc>().add(
              ProfileExtendedInfoChanged(school: value),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _SectionLabel(l10n.heightLabel),
        _EditableTextRow(
          value: profile.extendedInfo.height?.toString() ?? '',
          placeholder: l10n.heightPlaceholder,
          onEdit: () => _editProfileText(
            context,
            title: l10n.heightLabel,
            initialValue: profile.extendedInfo.height?.toString() ?? '',
            hintText: l10n.heightPlaceholder,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onSave: (value) => context.read<ProfileBloc>().add(
              ProfileExtendedInfoChanged(height: int.tryParse(value)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _SectionLabel(l10n.relationshipGoalLabel),
        const SizedBox(height: 8),
        _RelationshipGoalChips(selected: profile.extendedInfo.relationshipGoal),
        const SizedBox(height: 16),
        _SectionLabel(l10n.smokingLabel),
        const SizedBox(height: 8),
        _SmokingChips(selected: profile.extendedInfo.smoking),
        const SizedBox(height: 16),
        _SectionLabel(l10n.drinkingLabel),
        const SizedBox(height: 8),
        _DrinkingChips(selected: profile.extendedInfo.drinking),
        const SizedBox(height: 16),
        _SectionLabel(l10n.religionLabel),
        _EditableTextRow(
          value: profile.extendedInfo.religion,
          placeholder: l10n.religionPlaceholder,
          onEdit: () => _editProfileText(
            context,
            title: l10n.religionLabel,
            initialValue: profile.extendedInfo.religion,
            hintText: l10n.religionPlaceholder,
            onSave: (value) => context.read<ProfileBloc>().add(
              ProfileExtendedInfoChanged(religion: value),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _SectionLabel(l10n.zodiacSignLabel),
        const SizedBox(height: 8),
        _ZodiacChips(selected: profile.extendedInfo.zodiacSign),
        const SizedBox(height: 28),
        Text(
          l10n.profileLocationLabel,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        _LocationRow(displayName: profile.locationDisplayName),
      ],
    );
  }
}

Future<void> _editProfileText(
  BuildContext context, {
  required String title,
  required String initialValue,
  required ValueChanged<String> onSave,
  String? hintText,
  TextInputType? keyboardType,
  List<TextInputFormatter>? inputFormatters,
}) async {
  final result = await showDialog<String>(
    context: context,
    builder: (_) => _EditTextDialog(
      title: title,
      initialValue: initialValue,
      hintText: hintText,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
    ),
  );
  if (result != null) onSave(result.trim());
}

/// Owns and disposes its own [TextEditingController] via the [State]
/// lifecycle instead of the caller disposing one manually right after
/// `showDialog` returns — that pattern raced the dialog's pop *animation*
/// (still mounted and listening to the controller for a few more frames
/// after the awaited `Future` completes) and crashed with "A
/// TextEditingController was used after being disposed."
class _EditTextDialog extends StatefulWidget {
  const _EditTextDialog({
    required this.title,
    required this.initialValue,
    this.hintText,
    this.keyboardType,
    this.inputFormatters,
  });

  final String title;
  final String initialValue;
  final String? hintText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  @override
  State<_EditTextDialog> createState() => _EditTextDialogState();
}

class _EditTextDialogState extends State<_EditTextDialog> {
  late final _controller = TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: widget.keyboardType,
        inputFormatters: widget.inputFormatters,
        decoration: InputDecoration(hintText: widget.hintText),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.noAction),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(l10n.saveAction),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: brand.muted),
      ),
    );
  }
}

/// Plain display, no edit affordance — used for fields the user can't
/// change themselves (currently just the full name).
class _ReadOnlyTextRow extends StatelessWidget {
  const _ReadOnlyTextRow({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    final isEmpty = value.trim().isEmpty;
    return InputDecorator(
      decoration: const InputDecoration(),
      child: Text(
        isEmpty ? '—' : value,
        style: TextStyle(color: isEmpty ? brand.muted : null),
      ),
    );
  }
}

class _EditableTextRow extends StatelessWidget {
  const _EditableTextRow({
    required this.value,
    required this.onEdit,
    this.placeholder,
  });

  final String value;
  final String? placeholder;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    final isEmpty = value.trim().isEmpty;
    return InkWell(
      borderRadius: AppRadii.input,
      onTap: onEdit,
      child: InputDecorator(
        decoration: const InputDecoration(),
        child: Row(
          children: [
            Expanded(
              child: Text(
                isEmpty ? (placeholder ?? '—') : value,
                style: TextStyle(color: isEmpty ? brand.muted : null),
              ),
            ),
            Icon(Icons.edit_outlined, size: 18, color: brand.muted),
          ],
        ),
      ),
    );
  }
}

class _BirthdayRow extends StatelessWidget {
  const _BirthdayRow({required this.birthday});
  final DateTime? birthday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    return InkWell(
      borderRadius: AppRadii.input,
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: birthday ?? DateTime(now.year - 20),
          firstDate: DateTime(now.year - 100),
          lastDate: DateTime(now.year - 18, now.month, now.day),
        );
        if (picked != null && context.mounted) {
          context.read<ProfileBloc>().add(ProfileBirthdayChanged(picked));
        }
      },
      child: InputDecorator(
        decoration: const InputDecoration(),
        child: Row(
          children: [
            Expanded(
              child: Text(
                birthday == null
                    ? l10n.birthdayPlaceholder
                    : '${birthday!.day.toString().padLeft(2, '0')} / '
                          '${birthday!.month.toString().padLeft(2, '0')} / '
                          '${birthday!.year}',
                style: TextStyle(color: birthday == null ? brand.muted : null),
              ),
            ),
            Icon(Icons.edit_outlined, size: 18, color: brand.muted),
          ],
        ),
      ),
    );
  }
}

class _ThemeModeChips extends StatelessWidget {
  const _ThemeModeChips();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeMode = context.watch<SettingsCubit>().state.themeMode;
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: [
        AppChip(
          label: l10n.profileThemeSystem,
          selected: themeMode == ThemeMode.system,
          onTap: () =>
              context.read<SettingsCubit>().setThemeMode(ThemeMode.system),
        ),
        AppChip(
          label: l10n.profileThemeLight,
          selected: themeMode == ThemeMode.light,
          onTap: () =>
              context.read<SettingsCubit>().setThemeMode(ThemeMode.light),
        ),
        AppChip(
          label: l10n.profileThemeDark,
          selected: themeMode == ThemeMode.dark,
          onTap: () =>
              context.read<SettingsCubit>().setThemeMode(ThemeMode.dark),
        ),
      ],
    );
  }
}

class _LanguageChips extends StatelessWidget {
  const _LanguageChips();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = context.watch<SettingsCubit>().state.locale;
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: [
        AppChip(
          label: l10n.profileLanguageSystem,
          selected: locale == null,
          onTap: () => context.read<SettingsCubit>().setLocale(null),
        ),
        AppChip(
          label: l10n.profileLanguageEnglish,
          selected: locale?.languageCode == 'en',
          onTap: () =>
              context.read<SettingsCubit>().setLocale(const Locale('en')),
        ),
        AppChip(
          label: l10n.profileLanguageTurkish,
          selected: locale?.languageCode == 'tr',
          onTap: () =>
              context.read<SettingsCubit>().setLocale(const Locale('tr')),
        ),
      ],
    );
  }
}

class _GenderChips extends StatelessWidget {
  const _GenderChips({required this.gender});
  final Gender? gender;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: [
        AppChip(
          label: l10n.genderMale,
          selected: gender == Gender.male,
          onTap: () => context.read<ProfileBloc>().add(
            const ProfileGenderChanged(Gender.male),
          ),
        ),
        AppChip(
          label: l10n.genderFemale,
          selected: gender == Gender.female,
          onTap: () => context.read<ProfileBloc>().add(
            const ProfileGenderChanged(Gender.female),
          ),
        ),
        AppChip(
          label: l10n.genderUnspecified,
          selected: gender == Gender.unspecified,
          onTap: () => context.read<ProfileBloc>().add(
            const ProfileGenderChanged(Gender.unspecified),
          ),
        ),
      ],
    );
  }
}

class _RelationshipGoalChips extends StatelessWidget {
  const _RelationshipGoalChips({required this.selected});
  final RelationshipGoal? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: RelationshipGoal.values.map((goal) {
        return AppChip(
          label: relationshipGoalLabel(l10n, goal),
          selected: selected == goal,
          onTap: () => context.read<ProfileBloc>().add(
            ProfileExtendedInfoChanged(relationshipGoal: goal),
          ),
        );
      }).toList(),
    );
  }
}

class _SmokingChips extends StatelessWidget {
  const _SmokingChips({required this.selected});
  final SmokingStatus? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: SmokingStatus.values.map((status) {
        return AppChip(
          label: smokingLabel(l10n, status),
          selected: selected == status,
          onTap: () => context.read<ProfileBloc>().add(
            ProfileExtendedInfoChanged(smoking: status),
          ),
        );
      }).toList(),
    );
  }
}

class _DrinkingChips extends StatelessWidget {
  const _DrinkingChips({required this.selected});
  final DrinkingStatus? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: DrinkingStatus.values.map((status) {
        return AppChip(
          label: drinkingLabel(l10n, status),
          selected: selected == status,
          onTap: () => context.read<ProfileBloc>().add(
            ProfileExtendedInfoChanged(drinking: status),
          ),
        );
      }).toList(),
    );
  }
}

class _ZodiacChips extends StatelessWidget {
  const _ZodiacChips({required this.selected});
  final ZodiacSign? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: ZodiacSign.values.map((sign) {
        return AppChip(
          label: zodiacSignLabel(l10n, sign),
          selected: selected == sign,
          onTap: () => context.read<ProfileBloc>().add(
            ProfileExtendedInfoChanged(zodiacSign: sign),
          ),
        );
      }).toList(),
    );
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({required this.displayName});
  final String? displayName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final bloc = context.read<ProfileBloc>();
    return Row(
      children: [
        Icon(Icons.location_on_outlined, size: 20, color: brand.muted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            (displayName == null || displayName!.isEmpty)
                ? l10n.profileNoLocationSet
                : displayName!,
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).push(
            FadePageRoute(
              builder: (_) => LocationPickerPage(
                onSaved: () => bloc.add(const ProfileStarted()),
              ),
            ),
          ),
          child: Text(l10n.profileChangeLocationAction),
        ),
      ],
    );
  }
}

class _AccountConnectionsSection extends StatelessWidget {
  const _AccountConnectionsSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;

    return BlocConsumer<LinkAccountsCubit, LinkAccountsState>(
      listenWhen: (previous, current) =>
          current.notice != null && current.notice != previous.notice,
      listener: (context, state) {
        final notice = state.notice;
        final message =
            notice is BusinessRuleFailure &&
                notice.code == 'cannot-unlink-last-provider'
            ? l10n.cannotUnlinkLastProviderMessage
            : l10n.genericErrorTitle;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      },
      builder: (context, state) {
        final googleLinked = state.linkedProviders.contains(
          AuthProviderType.google,
        );
        final appleLinked = state.linkedProviders.contains(
          AuthProviderType.apple,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionLabel(l10n.profileConnectedAccountsTitle),
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  SwitchListTile.adaptive(
                    secondary: const Icon(Icons.g_mobiledata, size: 30),
                    title: Text(l10n.profileGoogleAccountLabel),
                    subtitle: Text(
                      googleLinked
                          ? l10n.profileAccountLinkedStatus
                          : l10n.profileAccountNotLinkedStatus,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: brand.muted),
                    ),
                    value: googleLinked,
                    onChanged: state.isLinkingGoogle
                        ? null
                        : (enabled) {
                            final cubit = context.read<LinkAccountsCubit>();
                            enabled ? cubit.linkGoogle() : cubit.unlinkGoogle();
                          },
                  ),
                  if (defaultTargetPlatform == TargetPlatform.iOS) ...[
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    SwitchListTile.adaptive(
                      secondary: const Icon(Icons.apple),
                      title: Text(l10n.profileAppleAccountLabel),
                      subtitle: Text(
                        appleLinked
                            ? l10n.profileAccountLinkedStatus
                            : l10n.profileAccountNotLinkedStatus,
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: brand.muted),
                      ),
                      value: appleLinked,
                      onChanged: state.isLinkingApple
                          ? null
                          : (enabled) {
                              final cubit = context.read<LinkAccountsCubit>();
                              enabled ? cubit.linkApple() : cubit.unlinkApple();
                            },
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Standalone entry points into the subscription and one-time
/// retry-/quiz-credits paywalls (screens 6, 5, and 4 respectively),
/// reachable from Profile regardless of whether the user has actually hit
/// a limit — the contextual triggers (blurred photo, daily cap, failed
/// quiz) are the other ways into the same paywalls. Ordered retry credits
/// above the main subscribe row, quiz credits below it, per the design.
class _PremiumSection extends StatefulWidget {
  const _PremiumSection();

  @override
  State<_PremiumSection> createState() => _PremiumSectionState();
}

class _PremiumSectionState extends State<_PremiumSection> {
  PremiumStatus? _status;
  StreamSubscription<PremiumStatus>? _subscription;

  @override
  void initState() {
    super.initState();
    // Live Firestore listener instead of a one-shot fetch — reacts the
    // moment `isPremium`/the credit fields change, whatever the source (the
    // `revenueCatWebhook` Cloud Function after a purchase/expiration, or a
    // manual Firestore edit), so no post-purchase poll or manual refresh is
    // needed after closing a paywall.
    _subscription = sl<PremiumRepository>().watchStatus().listen((status) {
      if (mounted) setState(() => _status = status);
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _openRetryCredits(BuildContext context) async {
    await showPaywallSheet<bool>(
      context,
      (_) => const RetryCreditsPaywallPage(),
    );
  }

  Future<void> _openSubscribe(BuildContext context) async {
    await showPaywallSheet<bool>(
      context,
      (_) => const DailyLimitPaywallPage(standalone: true),
    );
  }

  Future<void> _openQuizCredits(BuildContext context) async {
    await showPaywallSheet<bool>(
      context,
      (_) => const QuizCreditsPaywallPage(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = _status;
    final isPremium = status?.isPremium == true;
    final retryCredits = status?.extraRetryCredits ?? 0;
    final quizCredits = status?.extraQuizCredits ?? 0;
    final brightness = Theme.of(context).brightness;
    final gold = _PremiumAccent.gold(brightness);
    final green = _PremiumAccent.green(brightness);
    final purple = _PremiumAccent.purple(brightness);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel(l10n.profilePremiumSectionTitle),
        _PremiumRow(
          svgIconPath: 'assets/paywall/icon_crown.svg',
          accent: gold,
          featured: !isPremium,
          title: isPremium
              ? l10n.profilePremiumActiveLabel
              : l10n.premiumPaywallTitle,
          subtitle: isPremium ? null : l10n.profilePremiumRowSubtitle,
          trailing: isPremium
              ? Icon(Icons.check_circle_outline, color: gold.iconColor)
              : null,
          onTap: isPremium ? null : () => _openSubscribe(context),
        ),
        const SizedBox(height: 10),
        _PremiumRow(
          svgIconPath: 'assets/paywall/icon_retry.svg',
          accent: green,
          title: l10n.retryCreditsPaywallTitle,
          badgeText: retryCredits > 0
              ? l10n.profileRetryCreditsBalance(retryCredits)
              : null,
          onTap: () => _openRetryCredits(context),
        ),
        const SizedBox(height: 10),
        _PremiumRow(
          svgIconPath: 'assets/paywall/icon_bolt.svg',
          accent: purple,
          title: l10n.quizCreditsPaywallTitle,
          badgeText: quizCredits > 0
              ? l10n.profileQuizCreditsBalance(quizCredits)
              : null,
          onTap: () => _openQuizCredits(context),
        ),
      ],
    );
  }
}

/// Icon-circle/badge tint for one [_PremiumRow] — hardcoded rather than
/// pulled from [QuizmeetColors] since gold/green/purple-per-card is specific
/// to this section's design, not a reusable brand role. Dark variants just
/// invert the light pair's lightness (muted-dark background, lighter
/// saturated icon) rather than reusing the light hex values as-is, which
/// would look washed out on a dark canvas.
class _PremiumAccent {
  const _PremiumAccent({required this.iconBackground, required this.iconColor});

  final Color iconBackground;
  final Color iconColor;

  static _PremiumAccent gold(Brightness brightness) =>
      brightness == Brightness.dark
      ? const _PremiumAccent(
          iconBackground: Color(0xFF4A3416),
          iconColor: Color(0xFFF2C878),
        )
      : const _PremiumAccent(
          iconBackground: Color(0xFFF5D9A0),
          iconColor: Color(0xFF7A4E0C),
        );

  static _PremiumAccent green(Brightness brightness) =>
      brightness == Brightness.dark
      ? const _PremiumAccent(
          iconBackground: Color(0xFF12352C),
          iconColor: Color(0xFF6FD8B8),
        )
      : const _PremiumAccent(
          iconBackground: Color(0xFFCBEEE0),
          iconColor: Color(0xFF0F6E56),
        );

  static _PremiumAccent purple(Brightness brightness) =>
      brightness == Brightness.dark
      ? const _PremiumAccent(
          iconBackground: Color(0xFF2E2A4D),
          iconColor: Color(0xFFB6A8F0),
        )
      : const _PremiumAccent(
          iconBackground: Color(0xFFE4D9F7),
          iconColor: Color(0xFF534AB7),
        );
}

/// A single Premium-section card: icon circle, title, optional subtitle (the
/// subscribe row) or optional pill badge (the credit-balance rows), and a
/// trailing chevron/check. [featured] draws the 2px accent-colored border
/// used for the subscribe row in the design.
class _PremiumRow extends StatelessWidget {
  const _PremiumRow({
    required this.svgIconPath,
    required this.accent,
    required this.title,
    this.subtitle,
    this.badgeText,
    this.featured = false,
    this.trailing,
    this.onTap,
  });

  final String svgIconPath;
  final _PremiumAccent accent;
  final String title;
  final String? subtitle;
  final String? badgeText;
  final bool featured;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    final textTheme = Theme.of(context).textTheme;
    final background = featured
        ? Color.alphaBlend(
            accent.iconColor.withValues(alpha: 0.08),
            brand.tintedSurface,
          )
        : brand.tintedSurface;

    return Material(
      color: background,
      borderRadius: AppRadii.listRow,
      child: InkWell(
        borderRadius: AppRadii.listRow,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: AppRadii.listRow,
            border: Border.all(
              color: featured ? accent.iconColor : brand.border,
              width: featured ? 2 : 0.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.iconBackground,
                  shape: BoxShape.circle,
                ),
                child: SvgPicture.asset(
                  svgIconPath,
                  width: 19,
                  colorFilter: ColorFilter.mode(
                    accent.iconColor,
                    BlendMode.srcIn,
                  ),
                ),
                // child: Icon(icon, size: 19, color: accent.iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          subtitle!,
                          style: textTheme.bodySmall?.copyWith(
                            color: brand.muted,
                          ),
                        ),
                      ),
                    if (badgeText != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: accent.iconBackground,
                            borderRadius: AppRadii.pill,
                          ),
                          child: Text(
                            badgeText!,
                            style: textTheme.labelSmall?.copyWith(
                              color: accent.iconColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing ??
                  Icon(
                    Icons.chevron_right,
                    color: featured ? accent.iconColor : brand.muted,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignOutButton extends StatelessWidget {
  const _SignOutButton({required this.isSigningOut});
  final bool isSigningOut;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppSecondaryButton(
      label: l10n.profileSignOutAction,
      isLoading: isSigningOut,
      onPressed: isSigningOut
          ? null
          : () async {
              final bloc = context.read<ProfileBloc>();
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: Text(l10n.profileSignOutConfirmTitle),
                  content: Text(l10n.profileSignOutConfirmBody),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      child: Text(l10n.noAction),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                      child: Text(l10n.profileSignOutAction),
                    ),
                  ],
                ),
              );
              if (confirmed == true) bloc.add(const ProfileSignOutRequested());
            },
    );
  }
}

class _DeleteAccountButton extends StatelessWidget {
  const _DeleteAccountButton({required this.isDeletingAccount});
  final bool isDeletingAccount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final destructive = Theme.of(context).colorScheme.error;

    if (isDeletingAccount) {
      return const Center(
        child: SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(strokeWidth: 2.2),
        ),
      );
    }

    return TextButton(
      onPressed: () async {
        final bloc = context.read<ProfileBloc>();
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.profileDeleteAccountConfirmTitle),
            content: Text(l10n.profileDeleteAccountConfirmBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(l10n.noAction),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(
                  l10n.profileDeleteAccountAction,
                  style: TextStyle(color: destructive),
                ),
              ),
            ],
          ),
        );
        if (confirmed == true) bloc.add(const ProfileDeleteAccountRequested());
      },
      style: TextButton.styleFrom(
        foregroundColor: destructive,
        minimumSize: const Size.fromHeight(44),
      ),
      child: Text(l10n.profileDeleteAccountAction),
    );
  }
}

class _PhotoGrid extends StatefulWidget {
  const _PhotoGrid({required this.photos, required this.uploadingSlots});

  final List<UserPhoto?> photos;
  final Set<int> uploadingSlots;

  @override
  State<_PhotoGrid> createState() => _PhotoGridState();
}

// Keeps this subtree's Elements alive even when scrolled out of the
// ListView's viewport — without this, Profile's photo grid gets torn down
// and rebuilt on scroll-away-then-back like any off-screen Sliver child,
// which briefly blanks each `Image.network` before its (cached) bytes
// repaint. Same fix already applied to the candidate photo gallery's
// `PageView` earlier this session (see `AutomaticKeepAliveClientMixin` on
// `_KeepAlivePage` in candidate_profile_preview_page.dart).
class _PhotoGridState extends State<_PhotoGrid>
    with AutomaticKeepAliveClientMixin<_PhotoGrid> {
  @override
  bool get wantKeepAlive => true;

  Future<void> _pick(BuildContext context, int slotIndex) async {
    final bloc = context.read<ProfileBloc>();
    final photos = bloc.state.profile?.photos;
    if (photos == null) return;

    if (photos[slotIndex] != null) {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (picked == null || !context.mounted) return;
      bloc.add(
        ProfilePhotoPicked(slotIndex: slotIndex, file: File(picked.path)),
      );
      return;
    }

    final emptySlots = [
      for (var index = 0; index < photos.length; index++)
        if (photos[index] == null) index,
    ];
    final picked = await ImagePicker().pickMultiImage(
      imageQuality: 85,
      limit: emptySlots.length,
    );
    if (picked.isEmpty || !context.mounted) return;

    for (
      var index = 0;
      index < picked.length && index < emptySlots.length;
      index++
    ) {
      bloc.add(
        ProfilePhotoPicked(
          slotIndex: emptySlots[index],
          file: File(picked[index].path),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final photos = widget.photos;
    final uploadingSlots = widget.uploadingSlots;
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: AspectRatio(
                aspectRatio: 1,
                child: _PhotoSlot(
                  index: 0,
                  isMain: true,
                  photos: photos,
                  uploadingSlots: uploadingSlots,
                  onTap: _pick,
                ),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: _PhotoSlot(
                      index: 1,
                      photos: photos,
                      uploadingSlots: uploadingSlots,
                      onTap: _pick,
                    ),
                  ),
                  const SizedBox(height: 7),
                  AspectRatio(
                    aspectRatio: 1,
                    child: _PhotoSlot(
                      index: 2,
                      photos: photos,
                      uploadingSlots: uploadingSlots,
                      onTap: _pick,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: _PhotoSlot(
                  index: 3,
                  photos: photos,
                  uploadingSlots: uploadingSlots,
                  onTap: _pick,
                ),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: _PhotoSlot(
                  index: 4,
                  photos: photos,
                  uploadingSlots: uploadingSlots,
                  onTap: _pick,
                ),
              ),
            ),
            const SizedBox(width: 7),
            const Expanded(child: SizedBox.shrink()),
          ],
        ),
      ],
    );
  }
}

class _PhotoSlot extends StatelessWidget {
  const _PhotoSlot({
    required this.index,
    required this.photos,
    required this.uploadingSlots,
    required this.onTap,
    this.isMain = false,
  });

  final int index;
  final List<UserPhoto?> photos;
  final Set<int> uploadingSlots;
  final bool isMain;
  final Future<void> Function(BuildContext context, int slotIndex) onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final photo = index < photos.length ? photos[index] : null;
    final url = photo?.url;
    final filled = photo != null;
    final photoCount = photos.whereType<UserPhoto>().length;
    final isUploading = uploadingSlots.contains(index);

    return Material(
      color: filled ? null : brand.elevatedSurface,
      borderRadius: AppRadii.input,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isUploading ? null : () => onTap(context, index),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (filled)
              Image.network(url!, fit: BoxFit.cover, gaplessPlayback: true)
            else
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: brand.border, width: 1.5),
                  borderRadius: AppRadii.input,
                ),
                child: Icon(Icons.add, color: brand.muted),
              ),
            if (isMain && filled)
              Positioned(
                left: 4,
                bottom: 4,
                right: 4,
                child: Text(
                  l10n.mainPhotoLabel,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: brand.onGradient,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            if (photo?.status == UserPhotoStatus.pending && !isUploading)
              Positioned(left: 4, top: 4, child: const _PhotoPendingBadge()),
            if (filled && !isUploading && photoCount > kMinimumUserPhotoCount)
              Positioned(
                top: 4,
                right: 4,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => context.read<ProfileBloc>().add(
                    ProfilePhotoRemoved(index),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            if (isUploading)
              ColoredBox(
                color: Colors.black.withValues(alpha: 0.35),
                child: const Center(
                  child: RepaintBoundary(
                    child: ExcludeSemantics(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PhotoPendingBadge extends StatelessWidget {
  const _PhotoPendingBadge();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = l10n.photoStatusPending;

    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.orange.shade800,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.hourglass_top_rounded,
              size: 12,
              color: Colors.white,
            ),
            const SizedBox(width: 3),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoModerationNotice extends StatelessWidget {
  const _PhotoModerationNotice({required this.photos});

  final List<UserPhoto?> photos;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final records = photos.whereType<UserPhoto>().toList();
    final verifiedCount = records.where((photo) => photo.isVerified).length;
    final pendingCount = records
        .where((photo) => photo.status == UserPhotoStatus.pending)
        .length;
    final message = verifiedCount == 0
        ? l10n.profilePhotosPendingMessage
        : pendingCount > 0
        ? l10n.profilePhotosVisibleWithPendingMessage(
            verifiedCount,
            pendingCount,
          )
        : l10n.profilePhotosVisibleMessage(verifiedCount);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          verifiedCount == 0
              ? Icons.hourglass_top_rounded
              : Icons.verified_outlined,
          size: 16,
          color: verifiedCount == 0
              ? Theme.of(context).colorScheme.tertiary
              : Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: brand.muted),
          ),
        ),
      ],
    );
  }
}
