import Foundation

/// Subscription layer. Compiles in two modes:
///  - WITHOUT the RevenueCat SDK: a DEBUG stub (simulator-testable full flow).
///  - WITH the SDK (SPM: https://github.com/RevenueCat/purchases-ios):
///    the real implementation below activates automatically via #if canImport.
///
/// Setup checklist (TestFlight öncesi):
///  1. App Store Connect → RevvyAI → In-App Purchases:
///     - revvy_weekly  Auto-renewable, $6.99/week, 3-day free trial (intro offer)
///     - revvy_yearly  Auto-renewable, $39.99/year  (same subscription group "Pro")
///     - revvy_single  Consumable, $2.99
///  2. RevenueCat dashboard → new project "RevvyAI" → App Store app with the
///     bundle id com.gmpsignal.revvyai + App Store Connect API key.
///     Entitlement: "pro"  ← attach revvy_weekly + revvy_yearly.
///     Offering "default": weekly (primary) + yearly packages.
///  3. Xcode → Add Package → purchases-ios → set REVENUECAT_PUBLIC_KEY below.
protocol PurchaseManaging {
    var isSubscribed: Bool { get }
    func purchaseWeekly() async throws
    func purchaseYearly() async throws
    func purchaseSingle() async throws
    func restore() async throws
}

enum RevvyProducts {
    static let weekly = "revvy_weekly"
    static let yearly = "revvy_yearly"
    static let single = "revvy_single"
    static let entitlement = "pro"
    /// RevenueCat public SDK key (starts with "appl_"). Safe to ship in the app.
    static let revenueCatPublicKey = "appl_SUujaIPezOYsjbDIFLnqrJiiXqJ"
}

#if canImport(RevenueCat)
import RevenueCat

/// Real implementation — active as soon as the RevenueCat package is added.
final class PurchaseManager: NSObject, PurchaseManaging, ObservableObject, PurchasesDelegate {
    static let shared = PurchaseManager()

    @Published private(set) var subscribed: Bool = false
    var isSubscribed: Bool { subscribed }

    private override init() {
        super.init()
        Purchases.logLevel = .warn
        Purchases.configure(withAPIKey: RevvyProducts.revenueCatPublicKey)
        Purchases.shared.delegate = self
        Task { await refreshEntitlement() }
    }

    func purchases(_ purchases: Purchases, receivedUpdated customerInfo: CustomerInfo) {
        apply(customerInfo)
    }

    func purchaseWeekly() async throws { try await purchase(productId: RevvyProducts.weekly) }
    func purchaseYearly() async throws { try await purchase(productId: RevvyProducts.yearly) }

    func purchaseSingle() async throws {
        try await purchase(productId: RevvyProducts.single)
        // Consumable: grant one extra diagnosis locally.
        UserDefaults.standard.set(false, forKey: "freeDiagnosisUsed")
    }

    func restore() async throws {
        let info = try await Purchases.shared.restorePurchases()
        apply(info)
    }

    // MARK: - Internals

    private func purchase(productId: String) async throws {
        let products = await Purchases.shared.products([productId])
        guard let product = products.first else {
            throw NSError(domain: "RevvyPurchases", code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "Product \(productId) not found. Check App Store Connect / RevenueCat setup."])
        }
        let result = try await Purchases.shared.purchase(product: product)
        if result.userCancelled { return }
        apply(result.customerInfo)
    }

    private func refreshEntitlement() async {
        if let info = try? await Purchases.shared.customerInfo() { apply(info) }
    }

    private func apply(_ info: CustomerInfo) {
        let active = info.entitlements[RevvyProducts.entitlement]?.isActive == true
        Task { @MainActor in self.subscribed = active }
    }
}

#else

/// DEBUG stub — keeps the whole flow testable in the simulator with zero SDKs.
final class PurchaseManager: PurchaseManaging, ObservableObject {
    static let shared = PurchaseManager()
    @Published private(set) var subscribed: Bool =
        UserDefaults.standard.bool(forKey: "debug.subscribed")

    var isSubscribed: Bool { subscribed }

    func purchaseWeekly() async throws { grant() }
    func purchaseYearly() async throws { grant() }
    func purchaseSingle() async throws {
        UserDefaults.standard.set(false, forKey: "freeDiagnosisUsed") // one more credit
    }
    func restore() async throws {}

    private func grant() {
        subscribed = true
        UserDefaults.standard.set(true, forKey: "debug.subscribed")
    }
}

#endif
