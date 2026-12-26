# TestFlight adımları

Aşağıdakiler Apple hesabı gerektirdiği için Sude yapar. Yayın arşivi 26 Aralık 2026'da imzasız olarak derlendi (1.0.0+1): simge, gizlilik bildirimi ve engellemenin dışarıda kaldığı kontrol edildi. İmzalama ve yükleme denenmedi.

## Bu sürümde ne var, ne yok

| Özellik | Durum |
|---|---|
| Zamanlayıcı, çiftlik, istatistik, rozetler, kilit ekranı kartı | Çalışır, anahtar gerekmez |
| Uygulama engelleme | Kapalı. Apple'ın dağıtım izni gerekir (aşağıda) |
| Hesap, yedekleme, odak koçu | Sunucu kurulup `FIDAN_API_URL` verilince açılır |
| Pro satın alma | `REVENUECAT_IOS_KEY` ve sunucu gerekir ([pro-kurulum.md](pro-kurulum.md)) |
| Çökme raporu | `GoogleService-Info.plist` eklenince açılır ([kurulum](engelleme-ve-crashlytics-kurulum.md)) |

## 1. Uygulama kaydını aç (bir kez)

1. [App Store Connect](https://appstoreconnect.apple.com) > Uygulamalar > **+** > Yeni Uygulama.
2. Platform iOS, birincil dil English (U.S.), paket kimliği `com.sudekazan.fidan`.
3. Ad: `Fidan: Focus Timer & Farm`. SKU (yalnızca senin gördüğün takip kodu) alanını doldur.
4. Kayıt açılınca Türkçe dilini ekle ve metinleri gir:

| Dil | Ad | Alt başlık |
|---|---|---|
| English (U.S.) | Fidan: Focus Timer & Farm | Pomodoro for study and work |
| Türkçe | Fidan: Odak ve Pomodoro | Odaklan, çiftliğin büyüsün |

Paket kimliği listede yoksa önce 2. adımdaki Xcode kontrolünü yap; Xcode onu Apple'a kaydeder.

## 2. Derle

Diskte en az 10 GB boş yer olsun. Xcode'da Runner hedefinin **Signing & Capabilities** sayfasında hata olmadığına bak.

Anahtarsız ilk sürüm:

```bash
flutter build ipa --release
```

Sunucu ve anahtarlar hazır olunca (`env/prod.json` git'e girmez):

```bash
flutter build ipa --release --dart-define-from-file=env/prod.json
```

Komut en sonda "dağıtım sertifikası yok" derse sorun değil, arşiv yine oluşur. 3. adımda Xcode sertifikayı kendisi hazırlar.

Engellemenin gerçekten dışarıda kaldığını kontrol et. Listede yalnızca `FidanLiveActivityExtension.appex` görünmeli:

```bash
ls build/ios/archive/Runner.xcarchive/Products/Applications/Runner.app/PlugIns
```

## 3. Yükle

```bash
open build/ios/archive/Runner.xcarchive
```

1. Açılan pencerede **Distribute App** > **App Store Connect** > **Distribute**.
2. Şifreleme sorusu çıkarsa: uygulama yalnızca iOS'un kendi HTTPS bağlantısını kullanır, kendi şifrelemesi yoktur.
3. Aynı sürümden ikinci kez yüklerken `pubspec.yaml` içindeki `+1` sayısını artır.

## 4. Testçileri ekle

1. **İç test:** Kendin ve ekibin. Apple incelemesi yok, yükleme işlenince hemen kurulur. Önce bununla kendi iPhone ve iPad'inde dene.
2. **Dış test:** 10–20 arkadaş, en az 1 hafta. İlk sürüm Apple'ın kısa incelemesinden geçer.

## 5. Neye bakılacak

- [ ] 25 dakikalık seans ekran kilitliyken zamanında biter, ürünler hazır olur
- [ ] Seans sırasında başka uygulamaya geçip 1 dakikadan uzun kalınca seans sürer, uyarı bildirimi gelmez
- [ ] Ekranı kilitlemek seansı bozmaz, uyarı bildirimi gelmez; kilit ekranı kartı doğru süreyi gösterir
- [ ] Seans sırasında uygulama kapatılıp açılınca kaldığı yerden sürer
- [ ] Bitiş bildirimi izin varken gelir, izin yokken uygulama sorunsuz çalışır
- [ ] Çiftlik haritası takılmadan kayar, telefon ısınmaz
- [ ] iPad: yatay, dikey ve bölünmüş ekran
- [ ] VoiceOver ile "Çiftlik listesi"nden toplama ve ekme
- [ ] Yazı boyutu en büyükken hiçbir metin kesilmez
- [ ] Hareketi Azalt açıkken çiftlik durur

## Apple'ın engelleme izni gelince

İzin [Family Controls (Distribution)](https://developer.apple.com/contact/request/family-controls-distribution) sayfasından dört paket kimliği için istenir: `com.sudekazan.fidan`, `.FidanActivityMonitor`, `.FidanShieldAction`, `.FidanShieldConfiguration`.

Önce sunucu kurulmuş ve uygulama `FIDAN_API_URL` ile derlenmiş olmalı: engellemeyi yayında açan anahtar sunucudan gelir. Sunucu yoksa izin gelse de özellik görünmez.

Geldikten sonra Xcode'da Runner hedefinin **Release** ayarlarında:

1. `CODE_SIGN_ENTITLEMENTS` değerini `Runner/Runner.entitlements` yap.
2. `EXCLUDED_SOURCE_FILE_NAMES` satırlarını kaldır.
3. Yeni sürümü yükle, sonra sunucuda `CONFIG_BLOCKING_ENABLED` anahtarını aç. Anahtar izinden önce açılırsa özellik görünür ama çalışmaz.
