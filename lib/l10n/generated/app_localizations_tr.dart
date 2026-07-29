// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Quizmeet';

  @override
  String get appTagline => 'Fotoğrafla değil, sorularla tanış';

  @override
  String get loading => 'Yükleniyor...';

  @override
  String get genericErrorTitle => 'Bir şeyler ters gitti';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get continueWithGoogle => 'Google ile devam et';

  @override
  String get continueWithApple => 'Apple ile devam et';

  @override
  String get authTermsNote =>
      'Devam ederek Kullanım Şartları\'nı kabul etmiş olursun.';

  @override
  String get signOut => 'Çıkış yap';

  @override
  String signedInAs(String name) {
    return '$name olarak giriş yaptın';
  }

  @override
  String onboardingStepIndicator(int current, int total) {
    return '$current / $total';
  }

  @override
  String get continueAction => 'Devam Et';

  @override
  String get saveAndContinueAction => 'Kaydet ve devam et';

  @override
  String get skipAction => 'Atla →';

  @override
  String get onboardingStep1Title => 'Seni tanıyalım';

  @override
  String get fullNameLabel => 'Ad Soyad';

  @override
  String get birthdayLabel => 'Doğum Günü';

  @override
  String get birthdayPlaceholder => 'GG / AA / YYYY';

  @override
  String get genderLabel => 'Cinsiyetin';

  @override
  String get genderMale => 'Erkek';

  @override
  String get genderFemale => 'Kadın';

  @override
  String get genderUnspecified => 'Belirtmek istemiyorum';

  @override
  String get genderEveryone => 'Herkes';

  @override
  String get onboardingStep2Title => 'Kimlerle eşleşmek istersin?';

  @override
  String get interestedInGenderLabel => 'Kimi görmek istiyorsun';

  @override
  String get meetableByGenderLabel => 'Seni kimler görebilsin';

  @override
  String get onboardingStep3Title => '5 fotoğraf ekle';

  @override
  String get onboardingStep3Subtitle => 'İlk fotoğraf ana fotoğrafın olacak';

  @override
  String get mainPhotoLabel => 'Ana Fotoğraf';

  @override
  String get onboardingStep4Title => 'Kendinden bahset';

  @override
  String get onboardingStep4Subtitle =>
      'Bu bilgiler quizini geçen ya da mesajına cevap veren kişilere açılır';

  @override
  String get jobLabel => 'İş / Meslek';

  @override
  String get jobPlaceholder => 'Örn. Grafik Tasarımcı';

  @override
  String get schoolLabel => 'Okul / üniversite';

  @override
  String get schoolPlaceholder => 'Örn. Boğaziçi Üniversitesi';

  @override
  String get cityLabel => 'Şehir';

  @override
  String get cityPlaceholder => 'Örn. İstanbul';

  @override
  String get heightLabel => 'Boy (cm)';

  @override
  String get heightPlaceholder => 'Örn. 172';

  @override
  String get relationshipGoalLabel => 'İlişki hedefi';

  @override
  String get relationshipGoalSerious => 'Ciddi';

  @override
  String get relationshipGoalCasual => 'Rahat';

  @override
  String get relationshipGoalNotSureYet => 'Henüz bilmiyorum';

  @override
  String get smokingDrinkingLabel => 'Sigara / alkol durumu';

  @override
  String get smokingDrinkingNotUsing => 'Kullanmıyorum';

  @override
  String get smokingDrinkingSocial => 'Sosyal içici';

  @override
  String get smokingDrinkingRegular => 'Düzenli';

  @override
  String get religionLabel => 'Din / inanç';

  @override
  String get religionPlaceholder => 'Opsiyonel';

  @override
  String get zodiacSignLabel => 'Burç';

  @override
  String get zodiacAries => 'Koç';

  @override
  String get zodiacTaurus => 'Boğa';

  @override
  String get zodiacGemini => 'İkizler';

  @override
  String get zodiacCancer => 'Yengeç';

  @override
  String get zodiacLeo => 'Aslan';

  @override
  String get zodiacVirgo => 'Başak';

  @override
  String get zodiacLibra => 'Terazi';

  @override
  String get zodiacScorpio => 'Akrep';

  @override
  String get zodiacSagittarius => 'Yay';

  @override
  String get zodiacCapricorn => 'Oğlak';

  @override
  String get zodiacAquarius => 'Kova';

  @override
  String get zodiacPisces => 'Balık';

  @override
  String get quizBuilderStep1Title => '5 ilgi alanı seç';

  @override
  String quizBuilderSelectedCount(int count) {
    return '$count / 5 seçildi';
  }

  @override
  String get quizBuilderPickCategoryHint =>
      'Alt kategorileri görmek için yukarıdan bir kategori seç';

  @override
  String quizBuilderSelectedLabel(String category) {
    return 'Seçili: $category';
  }

  @override
  String get quizBuilderStep2Title => 'Sorularını ekle';

  @override
  String get quizBuilderStep2Subtitle =>
      'Her kategoriye en az 1 soru şart — istersen bir kategoriye birden fazla soru ekleyebilirsin';

  @override
  String questionsAddedCount(int count) {
    return '$count soru eklendi';
  }

  @override
  String get addQuestionAction => '+ Ekle';

  @override
  String get noQuestionsYetWarning => 'Henüz soru eklenmedi — en az 1 gerekli';

  @override
  String get addQuestionPageTitle => 'Soru ekle';

  @override
  String get suggestAnotherQuestion => '↻ Farklı bir soru öner';

  @override
  String get writeYourOwnQuestionHint => 'Henüz öneri yok — kendi sorunu yaz';

  @override
  String get questionTextLabel => 'Soru';

  @override
  String optionLabel(int number) {
    return 'Şık $number';
  }

  @override
  String get markCorrectAnswerHint =>
      'Doğru cevabı işaretlemek için bir şıkka dokun';

  @override
  String get saveQuestionAction => 'Soruyu Kaydet';

  @override
  String saveAndAddAnotherAction(String category) {
    return 'Kaydet ve $category\'e başka soru ekle';
  }

  @override
  String get quizBuilderStep3Title => 'Geçme eşiğini belirle';

  @override
  String quizBuilderStep3Subtitle(int total) {
    return 'Karşı taraf $total sorudan en az bu kadarını doğru yapmalı';
  }

  @override
  String get myQuestionsLabel => 'Sorularım';

  @override
  String totalQuestionsIndicator(int count) {
    return 'Toplam $count soru';
  }

  @override
  String get publishQuizAction => 'Quizini Yayınla';

  @override
  String questionCountForCategory(int count) {
    return '$count soru';
  }

  @override
  String get deleteAction => 'Sil';

  @override
  String get browsePageTitle => 'Keşfet';

  @override
  String get browseEmptyTitle => 'Şu an gösterecek kimse yok';

  @override
  String get browseEmptySubtitle =>
      'Daha sonra tekrar kontrol et, ya da eşleşmelerini artırmak için quiz kategorilerini değiştir';

  @override
  String commonInterestsCount(int count) {
    return '$count ortak ilgi alanı';
  }

  @override
  String get retryAction => 'Tekrar dene';

  @override
  String get quizSolveComingSoonTitle => 'Quiz çözme yakında geliyor';

  @override
  String quizSolveComingSoonMessage(String name) {
    return '$name adlı kullanıcının quizini yakında burada çözebileceksin.';
  }
}
