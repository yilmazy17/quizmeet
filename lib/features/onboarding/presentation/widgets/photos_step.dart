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

  /// Tapping a filled slot replaces just that one photo. Tapping an empty
  /// slot opens the picker in multi-select mode and fills every empty slot
  /// in order — most people add several photos in one go rather than
  /// one tap at a time.
  Future<void> _pick(BuildContext context, int slotIndex) async {
    final bloc = context.read<OnboardingBloc>();
    final photoUrls = bloc.state.draft.photoUrls;
    final isFilled = (photoUrls[slotIndex] ?? '').isNotEmpty;

    if (isFilled) {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (picked == null || !context.mounted) return;
      bloc.add(
        OnboardingPhotoPicked(slotIndex: slotIndex, file: File(picked.path)),
      );
      return;
    }

    final emptySlots = [
      for (var i = 0; i < photoUrls.length; i++)
        if ((photoUrls[i] ?? '').isEmpty) i,
    ];
    if (emptySlots.isEmpty) return;

    final picked = await ImagePicker().pickMultiImage(
      imageQuality: 85,
      limit: emptySlots.length,
    );
    if (picked.isEmpty || !context.mounted) return;

    for (var i = 0; i < picked.length && i < emptySlots.length; i++) {
      bloc.add(
        OnboardingPhotoPicked(
          slotIndex: emptySlots[i],
          file: File(picked[i].path),
        ),
      );
    }
  }

  void _reorder(
    BuildContext context, {
    required int fromIndex,
    required int toIndex,
  }) {
    context.read<OnboardingBloc>().add(
      OnboardingPhotosReordered(fromIndex: fromIndex, toIndex: toIndex),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: AspectRatio(
                aspectRatio: 1,
                child: _ReorderablePhotoSlot(
                  index: 0,
                  isMain: true,
                  onTap: _pick,
                  onReorder: _reorder,
                ),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: _ReorderablePhotoSlot(
                      index: 1,
                      onTap: _pick,
                      onReorder: _reorder,
                    ),
                  ),
                  const SizedBox(height: 7),
                  AspectRatio(
                    aspectRatio: 1,
                    child: _ReorderablePhotoSlot(
                      index: 2,
                      onTap: _pick,
                      onReorder: _reorder,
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
                child: _ReorderablePhotoSlot(
                  index: 3,
                  onTap: _pick,
                  onReorder: _reorder,
                ),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: _ReorderablePhotoSlot(
                  index: 4,
                  onTap: _pick,
                  onReorder: _reorder,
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

/// Wraps a [_PhotoSlot] with drag-to-reorder: long-press a filled slot to
/// pick it up, drop it on any other slot to swap the two photos.
class _ReorderablePhotoSlot extends StatelessWidget {
  const _ReorderablePhotoSlot({
    required this.index,
    required this.onTap,
    required this.onReorder,
    this.isMain = false,
  });

  final int index;
  final bool isMain;
  final void Function(BuildContext context, int slotIndex) onTap;
  final void Function(
    BuildContext context, {
    required int fromIndex,
    required int toIndex,
  })
  onReorder;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    final state = context.watch<OnboardingBloc>().state;
    final url = state.draft.photoUrls[index];
    final filled = url != null && url.isNotEmpty;

    final slot = _PhotoSlot(
      index: index,
      url: url,
      isUploading: state.uploadingSlots.contains(index),
      isMain: isMain,
      onTap: () => onTap(context, index),
    );

    return DragTarget<int>(
      onWillAcceptWithDetails: (details) => details.data != index,
      onAcceptWithDetails: (details) =>
          onReorder(context, fromIndex: details.data, toIndex: index),
      builder: (context, candidateData, rejectedData) {
        final child = candidateData.isEmpty
            ? slot
            : DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 2,
                  ),
                  borderRadius: AppRadii.input,
                ),
                child: slot,
              );
        if (!filled) return child;
        return LongPressDraggable<int>(
          data: index,
          feedback: Opacity(
            opacity: 0.85,
            child: SizedBox(
              width: 100,
              height: 100,
              child: Material(color: brand.elevatedSurface, child: slot),
            ),
          ),
          childWhenDragging: Opacity(opacity: 0.3, child: slot),
          child: child,
        );
      },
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
                  border: Border.all(
                    color: brand.border,
                    width: 1.5,
                    style: BorderStyle.solid,
                  ),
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
            if (filled && !isUploading)
              Positioned(
                top: 4,
                right: 4,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => context.read<OnboardingBloc>().add(
                    OnboardingPhotoCleared(index),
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
