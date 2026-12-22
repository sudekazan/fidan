# Uygulama engelleme ve Crashlytics: kurulum adımları

## 1. Engelleme: Xcode'da 3 eklenti hedefi

Ana uygulamanın kodu hazır (`ios/Runner/AppDelegate.swift`, kanal `fidan/app_blocking`) ve
`Runner.entitlements` dosyasına Family Controls ile App Group (`group.com.sudekazan.fidan`)
eklendi. Eklentilerin kodu `ios/BlockingExtensions/` altında bekliyor.

`ios/Runner.xcworkspace` dosyasını Xcode'da aç ve her biri için **File > New > Target**:

| Şablon | Ürün adı (Product Name) |
| --- | --- |
| Device Activity Monitor Extension | `FidanActivityMonitor` |
| Shield Configuration Extension | `FidanShieldConfiguration` |
| Shield Action Extension | `FidanShieldAction` |

Her hedef için:

1. Team: kendi takımın. Embed in Application: Runner. "Activate scheme" sorusuna **Cancel** de
   (Runner şeması kalsın).
2. **Minimum Deployments: iOS 16.0**.
3. **Signing & Capabilities > + Capability**: **Family Controls** ve **App Groups**;
   App Groups'ta `group.com.sudekazan.fidan` kutusunu işaretle.
4. Runner hedefinde de **Signing & Capabilities**'te Family Controls ve App Groups'un
   göründüğünü, grubun işaretli olduğunu kontrol et.

Hedefleri ekleyince bana "ekledim" de: Xcode'un oluşturduğu şablon dosyalarını
`ios/BlockingExtensions/` altındaki kodla ben değiştiririm ve derlemeyi denerim.

İsteğe bağlı: engel ekranında simge görünsün istersen `FidanShieldConfiguration`
hedefinin Assets'ine `ShieldIcon` adında bir görsel ekle.

## 2. Engelleme: Apple izni

- Geliştirme izni herkese açık: kendi iPhone'unda Xcode'dan çalıştırınca engelleme çalışır.
  Engelleme simülatörde çalışmaz; gerçek cihaz gerekir.
- TestFlight ve App Store için **Family Controls (Distribution)** izni gerekiyor:
  developer.apple.com > Account > "Family Controls" istek formu. Ana uygulama ve 3 eklenti
  için ayrı ayrı istemen gerekebilir (bundle ID'ler:
  `com.sudekazan.fidan`, `com.sudekazan.fidan.FidanActivityMonitor`,
  `com.sudekazan.fidan.FidanShieldConfiguration`, `com.sudekazan.fidan.FidanShieldAction`).
- Özellik geliştirme derlemesinde her zaman görünür. Yayın derlemesinde yalnızca sunucuda
  `CONFIG_BLOCKING_ENABLED=true` olunca görünür; izin gelmeden açma.

## 3. Crashlytics

1. console.firebase.google.com'da bir proje aç (Analytics gerekmez).
2. Projede:

   ```bash
   dart pub global activate flutterfire_cli
   ```

   ```bash
   flutterfire configure --platforms=ios
   ```

   iOS uygulamasını `com.sudekazan.fidan` ile seç. Komut `GoogleService-Info.plist`
   dosyasını Runner'a ekler ve `lib/firebase_options.dart` üretir. Crashlytics'in
   dSYM yükleme adımını sorarsa **evet** de.
3. `GoogleService-Info.plist`, `firebase_options.dart` ve `firebase.json` `.gitignore`'da;
   repoya girmez.
4. Uygulama bu dosya yoksa da çalışır; yalnızca rapor gönderilmez. Geliştirme
   derlemesinde rapor hiç gönderilmez.
