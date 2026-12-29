# Fidan

Odaklandıkça çiftliği büyüyen bir Pomodoro uygulaması: her odak seansı ekinleri, ağaçları ve hayvanları ilerletir.

**Durum:** Geliştiriliyor, App Store'da henüz yok. Önce iPhone ve iPad için çıkacak. Diller: İngilizce ve Türkçe.
**Bağlantı:** App Store sayfası yayınla birlikte eklenecek. [Gizlilik politikası](https://sudenurkazan.com.tr/fidan/privacy.html) · [Kullanım koşulları](https://sudenurkazan.com.tr/fidan/terms.html)

| Odak | Seans | Çiftlik |
|---|---|---|
| <img src="docs/gorseller/odak.png" width="240" alt="Süre seçilen odak ekranı"> | <img src="docs/gorseller/seans.png" width="240" alt="Süren odak seansı ve geri sayım"> | <img src="docs/gorseller/ciftlik.png" width="240" alt="Tarlaları, ağaçları ve hayvanları olan çiftlik"> |

Görseller uygulamanın gerçek ekranlarından, örnek bir çiftlikle üretildi (`flutter test tool/render_readme_screens.dart`).

## Mimari

```mermaid
flowchart LR
  UI["Ekranlar<br/>lib/features"] --> RP["Riverpod<br/>denetleyiciler"]
  RP --> RULES["Oyun kuralları<br/>lib/core/rules"]
  RP --> REPO["Depolar<br/>lib/data/repositories"]
  REPO --> DB[("Cihazdaki veritabanı<br/>drift / SQLite")]
  RP --> SYNC["Yedekleme<br/>sync_service.dart"]
  SYNC --> DB
  SYNC <--> API["Fidan sunucusu<br/>ayrı repo"]
  RP <--> IOS["Swift eklentileri<br/>kilit ekranı kartı, uygulama engelleme"]
```

## Üç zor karar

1. **Sayaç saniye saymaz.** Uygulama kapanınca çalışan bir sayaç da durur. Bu yüzden seansın başlangıç anı ve planlanan süresi saklanır, kalan süre her seferinde `bitiş − şimdi` ile bulunur. Uygulama yeniden açılınca seans veritabanından geri yüklenir. Kod: [`focus_timer.dart`](lib/features/timer/focus_timer.dart), [`focus_controller.dart`](lib/features/timer/focus_controller.dart).
2. **Önce cihaz, sonra sunucu.** Uygulama internetsiz ve hesapsız çalışır; değişiklikler bir sırada birikir, yedeklemede gönderilir. Aynı kayıt iki yerde değiştiyse yeni olan kazanır. İlk eşitlemede coin, seviye ve çiftlikte puanı yüksek olan taraf kazanır; böylece yeni telefondaki küçük çiftlik eskisini ezmez. Kod: [`sync_service.dart`](lib/features/account/sync_service.dart).
3. **Çiftlik çizimleri hazır görüntüye çevrilir.** Yüzlerce başağı her karede yeniden çizmek yerine her çizim bir kez görüntüye dönüştürülür, haritaya o basılır. Kod: [`farm_sprites.dart`](lib/features/farm/farm_sprites.dart).

## Kurulum

Flutter 3.50.3 ile geliştiriliyor. iOS için Xcode gerekir, en düşük sürüm iOS 16.0.

```bash
flutter pub get
flutter run
```

Anahtarsız derlemede zamanlayıcı, çiftlik ve istatistik çalışır. Diğer özellikler `--dart-define` ile açılır:

| Değer | Açtığı özellik |
|---|---|
| `FIDAN_API_URL` | Hesap, yedekleme ve uzaktan ayarlar |
| `REVENUECAT_IOS_KEY` | Pro satın alma (sunucu da gerekir) |
| `TELEMETRYDECK_APP_ID`, `TELEMETRYDECK_NAMESPACE` | Kullanım ölçümü |

## Testler

```bash
flutter analyze
flutter test
```

29 Aralık 2026'da 282 test geçti. Zamanlayıcı, oyun kuralları, veritabanı, yedekleme ve ekranlar test edilir; çiftlik haritası kayıtlı görüntülerle karşılaştırılır. Aynı iki komut her PR'da GitHub Actions'ta da çalışır.

## Bilinen sınırlar

- Süre telefonun saatine dayanır; saat elle değiştirilirse seans da kayar.
- Gerçek cihazda çalışan otomatik test yok. Swift eklentileri CI'da derlenmez.
- Uygulama engelleme simülatörde çalışmaz, gerçek iPhone ister.
- Ses dosyaları henüz eklenmedi, bu yüzden ses seçenekleri görünmez.
- Android klasörü duruyor ama ilk sürüm yalnızca iOS için.

## Yapay zekâ kullanımı

Bu projenin kodu Claude (Claude Code) ile birlikte yazıldı; commit'lerdeki `Co-Authored-By` satırları bunu gösterir. Ürün kararları Sude'ye ait. Claude'a verilen kurallar ve alınan kararlar [`CLAUDE.md`](CLAUDE.md) dosyasında.
