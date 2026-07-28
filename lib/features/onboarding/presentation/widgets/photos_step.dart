import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../bloc/onboarding_bloc.dart';
import '../bloc/onboarding_event.dart';

class PhotosStep extends StatelessWidget {
  const PhotosStep({super.key});

  Future<void> _pick(BuildContext context, int slotIndex) async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null || !context.mounted) return;
    context.read<OnboardingBloc>().add(OnboardingPhotoPicked(slotIndex: slotIndex, file: File(picked.path)));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<OnboardingBloc>().state;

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
                  url: state.draft.photoUrls[0],
                  isUploading: state.uploadingSlots.contains(0),
                  isMain: true,
                  onTap: () => _pick(context, 0),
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
                      url: state.draft.photoUrls[1],
                      isUploading: state.uploadingSlots.contains(1),
                      onTap: () => _pick(context, 1),
                    ),
                  ),
                  const SizedBox(height: 7),
                  AspectRatio(
                    aspectRatio: 1,
                    child: _PhotoSlot(
                      index: 2,
                      url: state.draft.photoUrls[2],
                      isUploading: state.uploadingSlots.contains(2),
                      onTap: () => _pick(context, 2),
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
                  url: state.draft.photoUrls[3],
                  isUploading: state.uploadingSlots.contains(3),
                  onTap: () => _pick(context, 3),
                ),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: _PhotoSlot(
                  index: 4,
                  url: state.draft.photoUrls[4],
                  isUploading: state.uploadingSlots.contains(4),
                  onTap: () => _pick(context, 4),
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
    required this.url,
    required this.isUploading,
    required this.onTap,
    this.isMain = false,
  });

  final int index;
  final String? url;
  final bool isUploading;
  final bool isMain;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final filled = url != null && url!.isNotEmpty;

    return Material(
      color: filled ? null : brand.elevatedSurface,
      borderRadius: AppRadii.input,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isUploading ? null : onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (filled)
              Image.network(url!, fit: BoxFit.cover)
            else
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: brand.border, width: 1.5, style: BorderStyle.solid),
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
