import '../../../services/remote_config_service.dart';
import '../../../services/auth_service.dart';
import '../domain/entities/onboarding_tutorial_content.dart';

/// Reads localized onboarding tutorial copy from
/// `constants/onboardingTutorials`, with bundled copy as an offline and
/// malformed-config fallback. [_shownSteps] keeps each sheet to once per
/// app session; onboarding itself can only be completed once per account.
class OnboardingTutorialService {
  OnboardingTutorialService(this._remoteConfig, this._authService);

  static const _documentId = 'onboardingTutorials';

  final RemoteConfigService _remoteConfig;
  final AuthService _authService;
  final Set<String> _shownSteps = {};

  bool markForDisplay(OnboardingTutorialStep step) => _shownSteps.add(
    '${_authService.currentUser?.uid ?? 'anonymous'}:${step.configKey}',
  );

  Future<OnboardingTutorialContent?> contentFor(
    OnboardingTutorialStep step,
    String languageCode,
  ) async {
    final fallback = _fallback(step, languageCode);
    try {
      final document = await _remoteConfig.getDocument(_documentId);
      if (document['enabled'] == false) return null;

      final steps = _stringMap(document['steps']);
      final stepData = _stringMap(steps?[step.configKey]);
      if (stepData?['enabled'] == false) return null;

      final requestedLanguage = languageCode.toLowerCase() == 'tr'
          ? 'tr'
          : 'en';
      final localized = _stringMap(stepData?[requestedLanguage]);
      final english = _stringMap(stepData?['en']);
      return OnboardingTutorialContent(
        title:
            _nonEmptyString(localized?['title']) ??
            _nonEmptyString(english?['title']) ??
            fallback.title,
        body:
            _nonEmptyString(localized?['body']) ??
            _nonEmptyString(english?['body']) ??
            fallback.body,
      );
    } catch (_) {
      return fallback;
    }
  }

  Map<String, dynamic>? _stringMap(Object? value) {
    if (value is! Map) return null;
    return value.map((key, value) => MapEntry(key.toString(), value));
  }

  String? _nonEmptyString(Object? value) {
    if (value is! String || value.trim().isEmpty) return null;
    return value.trim();
  }

  OnboardingTutorialContent _fallback(
    OnboardingTutorialStep step,
    String languageCode,
  ) {
    final isTurkish = languageCode.toLowerCase() == 'tr';
    return isTurkish ? _turkishFallbacks[step]! : _englishFallbacks[step]!;
  }

  static const _turkishFallbacks = <OnboardingTutorialStep, OnboardingTutorialContent>{
    OnboardingTutorialStep.categorySelection: OnboardingTutorialContent(
      title: 'Kendi Quiz\'ini Oluştur! 🎯',
      body:
          'Seninle eşleşmek isteyenlerin yanıtlayacağı 5 ilgi alanını, her birinin sorusuyla birlikte ekleyerek başla.\n\n'
          'Biz senin için “Genel” kategorisini ekledik. Burada “Sevgilin telefonunun şifresini istedi, ne yaparsın?” gibi tamamen sana özel durum soruları sorabilir, eşleşeceğin kişinin senin sınırlarına veya Red Flag’lerine nasıl tepki vereceğini ölçebilirsin.\n\n'
          'Unutma, buradaki sorular tamamen senin tarzını yansıtıyor ve özgürsün. Şimdi ilk ilgi alanını ve sorusunu ekle!',
    ),
    OnboardingTutorialStep.categoryList: OnboardingTutorialContent(
      title: 'Kategorilerini Hazırla',
      body:
          'Seçtiğin kategorileri burada görebilirsin. Eşleşmeye başlayabilmek için her kategoriye en az 1 soru eklemen gerekiyor.\n\nDilersen daha fazla soru ekleyerek testini daha eğlenceli hale getirebilirsin!',
    ),
    OnboardingTutorialStep.addQuestion: OnboardingTutorialContent(
      title: 'Sorunu Oluştur',
      body:
          'Senin için örnek bir soru hazırladık, dilersen değiştirebilirsin. Sorunu ve 3 seçeneğini yazdıktan sonra, doğru olan şıkkın solundaki kutucuğu işaretlemeyi unutma.\n\nHazır olduğunda “Kaydet” diyerek sıradaki ilgi alanına ve sorusuna geçebilirsin.',
    ),
    OnboardingTutorialStep.thresholdReview: OnboardingTutorialContent(
      title: 'Eşleşme Eşiğini Belirle',
      body:
          'Eşleşeceğin kişilerin testinden en az kaç doğru yapması gerektiğini buradan seçebilirsin. İster önerilen eşiği kullan, ister “Mükemmel uyumu arıyorum, hepsi doğru olmalı!” de.\n\n“Quizini Yayınla” butonuna basarak aramıza katılabilir, çevrendeki insanların testlerini çözmeye başlayabilirsin!',
    ),
  };

  static const _englishFallbacks = <OnboardingTutorialStep, OnboardingTutorialContent>{
    OnboardingTutorialStep.categorySelection: OnboardingTutorialContent(
      title: 'Create Your Own Quiz! 🎯',
      body:
          'Start by adding 5 interests, each together with its own question, that people who want to match with you will answer.\n\n'
          'We added the “General” category for you. Here, you can ask personal scenario questions such as “Your partner asked for your phone password. What do you do?” and see how a potential match responds to your boundaries or red flags.\n\n'
          'Remember, these questions are completely yours and you are free to express your style. Now add your first interest and its question!',
    ),
    OnboardingTutorialStep.categoryList: OnboardingTutorialContent(
      title: 'Prepare Your Categories',
      body:
          'You can see your selected categories here. To start matching, you need to add at least 1 question to every category.\n\nYou can add more questions to make your quiz even more fun!',
    ),
    OnboardingTutorialStep.addQuestion: OnboardingTutorialContent(
      title: 'Create Your Question',
      body:
          'We prepared a sample question for you, and you can change it if you like. After entering your question and 3 choices, remember to select the box to the left of the correct answer.\n\nWhen you are ready, tap “Save” to move to the next interest and its question.',
    ),
    OnboardingTutorialStep.thresholdReview: OnboardingTutorialContent(
      title: 'Set Your Match Threshold',
      body:
          'Choose how many answers someone must get right on your quiz to match with you. Use the recommended threshold, or say “I’m looking for a perfect match—they must get everything right!”\n\nTap “Publish Your Quiz” to join and start solving quizzes from people around you!',
    ),
  };
}
