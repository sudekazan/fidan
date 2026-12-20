# Live Activity eklentisi (FidanLiveActivity)

Bu klasördeki Swift dosyaları ve görseller, Xcode'da eklenti hedefi
oluşturulunca o hedefin klasörüne taşınır. Uygulama tarafı (kanal,
`FocusActivityAttributes`) `Runner/AppDelegate.swift` içinde hazır.

## Xcode'da yapılacaklar (bir kez)

1. `ios/Runner.xcworkspace` dosyasını Xcode'da aç.
2. File › New › Target… › iOS › **Widget Extension** › Next.
   - Product Name: `FidanLiveActivity`
   - **Include Live Activity**: işaretli
   - Include Configuration App Intent (ve varsa Include Control): işaretsiz
   - Team: kendi takımın · Finish
   - "Activate scheme?" sorusunda **Cancel** (Runner şeması kalsın).
3. FidanLiveActivity hedefi › General › Minimum Deployments: **iOS 16.1**.
   Bundle Identifier `com.sudekazan.fidan.FidanLiveActivity` olmalı.
4. Runner hedefi › Build Phases: **Embed Foundation Extensions** adımını
   **Thin Binary** (Run Script) adımının üstüne sürükle. (Yapmazsan Flutter
   derlemesi "Cycle inside Runner" hatası verir.)
5. Bitince Claude'a haber ver: şablon dosyalar bu klasördekilerle
   değiştirilir ve derleme denenir.

App Group gerekmez: kart verisi ActivityKit ile doğrudan gider.

## Görseller

`Assets.xcassets` içindeki ağaç resimleri üretilir, elle düzenlenmez:

    flutter test tool/render_live_activity_art.dart
