# TestFlight adımları

Aşağıdakiler Apple hesabı gerektirdiği için Sude yapar. Yayın arşivi 26 Aralık 2026'da imzasız olarak derlendi (1.0.0+1): simge, gizlilik bildirimi ve engellemenin dışarıda kaldığı kontrol edildi. İmzalama ve yükleme denenmedi.

## Bu sürümde ne var, ne yok

| Özellik | Durum |
|---|---|
| Zamanlayıcı, çiftlik, istatistik, rozetler, kilit ekranı kartı | Çalışır, anahtar gerekmez |
| Uygulama engelleme | Sunucudaki anahtar 26 Aralık 2026'da açıldı. Yalnızca `FIDAN_API_URL` ile derlenen sürümde görünür (aşağıda) |
| Hesap, yedekleme, odak koçu | Sunucu yayında (26 Aralık 2026). `FIDAN_API_URL` ile derleyince hesap ve yedekleme açılır; koç kapalı, sunucuda `CONFIG_COACH_ENABLED` ve `ANTHROPIC_API_KEY` ister |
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

Sunucuya bağlı sürüm (hesap ve yedekleme görünür, engelleme sunucudaki anahtarla açılır):

```bash
flutter build ipa --release --dart-define=FIDAN_API_URL=https://fidan-api.sudenurkazan.com.tr
```

RevenueCat gibi öbür anahtarlar da hazır olunca hepsi `env/prod.json` dosyasından verilir (git'e girmez):

```bash
flutter build ipa --release --dart-define-from-file=env/prod.json
```

Komut en sonda "dağıtım sertifikası yok" derse sorun değil, arşiv yine oluşur. 3. adımda Xcode sertifikayı kendisi hazırlar.

Eklentilerin pakete girdiğini kontrol et. Listede dört dosya görünmeli: `FidanLiveActivityExtension`, `FidanActivityMonitor`, `FidanShieldAction`, `FidanShieldConfiguration`:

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

## Engellemeyi açmak

Family Controls (Distribution) izni 26 Aralık 2026'da Apple hesabında "Assigned" göründü, engelleme eklentileri yayın sürümüne eklendi. İznin dört paket kimliğini de kapsadığı, 3. adımdaki **Distribute** imzalamasında kesinleşir. Orada "Family Controls" ile ilgili hata çıkarsa hatada adı geçen kimlik için [Identifiers](https://developer.apple.com/account/resources/identifiers/list) > kimlik > **Capability Requests** sekmesinden başvur.

1. Uygulamayı 2. adımdaki `FIDAN_API_URL` komutuyla derle. Engellemeyi yayında açan anahtar sunucudan gelir; sunucu yoksa özellik görünmez.
2. Bu sürümü TestFlight'a yükle.
3. Sunucudaki anahtar açık (kapatmak için `sunucu` reposunda `compose.yml` içindeki `CONFIG_BLOCKING_ENABLED` değerini `"false"` yapıp `main`'e gönder). Uygulamayı aç, ana ekran açılınca Profil'e bak ve kendi iPhone'unda dene: uygulama seç, seans başlat, seçilen uygulama açılmamalı; seans bitince açılmalı.
