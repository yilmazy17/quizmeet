import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/router/fade_page_route.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/app_secondary_button.dart';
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
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProfileBloc>()..add(const ProfileStarted()),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTabLabel)),
      body: SafeArea(
        child: BlocConsumer<ProfileBloc, ProfileState>(
          listenWhen: (previous, current) => current.actionFailure != null && current.actionFailure != previous.actionFailure,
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
                  onPressed: () => context.read<ProfileBloc>().add(const ProfileStarted()),
                ),
              );
            }
            final profile = state.profile;
            if (profile == null) return const SizedBox.shrink();

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _PhotoGrid(photos: profile.photos, uploadingSlots: state.uploadingSlots),
                const SizedBox(height: 16),
                const _PremiumSection(),
                const SizedBox(height: 24),
                _SectionLabel(l10n.fullNameLabel),
                _EditableTextRow(
                  value: profile.name,
                  onEdit: () => _editText(
                    context,
                    title: l10n.fullNameLabel,
                    initialValue: profile.name,
                    onSave: (value) => context.read<ProfileBloc>().add(ProfileNameChanged(value)),
                  ),
                ),
                const SizedBox(height: 16),
                _SectionLabel(l10n.birthdayLabel),
                _BirthdayRow(birthday: profile.birthday),
                const SizedBox(height: 16),
                _SectionLabel(l10n.genderLabel),
                const SizedBox(height: 8),
                _GenderChips(gender: profile.gender),
                const SizedBox(height: 28),
                Text(l10n.profileAboutSectionTitle, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 16),
                _SectionLabel(l10n.jobLabel),
                _EditableTextRow(
                  value: profile.extendedInfo.job,
                  placeholder: l10n.jobPlaceholder,
                  onEdit: () => _editText(
                    context,
                    title: l10n.jobLabel,
                    initialValue: profile.extendedInfo.job,
                    hintText: l10n.jobPlaceholder,
                    onSave: (value) => context.read<ProfileBloc>().add(ProfileExtendedInfoChanged(job: value)),
                  ),
                ),
                const SizedBox(height: 16),
                _SectionLabel(l10n.schoolLabel),
                _EditableTextRow(
                  value: profile.extendedInfo.school,
                  placeholder: l10n.schoolPlaceholder,
                  onEdit: () => _editText(
                    context,
                    title: l10n.schoolLabel,
                    initialValue: profile.extendedInfo.school,
                    hintText: l10n.schoolPlaceholder,
                    onSave: (value) => context.read<ProfileBloc>().add(ProfileExtendedInfoChanged(school: value)),
                  ),
                ),
                const SizedBox(height: 16),
                _SectionLabel(l10n.heightLabel),
                _EditableTextRow(
                  value: profile.extendedInfo.height?.toString() ?? '',
                  placeholder: l10n.heightPlaceholder,
                  onEdit: () => _editText(
                    context,
                    title: l10n.heightLabel,
                    initialValue: profile.extendedInfo.height?.toString() ?? '',
                    hintText: l10n.heightPlaceholder,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onSave: (value) =>
                        context.read<ProfileBloc>().add(ProfileExtendedInfoChanged(height: int.tryParse(value))),
                  ),
                ),
                const SizedBox(height: 16),
                _SectionLabel(l10n.relationshipGoalLabel),
                const SizedBox(height: 8),
                _RelationshipGoalChips(selected: profile.extendedInfo.relationshipGoal),
                const SizedBox(height: 16),
                _SectionLabel(l10n.smokingDrinkingLabel),
                const SizedBox(height: 8),
                _SmokingDrinkingChips(selected: profile.extendedInfo.smokingDrinking),
                const SizedBox(height: 16),
                _SectionLabel(l10n.religionLabel),
                _EditableTextRow(
                  value: profile.extendedInfo.religion,
                  placeholder: l10n.religionPlaceholder,
                  onEdit: () => _editText(
                    context,
                    title: l10n.religionLabel,
                    initialValue: profile.extendedInfo.religion,
                    hintText: l10n.religionPlaceholder,
                    onSave: (value) => context.read<ProfileBloc>().add(ProfileExtendedInfoChanged(religion: value)),
                  ),
                ),
                const SizedBox(height: 16),
                _SectionLabel(l10n.zodiacSignLabel),
                const SizedBox(height: 8),
                _ZodiacChips(selected: profile.extendedInfo.zodiacSign),
                const SizedBox(height: 28),
                Text(l10n.profileLocationLabel, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                _LocationRow(displayName: profile.locationDisplayName),
                const SizedBox(height: 32),
                const Divider(),
                const SizedBox(height: 16),
                _SignOutButton(isSigningOut: state.isSigningOut),
                const SizedBox(height: 12),
                _DeleteAccountButton(isDeletingAccount: state.isDeletingAccount),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _editText(
    BuildContext context, {
    required String title,
    required String initialValue,
    required ValueChanged<String> onSave,
    String? hintText,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: initialValue);
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          decoration: InputDecoration(hintText: hintText),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l10n.noAction)),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: Text(l10n.saveAction),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null) onSave(result.trim());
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
      child: Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: brand.muted)),
    );
  }
}

class _EditableTextRow extends StatelessWidget {
  const _EditableTextRow({required this.value, required this.onEdit, this.placeholder});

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
          onTap: () => context.read<ProfileBloc>().add(const ProfileGenderChanged(Gender.male)),
        ),
        AppChip(
          label: l10n.genderFemale,
          selected: gender == Gender.female,
          onTap: () => context.read<ProfileBloc>().add(const ProfileGenderChanged(Gender.female)),
        ),
        AppChip(
          label: l10n.genderUnspecified,
          selected: gender == Gender.unspecified,
          onTap: () => context.read<ProfileBloc>().add(const ProfileGenderChanged(Gender.unspecified)),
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
          onTap: () => context.read<ProfileBloc>().add(ProfileExtendedInfoChanged(relationshipGoal: goal)),
        );
      }).toList(),
    );
  }
}

class _SmokingDrinkingChips extends StatelessWidget {
  const _SmokingDrinkingChips({required this.selected});
  final SmokingDrinkingStatus? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: SmokingDrinkingStatus.values.map((status) {
        return AppChip(
          label: smokingDrinkingLabel(l10n, status),
          selected: selected == status,
          onTap: () => context.read<ProfileBloc>().add(ProfileExtendedInfoChanged(smokingDrinking: status)),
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
          onTap: () => context.read<ProfileBloc>().add(ProfileExtendedInfoChanged(zodiacSign: sign)),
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
            (displayName == null || displayName!.isEmpty) ? l10n.profileNoLocationSet : displayName!,
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).push(
            FadePageRoute(builder: (_) => LocationPickerPage(onSaved: () => bloc.add(const ProfileStarted()))),
          ),
          child: Text(l10n.profileChangeLocationAction),
        ),
      ],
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

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final result = await sl<PremiumRepository>().fetchStatus();
    if (!mounted) return;
    result.when(ok: (status) => setState(() => _status = status), err: (_) {});
  }

  Future<void> _openRetryCredits(BuildContext context) async {
    final purchased = await showPaywallSheet<bool>(context, (_) => const RetryCreditsPaywallPage());
    if (purchased == true) _refresh();
  }

  Future<void> _openSubscribe(BuildContext context) async {
    final purchased = await showPaywallSheet<bool>(context, (_) => const DailyLimitPaywallPage(standalone: true));
    if (purchased == true) _refresh();
  }

  Future<void> _openQuizCredits(BuildContext context) async {
    final purchased = await showPaywallSheet<bool>(context, (_) => const QuizCreditsPaywallPage());
    if (purchased == true) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = _status;
    final isPremium = status?.isPremium == true;
    final retryCredits = status?.extraRetryCredits ?? 0;
    final quizCredits = status?.extraQuizCredits ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel(l10n.profilePremiumSectionTitle),
        _PremiumRow(
          icon: Icons.workspace_premium_outlined,
          title: isPremium ? l10n.profilePremiumActiveLabel : l10n.premiumPaywallTitle,
          trailing: isPremium ? const Icon(Icons.check_circle_outline) : const Icon(Icons.chevron_right),
          onTap: isPremium ? null : () => _openSubscribe(context),
        ),
        const SizedBox(height: 9),
        _PremiumRow(
          icon: Icons.replay,
          title: retryCredits > 0 ? l10n.profileRetryCreditsBalance(retryCredits) : l10n.retryCreditsPaywallTitle,
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _openRetryCredits(context),
        ),
        const SizedBox(height: 9),
        _PremiumRow(
          icon: Icons.bolt_outlined,
          title: quizCredits > 0 ? l10n.profileQuizCreditsBalance(quizCredits) : l10n.quizCreditsPaywallTitle,
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _openQuizCredits(context),
        ),
      ],
    );
  }
}

class _PremiumRow extends StatelessWidget {
  const _PremiumRow({required this.icon, required this.title, required this.trailing, this.onTap});

  final IconData icon;
  final String title;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    return AppCard(
      borderRadius: AppRadii.listRow,
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 20, color: brand.muted),
          const SizedBox(width: 10),
          Expanded(child: Text(title, style: Theme.of(context).textTheme.bodyMedium)),
          trailing,
        ],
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
                    TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.noAction)),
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
      return const Center(child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2.2)));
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
              TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.noAction)),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(l10n.profileDeleteAccountAction, style: TextStyle(color: destructive)),
              ),
            ],
          ),
        );
        if (confirmed == true) bloc.add(const ProfileDeleteAccountRequested());
      },
      style: TextButton.styleFrom(foregroundColor: destructive, minimumSize: const Size.fromHeight(44)),
      child: Text(l10n.profileDeleteAccountAction),
    );
  }
}

class _PhotoGrid extends StatefulWidget {
  const _PhotoGrid({required this.photos, required this.uploadingSlots});

  final List<String?> photos;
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
class _PhotoGridState extends State<_PhotoGrid> with AutomaticKeepAliveClientMixin<_PhotoGrid> {
  @override
  bool get wantKeepAlive => true;

  Future<void> _pick(BuildContext context, int slotIndex) async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null || !context.mounted) return;
    context.read<ProfileBloc>().add(ProfilePhotoPicked(slotIndex: slotIndex, file: File(picked.path)));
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
                child: _PhotoSlot(index: 0, isMain: true, photos: photos, uploadingSlots: uploadingSlots, onTap: _pick),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: _PhotoSlot(index: 1, photos: photos, uploadingSlots: uploadingSlots, onTap: _pick),
                  ),
                  const SizedBox(height: 7),
                  AspectRatio(
                    aspectRatio: 1,
                    child: _PhotoSlot(index: 2, photos: photos, uploadingSlots: uploadingSlots, onTap: _pick),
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
                child: _PhotoSlot(index: 3, photos: photos, uploadingSlots: uploadingSlots, onTap: _pick),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: _PhotoSlot(index: 4, photos: photos, uploadingSlots: uploadingSlots, onTap: _pick),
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
  final List<String?> photos;
  final Set<int> uploadingSlots;
  final bool isMain;
  final Future<void> Function(BuildContext context, int slotIndex) onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final url = index < photos.length ? photos[index] : null;
    final filled = url != null && url.isNotEmpty;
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
              Image.network(url, fit: BoxFit.cover, gaplessPlayback: true)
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
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(color: brand.onGradient, fontWeight: FontWeight.w700),
                ),
              ),
            if (filled && !isUploading)
              Positioned(
                top: 4,
                right: 4,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => context.read<ProfileBloc>().add(ProfilePhotoRemoved(index)),
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), shape: BoxShape.circle),
                    child: const Icon(Icons.close, size: 14, color: Colors.white),
                  ),
                ),
              ),
            if (isUploading)
              ColoredBox(
                color: Colors.black.withValues(alpha: 0.35),
                child: const Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
