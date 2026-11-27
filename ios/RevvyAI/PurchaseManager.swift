import Foundation

/// Subscription abstraction so the project compiles with zero SDKs.
/// Wire RevenueCat in 20 minutes:
///  1. SPM: https://github.com/RevenueCat/purchases-ios
///  2. In RevvyAIApp.init: Purchases.configure(withAPIKey: "<public sdk key>")
///  3. Replace PurchaseManager internals with Purchases.shared calls
///     (entitlement "pro" => isSubscribed).
/// Products to create in App Store Connect:
///  - revvy_weekly   $6.99 / week, 3-day free trial
///  - revvy_yearly   $39.99 / year
///  - revvy_single   $2.99 consumable (one diagnosis)
protocol PurchaseManaging {
    var isSubscribed: Bool { get }
    func purchaseWeekly() async throws
    func purchaseYearly() async throws
    func purchaseSingle() async throws
    func restore() async throws
}

final class PurchaseManager: PurchaseManaging, ObservableObject {
    static let shared = PurchaseManager()
    @Published private(set) var subscribed: Bool =
        UserDefaults.standard.bool(forKey: "debug.subscribed")

    var isSubscribed: Bool { subscribed }

    // DEBUG stub: flips the flag so the full flow is testable in the simulator.
    // Replace bodies with RevenueCat purchase calls before TestFlight.
    func purchaseWeekly() async throws { grant() }
    func purchaseYearly() async throws { grant() }
    func purchaseSingle() async throws {
        UserDefaults.standard.set(false, forKey: "freeDiagnosisUsed") // one more credit
    }
    func restore() async throws { /* Purchases.shared.restorePurchases() */ }

    private func grant() {
        subscribed = true
        UserDefaults.standard.set(true, forKey: "debug.subscribed")
    }
}
