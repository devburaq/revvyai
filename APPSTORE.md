# RevvyAI — App Store Connect paketi (kopyala-yapıştır)

## Uygulama kaydı
| Alan | Değer |
| --- | --- |
| Platform | iOS |
| Name | **RevvyAI: Car Noise Diagnosis** |
| Primary language | English (U.S.) |
| Bundle ID | `com.gmpsignal.revvyai` |
| SKU | `revvyai-ios-001` |
| Category | Utilities (secondary: Lifestyle) |
| Age rating | 4+ |
| Price | Free (IAP'li) |
| Privacy Policy URL | `https://revvyai-mbo10.vercel.app/api/privacy` |

## Subtitle (30 kr)
`Hear the problem. Know the cost.`

## Promotional Text (170 kr)
`Record your car's noise for 10 seconds. AI tells you the likely cause, how urgent it is, and what the repair should cost — before the shop does.`

## Description
```
Your car is talking. RevvyAI translates.

Strange hum on the highway? Squeal when you brake? Record 10 seconds of the
sound and RevvyAI's AI compares it against real mechanic knowledge to tell you:

• THE LIKELY CAUSE — top 2–3 matches, ranked by confidence
• HOW URGENT IT IS — drive on, book a visit, or stop now
• WHAT IT SHOULD COST — real repair price ranges for your state, not guesses
• WHAT TO TELL YOUR MECHANIC — a ready script so you sound informed and
  never overpay

Not sure after one listen? RevvyAI asks two or three quick follow-up
questions — the same ones a good mechanic would ask — and refines the
diagnosis without using another credit.

KEEP A GARAGE
Save your vehicles and every diagnosis. Catch a noise getting worse over
time, and show the history to your mechanic.

HONEST BY DESIGN
• Cost ranges come from real repair data, labeled when they're estimates
• A diagnosis credit is only used when you get a result
• "Didn't match" refunds your credit — we only win when we're right

RevvyAI Pro: unlimited diagnoses, state-level cost estimates, mechanic
scripts and issue tracking. Weekly with 3-day free trial, or yearly.
Single diagnoses available without a subscription.

RevvyAI provides informational estimates, not professional mechanical
advice. Always confirm with a qualified mechanic.
```

## Keywords (100 kr)
`car noise,car sound,diagnosis,mechanic,repair cost,brake squeal,engine knock,obd,auto repair,cars`

## In-App Purchases
| Reference Name | Product ID | Tür | Fiyat | Not |
| --- | --- | --- | --- | --- |
| Revvy Pro Weekly | `revvy_weekly` | Auto-renewable | $6.99/hafta | 3 gün ücretsiz deneme (intro offer) · Subscription Group: "Revvy Pro" |
| Revvy Pro Yearly | `revvy_yearly` | Auto-renewable | $39.99/yıl | Aynı grup, seviye 1 |
| Single Diagnosis | `revvy_single` | Consumable | $2.99 | Tek teşhis |

Abonelik görünen adı: **Revvy Pro** · Grup: `Revvy Pro`

## App Privacy (Apple anketi yanıtları)
- **Data not linked to you**: Diagnostics (device ID anonim), User Content (ses — işlenir, saklanmaz → "Audio Data: app functionality, not linked, not tracked"), Coarse Location YOK (eyalet manuel seçim → "User Content/Other").
- Tracking: **No**. Üçüncü taraf reklam/analitik yok.
- Pratik işaretleme: Audio Data (App Functionality, Not Linked), Other Usage Data (App Functionality, Not Linked), Purchases (App Functionality, Not Linked).

## App Review Notes
```
RevvyAI records a 10-second audio clip (microphone) only when the user taps
Record, sends it to our server which calls an AI model, and returns 2-3
possible causes with repair-cost ranges from our database.

No account is required. The first diagnosis is free; afterwards the paywall
offers Revvy Pro (weekly w/ 3-day trial, yearly) or a $2.99 single diagnosis.

To test without a car: play any YouTube video of a car problem
(e.g. "bad wheel bearing sound") near the device microphone, tap Record,
pick any vehicle, and the diagnosis flow completes end to end.

Demo of the same backend in a browser: https://revvyai-mbo10.vercel.app/api/demo
Privacy policy: https://revvyai-mbo10.vercel.app/api/privacy
```

## Ekran görüntüleri planı (6.9" + 6.5")
1. Record ekranı + başlık "Hear the problem"
2. Sonuç kartları (wheel bearing %85) + "Know the cost before the shop does"
3. Takip soruları ekranı + "It asks what a mechanic would ask"
4. Garage + "Track a noise over time"
5. Paywall + "3-day free trial"
Simülatörde ⌘S ile alınır; çerçeve/başlıklar için tasarım aracı opsiyonel.

## RevenueCat
1. app.revenuecat.com → Create project **RevvyAI**
2. Apps → + App Store → bundle `com.gmpsignal.revvyai` + App Store Connect API Key (Users and Access → Integrations → Keys, "App Manager" rolü yeter)
3. Entitlement `pro` ← `revvy_weekly`, `revvy_yearly`
4. Offering `default`: weekly + yearly package
5. Public SDK key (appl_…) → `RevvyProducts.revenueCatPublicKey` (PurchaseManager.swift)
6. Xcode → File → Add Package Dependencies → `https://github.com/RevenueCat/purchases-ios` → gerçek implementasyon otomatik aktifleşir (#if canImport)
