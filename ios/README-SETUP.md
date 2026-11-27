# iOS kurulumu (15 dakika)

## 1. Xcode projesi
1. Xcode → File → New → Project → **iOS App**
   - Product Name: `RevvyAI` · Interface: SwiftUI · Language: Swift · Storage: None
2. Xcode'un ürettiği `ContentView.swift` ve `RevvyAIApp.swift` dosyalarını sil.
3. Bu klasördeki `RevvyAI/` içindeki tüm `.swift` dosyalarını ve `Views/` klasörünü projeye sürükle (**Copy items if needed** işaretli).

## 2. Info.plist
Target → Info sekmesine ekle:

| Key | Value |
| --- | --- |
| `NSMicrophoneUsageDescription` | RevvyAI records 10-second clips of your car's sound to analyze possible issues. Recordings are processed and not shared. |

## 3. Backend adresi
`APIClient.swift` içinde `baseURL` değerini Vercel deploy adresinle değiştir:
```swift
static var baseURL = URL(string: "https://revvyai.vercel.app")!
```

## 4. İlk çalıştırma
Simülatörde mikrofon Mac'in mikrofonunu kullanır — motor sesi videosu açıp telefonu(nu)/Mac'i yaklaştırarak uçtan uca test edebilirsin. Gerçek testi cihazda yap.

## 5. RevenueCat (TestFlight öncesi)
1. SPM: `https://github.com/RevenueCat/purchases-ios`
2. App Store Connect'te ürünler: `revvy_weekly` ($6.99/hafta, 3 gün deneme), `revvy_yearly` ($39.99), `revvy_single` ($2.99 consumable). RevenueCat'te entitlement adı: `pro`.
3. `PurchaseManager.swift` içindeki stub gövdeleri dosyanın başındaki yoruma göre RevenueCat çağrılarıyla değiştir (~20 dk).

## 6. App Review hazırlığı
- Demo video (60 sn) + 3 örnek ses dosyası linkini Review Notes'a koy.
- Yaş: 4+. Hesap yok, izin yalnız mikrofon.
