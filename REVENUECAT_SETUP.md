# RevenueCat / In-App Satın Alma Kurulumu

Bu belge, uygulamadaki Premium/Paywall kodunun ihtiyaç duyduğu RevenueCat, App
Store Connect ve Google Play Console kurulumunu adım adım anlatır.

**Kod tarafında sabit olarak beklenen (değiştirmek istersen kodda da
güncellenmesi gerekir):**

| Ne | Değer |
|---|---|
| Bundle ID / Package name | `com.softrick.quizmeet` |
| RevenueCat Entitlement kimliği | `TriviaMeet Premium` (harfi harfine böyle, boşluklu — dashboard'da nasıl girildiyse kod da onu bekliyor) |
| Offering'ler (3 ayrı offering, tek "default" değil) | `premium`, `quiz_credit`, `retry_credit` (identifier'lar harfi harfine böyle) |
| `premium` offering'indeki paket tipleri | `Monthly`, `Six Month`, `Annual` |
| `quiz_credit` offering'indeki **custom identifier**'lar | `quiz_credit_1`, `quiz_credit_5`, `quiz_credit_10` (tekil "credit", harfi harfine böyle) |
| `retry_credit` offering'indeki **custom identifier**'lar | `retry_credit_1`, `retry_credit_5`, `retry_credit_10` (tekil "credit", harfi harfine böyle) |
| API key'lerin konacağı yer | `env.json` → `REVENUECAT_API_KEY_IOS` ve `REVENUECAT_API_KEY_ANDROID` |
| Webhook doğrulama secret'ı | Cloud Functions secret `REVENUECAT_WEBHOOK_AUTH_HEADER` — bkz. §2.3 |

---

## Bölüm 1 — İlk test için (sandbox, yayına almadan)

Amaç: gerçek para harcamadan, kendi cihazında satın alma akışını uçtan uca
test edebilmek.

### 1.1 RevenueCat hesabı ve projesi

1. [app.revenuecat.com](https://app.revenuecat.com) üzerinden hesap oluştur.
2. Proje oluştururken SDK/framework olarak **Flutter**'ı seç — bu, iOS ve
   Android'i aynı projede tek bir "app" olarak kurup **tek bir public API
   key** üretir (eski RevenueCat modelinde her mağaza için ayrı key
   gerekiyordu; Flutter/React Native gibi cross-platform SDK'lar için artık
   tek key yeterli — SDK hangi mağazada çalıştığını kendisi anlıyor). Sana
   sadece bir key gösterdiyse bu normal, eksik bir şey yok.
3. Bu aşamada App Store Connect/Play Console'da henüz ürün olması
   gerekmiyor, sadece proje kaydı yeterli.

### 1.2 API key'i projeye ekle

1. RevenueCat panelinde **Project Settings → API Keys**.
2. iOS ve Android uygulamalarının Public SDK key'lerini kopyala →
   `env.json`'daki `REVENUECAT_API_KEY_IOS` ve
   `REVENUECAT_API_KEY_ANDROID` alanlarına yapıştır.
3. `env.json` gitignored, sadece senin makinende kalıyor — commit'lenmiyor.

> Not: Bu key sandbox/production ayrımı yapmaz, aynı key hem test hem
> gerçek satın almalarda çalışır (RevenueCat makbuzun sandbox mu production
> mu olduğunu kendisi anlıyor). Yayına çıkarken key değiştirmen gerekmiyor.

### 1.3 App Store Connect'te test ürünlerini oluştur (iOS)

Apple, sandbox testi için bile App Store Connect'te app kaydı + IAP ürünleri
olmasını şart koşuyor (App Review'a göndermen gerekmiyor, sadece "Ready to
Submit" durumunda kalabilirler).

1. [App Store Connect](https://appstoreconnect.apple.com) → uygulamanı
   (`com.softrick.quizmeet`) oluştur/aç. Henüz yoksa My Apps → + → New App.
2. **Monetization → Subscriptions**:
   - Yeni bir **Subscription Group** oluştur (ör. "Premium").
   - Bu grubun içine üç auto-renewable subscription ekle:
     - `triviameet_premium_monthly` — aylık.
     - `triviameet_premium_sixmonth` — 6 aylık.
     - `triviameet_premium_annual` — yıllık.
   - Her biri için fiyat, referans adı, en az bir yerelleştirme (TR/EN) ve
     App Store içi açıklama gerekiyor.
3. **Monetization → In-App Purchases** → altı **Consumable** ürün ekle:
   - `triviameet_retry_credit_1` — "1 Tekrar Hakkı".
   - `triviameet_retry_credit_5` — "5 Tekrar Hakkı".
   - `triviameet_retry_credit_10` — "10 Tekrar Hakkı".
   - `triviameet_quiz_credit_1` — "1 Quiz Hakkı".
   - `triviameet_quiz_credit_5` — "5 Quiz Hakkı".
   - `triviameet_quiz_credit_10` — "10 Quiz Hakkı".
   (Ürün ID'leri App Store Connect'te istediğin gibi olabilir — RevenueCat
   tarafında bunları 1.5'teki custom identifier'lara sen eşleştireceksin.)
4. **Users and Access → Sandbox → Testers** altında en az bir sandbox test
   hesabı oluştur (gerçek bir Apple ID olmasın, App Store Connect'in
   ürettiği sahte bir e-posta kullan).

### 1.4 Google Play Console'da test ürünlerini oluştur (Android)

Play Billing'in test edilebilmesi için uygulamanın **en azından Internal
Testing track'ine** bir kere yüklenmiş olması şart (Google'ın kısıtı —
tamamen offline/local test yok).

1. [Play Console](https://play.google.com/console) → uygulamanı
   (`com.softrick.quizmeet`) oluştur/aç.
2. **Release → Testing → Internal testing** altında bir sürüm oluşturup
   (imzalı bir AAB/APK ile) yayınla — bu adım şart, yoksa hiçbir satın alma
   testi çalışmaz.
3. **Monetize → Products → Subscriptions**:
   - Yeni bir subscription ürünü oluştur (ör. `premium`), içine üç
     **base plan** ekle: `monthly`, `sixmonth` ve `annual`.
4. **Monetize → Products → In-app products**:
   - `retry_credit_1`, `retry_credit_5`, `retry_credit_10`, `quiz_credit_1`,
     `quiz_credit_5`, `quiz_credit_10` adlarında altı consumable ürün
     oluştur (Play'de ürün ID'yi doğrudan bu şekilde girebilirsin,
     RevenueCat tarafında ekstra eşleme gerekmez).
5. **Setup → License testing** altına test edecek Google hesaplarının
   e-postalarını ekle — bu hesaplar gerçek para çekilmeden satın alma
   yapabilir.

### 1.5 Ürünleri RevenueCat'te birleştir (Entitlement + 3 Offering)

Kodun okuduğu yapı tam olarak bu — isimler burada birebir eşleşmeli.
`PremiumRepositoryImpl` bir tane "current" offering yerine üç ayrı,
isimle aranan offering bekliyor: `premium`, `quiz_credit`, `retry_credit`.

1. RevenueCat panelinde **Products** sekmesi → App Store Connect'teki ve
   Play Console'daki tüm ürünleri (3 abonelik + 6 consumable, her ürün hem
   iOS hem Android tarafında ayrı product ID'ye sahip olabilir, ya da aynı
   ID'yi iki platformda da kullanabilirsin — RevenueCat ikisini de
   destekler) ekle/içe aktar.
2. **Entitlements** sekmesinde `TriviaMeet Premium` adında bir entitlement oluştur (identifier alanına harfi harfine bunu yaz — kod bu değeri bekliyor), üç
   abonelik ürününü de (aylık + 6 aylık + yıllık, her iki platform) buna
   bağla. `retry_credit_*`/`quiz_credit_*` ürünlerini **hiçbir
   entitlement'a bağlama** — bunlar consumable, entitlement'sız kalmaları
   gerekiyor.
3. **Offerings** sekmesinde **üç ayrı** Offering oluştur (üçü de aynı anda
   var olabilir, "Current" olarak sadece birini işaretlemen gerekmiyor —
   kod her birini kendi identifier'ıyla ayrı ayrı çekiyor):
   - **`premium`** identifier'lı offering → 3 Package:
     - Package type **Monthly** → aylık abonelik ürününü bağla.
     - Package type **Six Month** → 6 aylık abonelik ürününü bağla.
     - Package type **Annual** → yıllık abonelik ürününü bağla.
   - **`quiz_credit`** identifier'lı offering → 3 **Custom** Package:
     - identifier alanına harfi harfine `quiz_credit_1` yaz → 1'lik quiz
       hakkı ürününü bağla.
     - `quiz_credit_5` → 5'lik quiz hakkı ürününü bağla.
     - `quiz_credit_10` → 10'luk quiz hakkı ürününü bağla.
   - **`retry_credit`** identifier'lı offering → 3 **Custom** Package:
     - identifier `retry_credit_1` → 1'lik tekrar hakkı ürününü bağla.
     - `retry_credit_5` → 5'lik tekrar hakkı ürününü bağla.
     - `retry_credit_10` → 10'luk tekrar hakkı ürününü bağla.

### 1.6 Cihazda test et

- **iOS**: gerçek bir cihazda çalıştır (Simulator'da StoreKit satın alma
  akışı güvenilir değil). Xcode → Signing & Capabilities → **In-App
  Purchase** capability'sini ekle (Apple Developer hesabı gerekiyor, bunu
  ben yapamam). Cihazda App Store hesabından çıkış yapıp satın alma
  sırasında sandbox tester ile giriş yap.
- **Android**: Internal testing linkinden uygulamayı yükle (yerel
  `flutter run` ile değil — Play Billing gerçek Play Store kurulumunu
  bekliyor), license tester hesabıyla giriş yapmış olarak test et.
- Uygulamada dört giriş noktasını dene: bulanık fotoğrafa tıkla → aylık
  paywall; günlük 5 quiz hakkını bitir → *rastgele* günlük-limit paywall'ı
  veya quiz-hakkı-satın-al paywall'ı gelir (her ikisini de görmek için
  birkaç kez dene); bir quizde başarısız ol → retry paywall (sonuç
  ekranına gömülü); Profil sekmesinde "Premium" bölümünden de her ikisini
  elle açabilirsin. Satın alma tamamlanınca
  `users/{uid}.isPremium`/`extraRetryCredits`/`extraQuizCredits`
  alanlarının Firestore'da güncellendiğini kontrol et.

---

## Bölüm 2 — Prod için yapman gerekenler

### 2.1 App Store Connect

1. Uygulamanın tüm mağaza bilgilerini doldur (açıklama, ekran görüntüleri,
   gizlilik politikası URL'si, yaş derecelendirmesi, vb.).
2. 1.3'te oluşturduğun abonelik/consumable ürünlerini **"Ready to Submit"**
   durumundan **App Review'a gönderilecek** duruma getir — ilk binary
   gönderiminde IAP'ler otomatik olarak review'a dahil edilir, ayrıca
   App Store Connect'te her ürün için "Submit for Review" gerekebilir.
3. Abonelik gruplarına yerelleştirilmiş "Subscription Terms" ekle (Apple
   bunu zorunlu tutuyor).
4. İlk build'i TestFlight'a yükleyip kendi ekibinle bir tur daha test et.
5. App Review'a gönder.

### 2.2 Google Play Console

1. Store listing'i tamamla (açıklama, grafikler, içerik derecelendirmesi
   anketi, veri güvenliği formu — Play, uygulamanın topladığı veriler için
   bunu zorunlu tutuyor, Firebase/Firestore kullanımını da kapsayacak
   şekilde doldurulmalı).
2. Abonelik/consumable ürünlerini **Active** durumuna getir (draft'tan
   çıkar).
3. Uygulamayı **Production** track'ine (veya önce Closed/Open testing'e)
   yükle.
4. Play'in incelemesini bekle.

### 2.3 RevenueCat

1. Yayına çıkarken API key değişikliği **gerekmiyor** — aynı key sandbox ve
   production makbuzlarını otomatik ayırt ediyor.
2. **Integrations → Apple App Store**: App Store Connect API key'ini
   (Users and Access → Integrations → App Store Connect API'den üretilen
   `.p8` dosyası) RevenueCat'e bağla — bu, RevenueCat'in makbuzları
   doğrulayabilmesi ve sunucu tarafı bildirimleri (App Store Server
   Notifications) alabilmesi için gerekiyor.
3. **Integrations → Google Play**: Play Console'da bir servis hesabı
   (Service Account JSON) oluşturup RevenueCat'e bağla — Android tarafında
   makbuz doğrulama ve gerçek zamanlı abonelik durumu bildirimleri
   (Real-time Developer Notifications) için gerekiyor.
4. **Güvenlik — webhook kurulumu (kod tarafı zaten yazıldı)**: `isPremium`/
   `extraQuizCredits`/`extraRetryCredits` artık client tarafından hiç
   yazılamıyor — `firestore.rules`'ta `users/{uid}` için bu üç alan client
   yazmalarından tamamen kilitli, tek yazan taraf `functions/src/index.ts`
   içindeki `revenueCatWebhook` (Admin SDK ile, kurallardan muaf). Bu
   fonksiyon deploy edilip RevenueCat dashboard'a bağlanmadan gerçek satın
   almalar hiçbir zaman bu alanları güncellemez, yani bunu atlarsan premium
   ve krediler prod'da hiç açılmaz. Kurulum adımları:
   - Fonksiyonu deploy et: `firebase deploy --only functions:revenueCatWebhook`
     (veya tüm fonksiyonları: `firebase deploy --only functions`).
   - Rastgele, uzun bir secret string üret (ör. `openssl rand -hex 32`) ve
     Cloud Functions secret olarak kaydet:
     `firebase functions:secrets:set REVENUECAT_WEBHOOK_AUTH_HEADER`
     (komut senden değeri interaktif olarak isteyecek).
   - Deploy sonrası Firebase Console → Functions'tan `revenueCatWebhook`
     fonksiyonunun **Trigger URL**'sini kopyala (`https://.../revenueCatWebhook`
     formatında).
   - RevenueCat panelinde **Integrations → Webhooks** → "Add webhook":
     - **Webhook URL**: yukarıda kopyaladığın Trigger URL.
     - **Authorization header value**: `firebase functions:secrets:set`
       ile kaydettiğin secret string ile **birebir aynısı** (webhook, bu
       değeri `Authorization` header'ında gönderiyor; fonksiyon bunu secret
       değeriyle karşılaştırıp eşleşmiyorsa 401 döndürüyor).
     - Event türlerini kısıtlamana gerek yok, hepsini gönder — fonksiyon
       zaten sadece ilgilendiği event tiplerini (`INITIAL_PURCHASE`,
       `RENEWAL`, `UNCANCELLATION`, `PRODUCT_CHANGE`, `TRANSFER`,
       `NON_RENEWING_PURCHASE`, `EXPIRATION`) işliyor, gerisini yok sayıyor.
   - `firestore.rules`'ı da deploy et (bu değişikliği içeriyor):
     `firebase deploy --only firestore:rules`.
   - Test için RevenueCat dashboard'ında webhook satırının yanındaki "Send
     test event" ile bir deneme isteği gönderip 200 döndüğünü doğrula, ya
     da sandbox'ta gerçek bir satın alma yapıp birkaç saniye içinde
     `users/{uid}.isPremium`/`extraQuizCredits`/`extraRetryCredits`
     alanlarının Firestore Console'da güncellendiğini kontrol et.
5. Yayın sonrası **Charts/Overview**'dan gerçek satın almaları izleyebilir,
   **Customers** sekmesinden tek tek kullanıcı bazında entitlement
   durumunu sorgulayabilirsin.

---

## Hızlı kontrol listesi

- [ ] RevenueCat projesi (Flutter seçildi, tek proje iOS+Android'i kapsıyor)
- [ ] `env.json`'a gerçek `REVENUECAT_API_KEY_IOS` ve
      `REVENUECAT_API_KEY_ANDROID`
- [ ] App Store Connect: 3 abonelik + 6 consumable ürün, sandbox tester
- [ ] Play Console: internal testing'e yüklü build, 1 subscription (3 base
      plan) + 6 consumable ürün, license tester
- [ ] RevenueCat: `TriviaMeet Premium` entitlement (3 abonelik ürününe bağlı), 3 ayrı
      offering — `premium` (Monthly+SixMonth+Annual), `quiz_credit`
      (`quiz_credit_1/5/10` custom package'ları), `retry_credit`
      (`retry_credit_1/5/10` custom package'ları)
- [ ] Cihazda uçtan uca test (4 paywall da denendi, Profil'den de açılabildi)
- [x] Kod: `isPremium`/`extraQuizCredits`/`extraRetryCredits` client'tan
      yazılamıyor (`firestore.rules`), sadece `revenueCatWebhook` Cloud
      Function yazıyor — bkz. §2.3.4
- [ ] `revenueCatWebhook` deploy edildi (`firebase deploy --only functions`)
- [ ] `REVENUECAT_WEBHOOK_AUTH_HEADER` secret'ı set edildi
      (`firebase functions:secrets:set REVENUECAT_WEBHOOK_AUTH_HEADER`)
- [ ] RevenueCat dashboard → Integrations → Webhooks: URL + Authorization
      header değeri (yukarıdaki secret ile birebir aynı) girildi, test
      event 200 döndü
- [ ] `firestore.rules` deploy edildi (`firebase deploy --only firestore:rules`)
- [ ] Prod: mağaza listeleme bilgileri tamamlandı, ürünler Active/Review'da
- [ ] Prod: RevenueCat App Store Connect + Play servis hesabı entegrasyonu
