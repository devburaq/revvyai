# RevvyAI — Car Noise Diagnosis

"Shazam for car problems — know the repair cost before the shop does."
Spec dokümanı: https://claude.ai/artifact/VBshejocNBxERKJXsQNC3d

## Yapı

```
revvyai/
  backend/            Vercel (Node) — /api/diagnose, /api/feedback
    lib/              prompt, LLM çağrısı (Gemini Flash), maliyet zenginleştirme
    data/             repair_catalog.json (50 kod + ulusal aralıklar)
    supabase/         schema.sql + seed_costs.sql
  data/
    apify-repair-costs/  haftalık maliyet tazeleyici (özel actor)
  ios/
    RevvyAI/          SwiftUI kaynakları (12 dosya) — README-SETUP.md ile kur
```

## Canlı durum (28 Kas 2026 — kurulum tamamlandı)

- **Repo**: https://github.com/devburaq/revvyai (private)
- **Backend**: https://revvyai-mbo10.vercel.app — `/api/diagnose`, `/api/feedback`, `/api/ping` canlı ve uçtan uca test edildi
- **Supabase**: proje `revvyai` (kpkozsaztyharqcspvri) — şema + 50 satır seed yüklü
- **Model**: `gemini-flash-latest`, yoğunlukta otomatik `gemini-3.5-flash-lite` yedeği (lib/llm.ts)
- **Test**: `/api/ping?m=<model>` Gemini gecikmesini ölçer (lansman öncesi silinebilir)
- Kalan adımlar: iOS Xcode kurulumu (aşağıda 4) + RevenueCat (6). Apify actor (5) opsiyonel.

## Uçtan uca kurulum sırası (~1 saat)

1. **Supabase** (10 dk): yeni proje → SQL editor → `backend/supabase/schema.sql`, sonra `seed_costs.sql` çalıştır. `SUPABASE_URL` + service role key'i not al.
2. **Gemini API anahtarı** (2 dk): https://aistudio.google.com → API key (`GEMINI_API_KEY`).
3. **Vercel** (10 dk): `cd backend && npx vercel` → env değişkenleri: `GEMINI_API_KEY`, `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY` → `npx vercel --prod`.
   - Test: `curl -F audio=@test.m4a -F year=2018 -F make=Toyota -F model=Camry -F context=braking -F state=NJ -F device_id=test https://<deploy>/api/diagnose`
4. **iOS** (15 dk): `ios/README-SETUP.md` adımları; `APIClient.baseURL` güncelle.
5. **Apify actor** (10 dk, opsiyonel ilk gün): `data/apify-repair-costs` içeriğini özel (yayınlanmamış) actor olarak yükle; haftalık schedule + Supabase anahtarlarını input'a gir; `entries` listesini RepairPal estimator URL'leriyle doldurdukça eyalet verisi zenginleşir.
6. **RevenueCat** (20 dk, TestFlight öncesi): `ios/RevvyAI/PurchaseManager.swift` başındaki adımlar.

## Ürün kuralları (koda gömülü)
- **Asla boş sonuç yok**: düşük güven → 2–3 takip sorusu → aynı kayıtla yeniden analiz (kredi yakılmaz; `session_id` korunur).
- **Kredi yalnız teslim edilen sonuçta yakılır**; "Didn't match" butonu krediyi iade eder ve feedback tablosuna yazar.
- **Fiyatı model değil veri söyler**: `repair_costs` (eyalet → US fallback → katalog); yoksa LLM tahmini "estimate" rozetiyle.
- Maliyet: teşhis başına ~$0,01–0,02 (Gemini Flash, 10 sn ses).

## Lansman
Spec §8: TestFlight (r/MechanicAdvice) → ASO (`car noise`, `car sound diagnosis`) → Apple Search Ads $30/gün → 20+ mikro-influencer UGC. 90. günde motor Beyaz Eşya Tamircisi'ne klonlanır.
