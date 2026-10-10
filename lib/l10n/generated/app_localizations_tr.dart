// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'TriviaMeet';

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
  String get authLegalPrefix => 'Giriş yaparak veya bir hesap oluşturarak ';

  @override
  String get authTermsOfUseLabel => 'Kullanım Koşullarımızı';

  @override
  String get authLegalBetween => ' kabul etmiş ve ';

  @override
  String get authPrivacyPolicyLabel => 'Gizlilik Politikamızı';

  @override
  String get authLegalSuffix => ' okuduğunuzu onaylamış olursunuz.';

  @override
  String get landingCreateAccountAction => 'Hesap Oluştur';

  @override
  String get landingSignInAction => 'Giriş Yap';

  @override
  String get phoneNumberLabel => 'Telefon numarası';

  @override
  String get sendCodeAction => 'Kod gönder';

  @override
  String get otpCodeLabel => 'Doğrulama kodu';

  @override
  String get verifyCodeAction => 'Doğrula';

  @override
  String get resendCodeAction => 'Kodu tekrar gönder';

  @override
  String get continueWithPhoneNumber => 'Telefon numarası ile devam et';

  @override
  String get linkAccountsTitle => 'Hesabını bağla';

  @override
  String get linkAccountsSubtitle =>
      'Opsiyonel — ileride daha hızlı giriş yapmak için ekle.';

  @override
  String get linkWithGoogleAction => 'Google ile bağla';

  @override
  String get linkWithAppleAction => 'Apple ile bağla';

  @override
  String get linkedWithGoogleAction => 'Google ile bağlandı';

  @override
  String get linkedWithAppleAction => 'Apple ile bağlandı';

  @override
  String get phoneAccountExistsMessage =>
      'Bu numarayla zaten bir hesabınız var. Giriş yapmayı deneyin.';

  @override
  String get orphanOAuthAccountMessage =>
      'Bu hesap herhangi bir TriviaMeet hesabına bağlı değil. Lütfen telefon numaranızla giriş yapın.';

  @override
  String get credentialAlreadyLinkedMessage =>
      'Bu hesap zaten başka bir hesaba bağlı.';

  @override
  String get accountNotFoundTitle => 'Hesap bulunamadı';

  @override
  String get accountNotFoundMessage =>
      'Bu numarayla kayıtlı bir hesap bulunamadı. Hesap oluşturmak ister misiniz?';

  @override
  String get yesAction => 'Evet';

  @override
  String get noAction => 'Hayır';

  @override
  String get invalidVerificationCodeMessage =>
      'Bu kod doğru değil. Lütfen tekrar deneyin.';

  @override
  String get sessionExpiredMessage =>
      'Bu kodun süresi doldu. Lütfen yeni bir kod isteyin.';

  @override
  String get tooManyRequestsMessage =>
      'Çok fazla deneme yapıldı. Lütfen daha sonra tekrar deneyin.';

  @override
  String get invalidPhoneNumberMessage =>
      'Lütfen geçerli bir telefon numarası girin.';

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
  String get saveAction => 'Kaydet';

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
  String get onboardingStep3Title => 'Fotoğraflarını ekle';

  @override
  String get onboardingStep3Subtitle =>
      '1 ile 5 fotoğraf ekle. İlk fotoğraf ana fotoğrafın olacak.';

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
  String get smokingLabel => 'Sigara durumu';

  @override
  String get smokingNotUsing => 'Kullanmıyorum';

  @override
  String get smokingSocial => 'Sosyal içici';

  @override
  String get smokingRegular => 'Düzenli';

  @override
  String get drinkingLabel => 'Alkol durumu';

  @override
  String get drinkingNotUsing => 'Kullanmıyorum';

  @override
  String get drinkingSocial => 'Sosyal içici';

  @override
  String get drinkingRegular => 'Düzenli';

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
  String get quizBuilderStep1Title => 'İlgi alanına soru ekle';

  @override
  String get quizLanguageLabel => 'Quiz Dili';

  @override
  String get quizLanguageHelper => 'Örnek sorular seçtiğin dilde gösterilir';

  @override
  String get quizBuilderLanguageLockedHint =>
      'Dili şimdi değiştirmek quizini sıfırlar ve baştan başlatır';

  @override
  String get quizBuilderLanguageResetTitle => 'Quizin sıfırlansın mı?';

  @override
  String get quizBuilderLanguageResetMessage =>
      'Dili değiştirmek şimdiye kadar eklediğin tüm soruları silecek. Bu geri alınamaz.';

  @override
  String get quizBuilderLanguageResetConfirmAction => 'Sıfırla';

  @override
  String get quizLanguageTurkish => 'Türkçe';

  @override
  String get quizLanguageEnglish => 'İngilizce';

  @override
  String quizBuilderSelectedCount(int count) {
    return '$count / 5 eklendi';
  }

  @override
  String get quizBuilderPickCategoryHint =>
      'Sorusunu yazmak için yukarıdan bir kategori seç';

  @override
  String get quizBuilderCategoryDropdownHint => 'Lütfen seçiniz...';

  @override
  String get quizBuilderSubcategoryDropdownHint => 'Detay';

  @override
  String quizBuilderSelectedLabel(String category) {
    return 'Seçili: $category';
  }

  @override
  String get quizBuilderPreviousQuestionsLabel =>
      'Önceki sorular (düzenlemek için dokun)';

  @override
  String get quizBuilderStep2Subtitle =>
      'Bir kategori (ve varsa alt kategori) seç ve sorusunu birlikte yaz — en az 5, en fazla 15 ilgi alanı ekleyebilirsin';

  @override
  String get addAnotherQuestionAction => '+ Başka soru ekle';

  @override
  String get editQuestionPageTitle => 'Soruyu düzenle';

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
  String quizBuilderMinThresholdWarning(int min, int total) {
    return 'En iyi deneyim için geçme eşiği $total sorudan $min altına düşürülemez.';
  }

  @override
  String get publishQuizAction => 'Quizini Yayınla';

  @override
  String get deleteAction => 'Sil';

  @override
  String get browsePageTitle => 'Keşfet';

  @override
  String get chatTabLabel => 'Sohbet';

  @override
  String get chatThreadChatTabLabel => 'Sohbet';

  @override
  String get chatThreadProfileTabLabel => 'Profil';

  @override
  String get chatThreadQuizTabLabel => 'Quiz';

  @override
  String chatQuizReviewSubtitleAsSolver(String name) {
    return '$name ile eşleşmek için çözdüğün quiz';
  }

  @override
  String chatQuizReviewSubtitleAsTarget(String name) {
    return '$name\'in seninle eşleşmek için çözdüğü quizin';
  }

  @override
  String chatQuizReviewQuestionNumber(int number) {
    return '$number. Soru';
  }

  @override
  String get chatQuizReviewEmptyMessage => 'Bu quizde gösterilecek soru yok.';

  @override
  String get chatQuoteQuestionLabel => 'Soru';

  @override
  String get chatQuoteYouLabel => 'Sen';

  @override
  String get chatQuoteQuestionAction => 'Alıntıla';

  @override
  String get chatQuoteQuestionAttachedMessage =>
      'Soru eklendi — mesajını yaz ve gönder.';

  @override
  String get chatEmptyTitle => 'Henüz eşleşme yok';

  @override
  String get chatEmptySubtitle =>
      'Eşleşmeye başlamak için Keşfet\'ten birinin quizini çöz';

  @override
  String get chatFirstTouchSectionTitle => 'İlk Mesaj';

  @override
  String get chatIncomingFirstTouchSectionTitle => 'Cevap Ver';

  @override
  String get chatFirstTouchPendingSectionTitle => 'Cevap bekleniyor';

  @override
  String get chatOpenSectionTitle => 'Sohbet';

  @override
  String get chatFirstTouchHint => 'Eşleştiniz! İlk mesajı gönder.';

  @override
  String get chatIncomingFirstTouchHint =>
      'Sana mesaj gönderdi — sohbeti açmak için cevap ver.';

  @override
  String get chatWaitingForReplyHint =>
      'Karşı taraf cevap verince tekrar mesaj gönderebilirsin.';

  @override
  String get chatMessageHint => 'Mesaj...';

  @override
  String get chatMessageSentLabel => 'Gönderildi';

  @override
  String get chatMessageFailedLabel => 'Gönderilemedi';

  @override
  String get myQuizzesTabLabel => 'Quizlerim';

  @override
  String get myQuizzesActiveBadge => 'Aktif';

  @override
  String get myQuizzesActivateAction => 'Aktif et';

  @override
  String get myQuizzesEditAction => 'Düzenle';

  @override
  String get myQuizzesCreateNewAction => 'Yeni quiz oluştur';

  @override
  String get myQuizzesEmptyTitle => 'Henüz quiz yok';

  @override
  String get myQuizzesEmptySubtitle =>
      'İnsanların seni keşfedebilmesi için bir quiz oluştur';

  @override
  String get myQuizzesLimitReachedMessage =>
      'En fazla 3 quiziniz olabilir. Yeni bir quiz eklemek için önce birini silmelisiniz.';

  @override
  String get myQuizzesDeleteConfirmTitle => 'Bu quiz silinsin mi?';

  @override
  String get myQuizzesDeleteConfirmBody =>
      'Bu işlem quizi ve sorularını kalıcı olarak siler.';

  @override
  String get myQuizzesCannotDeleteActiveMessage =>
      'Aktif quizini silemezsin — önce başka bir quizi aktif etmelisin.';

  @override
  String myQuizzesQuestionCount(int count) {
    return '$count soru';
  }

  @override
  String myQuizzesThresholdLabel(int threshold, int count) {
    return '$count sorudan $threshold doğru geçer';
  }

  @override
  String get quizAttemptsTabLabel => 'Denemeler';

  @override
  String get quizAttemptsEmptyTitle => 'Henüz deneme yok';

  @override
  String get quizAttemptsEmptySubtitle =>
      'Quizini deneyip geçemeyenler burada görünecek';

  @override
  String quizAttemptsTriedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kez denedi',
      one: '1 kez denedi',
    );
    return '$_temp0';
  }

  @override
  String get quizAttemptsRemoveAction => 'Kaldır';

  @override
  String get quizAttemptsLockedHint =>
      'Bu kartın kilidini açmak için ilkini çöz veya kaldır';

  @override
  String get profileTabLabel => 'Profil';

  @override
  String get profileEditAction => 'Profili düzenle';

  @override
  String get profileEditPageTitle => 'Profili düzenle';

  @override
  String get profileAboutSectionTitle => 'Hakkında';

  @override
  String get profileLocationLabel => 'Konum';

  @override
  String get profileNoLocationSet => 'Belirtilmedi';

  @override
  String get profileChangeLocationAction => 'Değiştir';

  @override
  String get profileConnectedAccountsTitle => 'Bağlı hesaplar';

  @override
  String get profileGoogleAccountLabel => 'Google hesabı';

  @override
  String get profileAppleAccountLabel => 'Apple hesabı';

  @override
  String get profileAccountLinkedStatus => 'Bağlı';

  @override
  String get profileAccountNotLinkedStatus => 'Bağlı değil';

  @override
  String get cannotUnlinkLastProviderMessage =>
      'Hesabınıza erişimi kaybetmemek için tek giriş yönteminizi kaldıramazsınız.';

  @override
  String get profileThemeLabel => 'Tema';

  @override
  String get profileThemeSystem => 'Cihaz';

  @override
  String get profileThemeLight => 'Açık';

  @override
  String get profileThemeDark => 'Koyu';

  @override
  String get profileLanguageLabel => 'Dil';

  @override
  String get profileLanguageSystem => 'Cihaz';

  @override
  String get profileLanguageEnglish => 'English';

  @override
  String get profileLanguageTurkish => 'Türkçe';

  @override
  String get profileSignOutAction => 'Çıkış yap';

  @override
  String get profileSignOutConfirmTitle => 'Çıkış yapılsın mı?';

  @override
  String get profileSignOutConfirmBody =>
      'Geri dönmek için tekrar giriş yapman gerekecek.';

  @override
  String get profileDeleteAccountAction => 'Hesabı sil';

  @override
  String get profileDeleteAccountConfirmTitle => 'Hesabın silinsin mi?';

  @override
  String get profileDeleteAccountConfirmBody =>
      'Bu işlem profilini, quizlerini, eşleşmelerini, mesajlarını ve fotoğraflarını kalıcı olarak siler. Bu işlem geri alınamaz.';

  @override
  String get profilePhotosPendingMessage =>
      'Fotoğrafların onay sürecinde. En az bir fotoğrafın onaylandığında diğer kişiler profilini keşfedebilir.';

  @override
  String profilePhotosVisibleMessage(int verifiedCount) {
    return 'Onaylanan $verifiedCount fotoğrafın diğer kişilere gösteriliyor.';
  }

  @override
  String profilePhotosVisibleWithPendingMessage(
    int verifiedCount,
    int pendingCount,
  ) {
    return 'Onaylanan $verifiedCount fotoğrafın gösteriliyor. $pendingCount fotoğrafın hâlâ onay sürecinde.';
  }

  @override
  String get photoStatusPending => 'Onay bekliyor';

  @override
  String get profileSendFeedbackAction => 'Geri bildirim gönder';

  @override
  String get feedbackModalTitle => 'Geri bildirim gönder';

  @override
  String get feedbackCategoryLabel => 'Kategori';

  @override
  String get feedbackMessageLabel => 'Geri bildirimin';

  @override
  String get feedbackMessageHelper => '10–2000 karakter';

  @override
  String get feedbackValidationMessage =>
      'Lütfen 10–2000 karakter arasında bir mesaj yaz.';

  @override
  String get feedbackSubmitAction => 'Gönder';

  @override
  String get feedbackSuccessMessage =>
      'Teşekkürler — geri bildirimin gönderildi.';

  @override
  String get feedbackTypeGeneral => 'Genel';

  @override
  String get feedbackTypeBug => 'Hata bildirimi';

  @override
  String get feedbackTypeFeatureRequest => 'Özellik isteği';

  @override
  String get feedbackTypeExperience => 'Uygulama deneyimi';

  @override
  String get feedbackTypeOther => 'Diğer';

  @override
  String get cancelAction => 'İptal';

  @override
  String get chatOptionsTooltip => 'Sohbet seçenekleri';

  @override
  String get chatUnmatchAction => 'Eşleşmeyi kaldır';

  @override
  String get chatUnmatchConfirmTitle => 'Bu eşleşme kaldırılsın mı?';

  @override
  String get chatUnmatchConfirmBody =>
      'Eşleşme sona erer ve konuşma Sohbet ekranından kaldırılır.';

  @override
  String get chatUnmatchSuccessMessage => 'Eşleşme sona erdi.';

  @override
  String get reportUserAction => 'Kullanıcıyı şikayet et';

  @override
  String get reportProfileAction => 'Profili şikayet et';

  @override
  String get reportModalTitle => 'Şikayet gönder';

  @override
  String get reportReasonLabel => 'Sebep';

  @override
  String get reportExplanationLabel => 'Ek açıklama (isteğe bağlı)';

  @override
  String get reportSubmitAction => 'Şikayet et';

  @override
  String get reportSuccessMessage => 'Şikayetin gönderildi.';

  @override
  String get quizSolveReportStoppedMessage =>
      'Şikayetin gönderildi ve quiz durduruldu.';

  @override
  String get reportTypeHarassment => 'Taciz';

  @override
  String get reportTypeInappropriateContent => 'Uygunsuz içerik';

  @override
  String get reportTypeImpersonation => 'Başkasının kimliğine bürünme';

  @override
  String get reportTypeFakeAccount => 'Sahte hesap';

  @override
  String get reportTypeSpam => 'Spam';

  @override
  String get reportTypeScam => 'Dolandırıcılık';

  @override
  String get reportTypeHateSpeech => 'Nefret söylemi';

  @override
  String get reportTypeOther => 'Diğer';

  @override
  String get notImplementedMessage => 'Henüz eklenmedi';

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
  String get browseDistanceFilterLabel => 'Mesafe';

  @override
  String browseDistanceValueKm(int km) {
    return '$km km';
  }

  @override
  String browseDistanceRangeValue(int min, int max) {
    return '$min-$max km';
  }

  @override
  String get browseAgeFilterLabel => 'Yaş';

  @override
  String get browseQuizLanguagesFilterLabel => 'Quiz Dilleri';

  @override
  String get browseQuizLanguagesAll => 'Türkçe + İngilizce';

  @override
  String browseAgeValueYears(int age) {
    return '$age';
  }

  @override
  String browseAgeRangeValue(int min, int max) {
    return '$min-$max';
  }

  @override
  String get browseFilterDoneAction => 'Tamam';

  @override
  String get browseInterestsLabel => 'İlgi alanları';

  @override
  String browseHeightValue(int height) {
    return '$height cm';
  }

  @override
  String browseSolveQuizAction(String name) {
    return '$name adlı kişinin quizini çöz';
  }

  @override
  String get browseTryNextPersonAction => 'Sıradaki kişiyi dene';

  @override
  String get browseSolveQuizShortAction => 'Quiz\'i Çöz';

  @override
  String get browseNextAction => 'Sonraki';

  @override
  String browseDistanceAwayLabel(int km) {
    return '$km km uzaklıkta';
  }

  @override
  String quizSolvePageTitle(String name) {
    return '$name adlı kişinin quizi';
  }

  @override
  String quizSolveQuestionCounter(int current, int total) {
    return '$total sorudan $current.';
  }

  @override
  String get quizSolveSubmitAction => 'Cevapları gönder';

  @override
  String get quizSolveDoneAction => 'Tamam';

  @override
  String get quizSolveRetryAction => 'Tekrar dene';

  @override
  String quizSolveMessageAction(String name) {
    return '$name\'a mesaj gönder';
  }

  @override
  String get quizSolveKeepSolvingAction => 'Quiz çözmeye devam et';

  @override
  String get quizSolvePassedTitle => 'Eşleştiniz!';

  @override
  String quizSolveFailedMessage(String name, int remaining) {
    return '$name\'nin quizinde başarısız oldun. Fakat $remaining doğru daha yaparsan başarabilirsin. Tekrar denemek ister misin?';
  }

  @override
  String quizSolveScoreSummary(int score, int total, int threshold) {
    return '$total sorudan $score doğru — eşleşmek için $threshold gerekiyor';
  }

  @override
  String get quizSolveAttemptPendingMessage =>
      'Bu kişinin cevap vermesini bekleyen bir denemen zaten var.';

  @override
  String get quizSolveMaxAttemptsMessage =>
      'Bu kişinin quizi için tüm deneme hakların doldu.';

  @override
  String get quizSolveCooldownMessage =>
      'Bu kişinin quizini daha sonra tekrar deneyebilirsin.';

  @override
  String get quizSolveAlreadyMatchedMessage =>
      'Bu kişiyle zaten eşleştin — Sohbet\'e bak.';

  @override
  String get quizSolveQuizUnavailableMessage => 'Bu quiz artık mevcut değil.';

  @override
  String get quizSolveExitConfirmTitle => 'Quizden çıkmak istiyor musun?';

  @override
  String get quizSolveExitConfirmBody =>
      'Şimdi çıkarsan bu çözme hakkını kaybedeceksin ve denemen başarısız sayılacak.';

  @override
  String get quizSolveExitConfirmAction => 'Çık ve hakkımı kullan';

  @override
  String get locationPickerTitle => 'Neredesin?';

  @override
  String get locationSearchHint => 'Bir yer ara...';

  @override
  String get useCurrentLocationAction => 'Mevcut konumumu kullan';

  @override
  String get confirmLocationAction => 'Konumu onayla';

  @override
  String get resolvingLocationLabel => 'Konum bulunuyor...';

  @override
  String get locationPermissionDeniedMessage =>
      'Bunun için konum izni gerekiyor. Lütfen cihaz ayarlarından izin ver.';

  @override
  String get locationServicesDisabledMessage =>
      'Bu cihazda konum servisleri kapalı.';

  @override
  String get notNowAction => 'Şimdi değil';

  @override
  String get paywallUnavailableMessage =>
      'Planlar şu anda kullanılamıyor — daha sonra tekrar dene.';

  @override
  String get restorePurchasesAction => 'Satın alımı geri yükle';

  @override
  String get subscriptionRenewalNote =>
      'Otomatik yenilenir • İstediğin zaman iptal et';

  @override
  String get planMonthlyTitle => '1 Ay';

  @override
  String planMonthlyPriceLabel(String price) {
    return '$price / ay';
  }

  @override
  String get planSemiAnnualTitle => '6 Ay';

  @override
  String planSemiAnnualPriceLabel(String price) {
    return '$price / 6 ay';
  }

  @override
  String get planSemiAnnualBadge => '%33 TASARRUF';

  @override
  String get planAnnualTitle => '12 Ay';

  @override
  String planAnnualPriceLabel(String price) {
    return '$price / yıl';
  }

  @override
  String get planAnnualBadge => '%50 TASARRUF';

  @override
  String get subscribeAction => 'Abone Ol';

  @override
  String get changePlanAction => 'Tarifemi Değiştir';

  @override
  String get photoPaywallTapToUnlock => 'Görmek için tıklayın';

  @override
  String photoPaywallTitle(String name) {
    return '$name Adlı Kişinin Fotoğraflarını Gör';
  }

  @override
  String get photoPaywallSubtitle =>
      'Keşfettiğin herkesin tüm fotoğraflarını abonelikle aç — quiz çözmene gerek yok.';

  @override
  String get photoPaywallBenefit1 => 'Quiz çözmeden tüm fotoğrafları gör';

  @override
  String get photoPaywallBenefit2 => 'Sınırsız profil önizleme';

  @override
  String get candidatePhotosUnderVerificationTitle =>
      'Fotoğraflar doğrulama aşamasında';

  @override
  String get candidatePhotosUnderVerificationSubtitle =>
      'Fotoğrafları henüz görünür değil — onaylandığında tekrar kontrol et.';

  @override
  String get dailyLimitPaywallTitle => 'Günlük Quiz Hakların Bitti';

  @override
  String dailyLimitPaywallSubtitle(int limit) {
    return 'Bugünkü $limit ücretsiz quiz çözme hakkını kullandın. Sınırsız çözmek için Premium\'a geç.';
  }

  @override
  String get dailyLimitTodayLabel => 'Bugün';

  @override
  String dailyLimitUsedCount(int used, int limit) {
    return '$used / $limit kullanıldı';
  }

  @override
  String dailyLimitResetCountdown(String time) {
    return 'Yeni hakların $time içinde yenilenecek';
  }

  @override
  String get dailyLimitBuyCreditsPrompt =>
      'Sadece birkaç hak daha mı lazım? Quiz hakkı satın al';

  @override
  String get retryPaywallTitle => 'Bu Quizi Geçemedin';

  @override
  String retryPaywallSubtitle(
    int score,
    int total,
    String name,
    int threshold,
  ) {
    return '$name adlı kişinin quizinde $total sorudan $score tanesini doğru yaptın; geçmek için en az $threshold/$total gerekiyor. Tekrar denemek için aşağıdaki seçeneklerden birini kullan.';
  }

  @override
  String get retryBuyCreditsPrompt =>
      'Sadece bu kişi mi? Tek seferlik tekrar hakkı satın al';

  @override
  String get premiumPaywallTitle => 'Premium\'a Geç';

  @override
  String get premiumPaywallSubtitle =>
      'Sınırsız quiz çöz, quiz çözmeden herkesin fotoğrafını gör, sınırsız tekrar deneme hakkı kazan.';

  @override
  String get premiumHeroTagline => 'Daha fazla görünürlük, daha az bekleme';

  @override
  String get premiumBenefitUnlimitedSolve => 'Sınırsız quiz çözme';

  @override
  String get premiumBenefitUnlimitedRetries =>
      'Herkesle bir ekstra tekrar deneme hakkı';

  @override
  String get quizCreditsPaywallTitle => 'Quiz Hakkı Satın Al';

  @override
  String get quizCreditsPaywallSubtitle =>
      'Günlük hakların bitti mi? Abone olmadan istediğin kadar quiz hakkı satın al — asla süresi dolmaz.';

  @override
  String quizCreditsPlanTitle(num quantity) {
    String _temp0 = intl.Intl.pluralLogic(
      quantity,
      locale: localeName,
      other: '$quantity Quiz Hakkı',
      one: '1 Quiz Hakkı',
    );
    return '$_temp0';
  }

  @override
  String get quizCreditsMostPopular => 'EN POPÜLER';

  @override
  String get quizCreditsOneTimeNote =>
      'Tek seferlik satın alım, abonelik değildir';

  @override
  String get purchaseAction => 'Satın Al';

  @override
  String get retryCreditsPaywallTitle => 'Tekrar Hakkı Satın Al';

  @override
  String get retryCreditsPaywallSubtitle =>
      'Geçemediğin kişileri tekrar denemek mi istiyorsun? Abone olmadan tekrar hakkı satın al — asla süresi dolmaz.';

  @override
  String retryCreditsPlanTitle(num quantity) {
    String _temp0 = intl.Intl.pluralLogic(
      quantity,
      locale: localeName,
      other: '$quantity Tekrar Hakkı',
      one: '1 Tekrar Hakkı',
    );
    return '$_temp0';
  }

  @override
  String get profilePremiumSectionTitle => 'Premium';

  @override
  String get profilePremiumActiveLabel => 'Premium aktif';

  @override
  String get profilePremiumRowSubtitle => 'Reklamsız, sınırsız oyun deneyimi';

  @override
  String profileQuizCreditsBalance(int count) {
    return '$count quiz hakkın var';
  }

  @override
  String profileRetryCreditsBalance(int count) {
    return '$count tekrar hakkın var';
  }
}
