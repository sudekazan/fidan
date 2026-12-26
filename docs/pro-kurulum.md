# Pro, koç ve sesler: kurulum adımları

Uygulama kodu hazır. Bunlar mağaza, RevenueCat ve sunucu tarafında senin yapacağın işler.
Gizli değerler (anahtarlar, webhook gizli değeri) yalnızca sunucudaki `.env` dosyasına ve
derleme komutuna girer; repoya girmez.

## 1. App Store Connect: ürünler

1. Uygulama > **Abonelikler** > yeni abonelik grubu (ör. "Fidan Pro").
2. Gruba iki otomatik yenilenen abonelik ekle: **aylık** ve **yıllık**.
   - Ürün kimliklerinin içinde aylık için `month`, yıllık için `year` ya da `annual`
     geçsin (uygulama planı RevenueCat paketinden okur; kimlik yalnızca yedek ipucu).
   - Yıllığa **Tanıtım teklifi > Ücretsiz deneme, 1 hafta** ekle.
3. **Uygulama İçi Satın Alımlar** > **Tüketilmeyen** ürün: ömür boyu Pro.
4. Fiyatları sen belirle (belgedeki $19.99 / $2.99 / $39.99 öneridir; uygulama fiyatı
   mağazadan okur, koda fiyat yazılmadı).
5. Her ürüne inceleme ekran görüntüsü ve açıklama ekle; ilk sürümle birlikte incelemeye gönder.

## 2. RevenueCat

1. Proje oluştur, App Store uygulamasını ekle (bundle ID `com.sudekazan.fidan`),
   App Store Connect API anahtarını ve uygulama içi satın alma anahtarını bağla.
2. **Entitlements**: kimliği tam olarak `pro` olan bir yetki oluştur; üç ürünü de bağla.
3. **Offerings**: bir offering oluştur, **Current** yap. İçine üç paket:
   `Annual` (yıllık), `Monthly` (aylık), `Lifetime` (ömür boyu).
4. **API keys** > Apple public SDK key'i al (`appl_...`). Derlerken ver:

   ```bash
   flutter build ipa --dart-define=REVENUECAT_IOS_KEY=appl_xxx --dart-define=FIDAN_API_URL=https://fidan-api.sudenurkazan.com.tr
   ```

   Anahtar verilmezse Pro ekranı satın alma göstermez, uygulama yine çalışır.
5. **Integrations > Webhooks**: URL `https://<sunucu>/webhooks/revenuecat`,
   Authorization header'a uzun rastgele bir değer yaz (`openssl rand -hex 32`).
   Aynı değeri sunucuda `REVENUECAT_WEBHOOK_SECRET` olarak kullan.

## 3. Sunucu (`~/fidan-server`)

`.env` dosyasına ekle, sonra `docker compose up -d --build`:

```
CONFIG_COACH_ENABLED=true
CONFIG_COACH_DAILY_LIMIT=20
CONFIG_TERMS_URL=https://...        # Kullanım koşulları (Apple zorunlu)
CONFIG_PRIVACY_URL=https://...      # Gizlilik politikası
ANTHROPIC_API_KEY=...               # console.anthropic.com > API Keys
REVENUECAT_WEBHOOK_SECRET=...       # RevenueCat'e yazdığın değer
```

- Koç Claude Haiku 5.5 kullanır. Anahtarı Anthropic Console'da oluştur
  (API Keys); bu sunucuda çalıştığı için anahtar gerekir. Console'da harcama sınırı koymanı öneririm.
- Koşullar ve gizlilik bağlantıları boşsa Pro ekranında görünmez; App Store incelemesi
  bu iki bağlantıyı ister.

## 4. Sesler

`assets/sounds/README.md` dosyasındaki adlarla dosyaları ekle. Eklediğin ses
uygulamada kendiliğinden görünür; eklemediğin görünmez.
