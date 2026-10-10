import 'package:flutter_test/flutter_test.dart';
import 'package:triviameet/features/onboarding/domain/entities/onboarding_draft.dart';
import 'package:triviameet/features/onboarding/presentation/bloc/onboarding_state.dart';
import 'package:triviameet/shared/domain/user_photo.dart';

void main() {
  group('UserPhoto moderation model', () {
    test('new photo defaults to pending and unverified', () {
      final photo = UserPhoto.pending(
        id: 'photo_1',
        url: 'https://x',
        order: 0,
      );

      expect(photo.isVerified, isFalse);
      expect(photo.status, UserPhotoStatus.pending);
      expect(photo.toFirestore(), {
        'id': 'photo_1',
        'url': 'https://x',
        'isVerified': false,
        'status': 'pending',
        'order': 0,
      });
    });

    test('only verified photos are exposed and order is respected', () {
      final photos = verifiedUserPhotosFromFirestore([
        {
          'id': 'second',
          'url': 'https://second',
          'isVerified': true,
          'status': 'approved',
          'order': 1,
        },
        {
          'id': 'pending',
          'url': 'https://pending',
          'isVerified': false,
          'status': 'pending',
          'order': 2,
        },
        {
          'id': 'first',
          'url': 'https://first',
          'isVerified': true,
          'status': 'approved',
          'order': 0,
        },
      ]);

      expect(photos.map((photo) => photo.id), ['first', 'second']);
    });

    test('legacy string photos are unverified by default', () {
      final photos = verifiedUserPhotosFromFirestore(['https://legacy']);

      expect(photos, isEmpty);
    });
  });

  group('Onboarding photo count', () {
    test('one uploaded photo is enough to continue', () {
      final state = OnboardingState(
        currentStep: 2,
        draft: OnboardingDraft(
          photos: [
            UserPhoto.pending(id: 'photo_1', url: 'https://x', order: 0),
            null,
            null,
            null,
            null,
          ],
        ),
      );

      expect(state.canProceedFromCurrentStep, isTrue);
    });

    test('zero photos or an upload in progress blocks continue', () {
      expect(
        const OnboardingState(currentStep: 2).canProceedFromCurrentStep,
        isFalse,
      );
      final uploading = OnboardingState(
        currentStep: 2,
        draft: OnboardingDraft(
          photos: [
            UserPhoto.pending(id: 'photo_1', url: 'https://x', order: 0),
            null,
            null,
            null,
            null,
          ],
        ),
        uploadingSlots: const {1},
      );
      expect(uploading.canProceedFromCurrentStep, isFalse);
    });
  });
}
