# Fidan

Flutter ile iOS odak / Pomodoro uygulaması: odaklandıkça ağaç büyür, seanslar orman olur. Önce yalnızca App Store (iPhone + iPad); Android kodu hazır kalır. Ana dil İngilizce, Türkçe ikinci dil.

## Belge
Tüm ürün kararları `docs/fidan-yapim-belgesi.md` içinde. Belge yalnızca yerelde durur, git'e eklenmez (repo herkese açık). Baştan okuma; işe göre ilgili başlığa `grep -n "^#"` ile bulup yalnızca o bölümü oku:
- Ekranlar, akışlar, oyunlaştırma (coin, seri, seviye, rozet), istatistik: "1. Ürün ve tasarım gereksinimleri"
- Paketler, klasör yapısı, veri modeli, sunucu API: "Teknik mimari ve veri modeli"
- Aşamalar ve sıradaki iş: "Yapılacaklar listesi", "Kabul kriterleri"
- Ağaç SVG'leri: EK A · animasyonlar: EK B · orman yerleşimi: EK C · ekran ölçüleri: EK D · İngilizce metinler: EK E

Belgede olmayan bir şeyi icat etme, sor.

## Kod düzeni
- `lib/core/` tema (`theme/`), router, uygulama kökü · `lib/data/database/` drift tabloları · `lib/features/<özellik>/` · `lib/l10n/` ARB dosyaları
- Material paketi bu Flutter sürümünde `package:material_ui/material_ui.dart`.
- Renkler `context.colors` (FidanColors), metinler `context.l10n` üzerinden; koda renk kodu ve kullanıcı metni yazılmaz.
- Zamanlayıcı saniye saymaz: `lib/features/timer/focus_timer.dart`, her hesap `bitiş − şimdi`.

## Komutlar
- Tablo değişince: `dart run build_runner build`
- ARB değişince: `flutter gen-l10n`
- Belgedeki SVG'ler değişince: `python3 tool/gen_art.py docs/fidan-yapim-belgesi.md && dart format lib/features/forest/art`
- Haritanın görünümü bilerek değişince: `flutter test --update-goldens test/features/farm/farm_scene_picture_test.dart`

## Git
- Her değişiklikten sonra commit at ve `git push` yap (Sude onayladı).

## Son kararlar
- 2026-12-20: Bundle ID `com.sudekazan.fidan`; en düşük iOS 16.0.
- 2026-12-20: Riverpod elle yazılır (riverpod_generator yok); kod üretimi yalnızca drift için. Kimlikler için `uuid` paketi.
- 2026-12-20: Nunito değişken yazı tipi `assets/fonts/` altında (OFL).
- 2026-12-20: Ağaç türü kimlikleri: cam, zeytin, cinar, ihlamur, sedir, mese, kiraz, erguvan.
- 2026-12-20: Yapım belgesi herkese açık repoya konmaz; `.gitignore`'da, yalnızca yerelde.
- 2026-12-20: Belgede tek dili olan metinlerin eksik dilini Claude yazar; her aşama sonunda yeni metinlerin listesi Sude'ye gösterilir.
- 2026-12-20: Başlangıç etiketleri: Study/Ders, Work/İş, Reading/Okuma.
- 2026-12-20: Rozet adı Early Bird (Erkenci).
- 2026-12-20: Erkenci/Gece Kuşu seansın bitiş saatine bakar: 04:00–08:59 Erkenci, 22:00–03:59 Gece Kuşu.
- 2026-12-20: Kronometrede 10 dk altı seans XP verir, coin vermez. Kuruyan seans XP ve coin vermez.
- 2026-12-20: Seri koruyucu yalnızca 1 kaçırılan günü kurtarır; 2+ gün kaçınca seri bozulur.
- 2026-12-20: Varsayılanlar: odak 25, kısa mola 5, uzun mola 15 dk, uzun mola her 4 odakta; molayı ve sonraki odağı otomatik başlat açık; ekranı açık tut açık.
- 2026-12-20: Kronometrede "Bitir" butonu var (Claude seçti): 10 dk+ ise ağaç dikilir, altıysa yalnızca istatistik. Vazgeç kurutur.
- 2026-12-20: "Özel" süre: 5 dk adımlı tekerlek (5–120).
- 2026-12-20: Ağaçlar ve canlılar CustomPainter ile çizilir (flutter_svg/flutter_animate yok); EK A SVG'leri `tool/gen_art.py` ile Dart'a çevrilir, tüm animasyonlar EK B'ye göre.
- 2026-12-22: Rozetler daire içinde ikon; günlük hatırlatmanın varsayılan saati yok, açılınca saat seçtirilir; tüm verileri silmek ayarları korur.
- 2026-12-22: Sunucu Node.js + PostgreSQL, Docker ile kendi VPS'te (`~/fidan-server`, ayrı repo); paketler dio, sign_in_with_apple, flutter_secure_storage, telemetrydecksdk; SPM yalnız bu projede açık; Crashlytics 5. aşamada.
- 2026-12-22: Pro türleri belgedeki dört tür (akcaagac, manolya, karlicam, morsalkim); Pro kullanıcı her seansta 2 kat coin alır.
- 2026-12-22: Odak koçu Claude Haiku 5.5 (`claude-haiku-5-5`), yalnızca sunucuda; günde 20 istek.
- 2026-12-22: RevenueCat yetki kimliği `pro`; planlar current offering'den okunur. Koşullar ve gizlilik bağlantıları sunucunun `/config` yanıtından gelir.
- 2026-12-22: Sesler just_audio + audio_session ile, iOS "ambient" modunda (sessiz modda ses yok, müzik kesilmez, kilitlenince durur); ses dosyası eklenince görünür.
- 2026-12-26: Mağaza adı "Fidan: Focus Timer & Farm" (EN) / "Fidan: Odak ve Pomodoro" (TR); alt başlık "Pomodoro for study and work" / "Odaklan, çiftliğin büyüsün".
- 2026-12-26: Uygulamadan çıkmak ya da ekranı kapatmak seansı bitirmez; seans yalnızca Vazgeç ile biter. Tanınan süre ve geri dön bildirimi kalktı (yapım belgesindeki 10 sn kuralı geçersiz).

## Açık sorular (Sude'nin cevabı bekleniyor)
- Ücretsiz arka plan sesi 1 mi, 2 mi (yağmur + orman)?
- "+4 Pro ağaç türü" hangileri? Belgede tanımlı değil.
- Uygulama engelleme Swift iskeleti: Family Controls yeteneği Apple Developer'da açık mı?
