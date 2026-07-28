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
}
