import Foundation
import SwiftUI

/// App-wide state: onboarding, vehicle garage, diagnosis history, credits.
/// Persistence = UserDefaults JSON (MVP-appropriate; swap for SwiftData later).
@MainActor
final class AppState: ObservableObject {
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding = false
    @AppStorage("freeDiagnosisUsed") var freeDiagnosisUsed = false
    @AppStorage("deviceId") private var storedDeviceId = ""
    @AppStorage("usState") var usState = "" // e.g. "NJ"; empty = ask once

    @Published var vehicles: [Vehicle] = [] { didSet { persist(vehicles, key: "vehicles") } }
    @Published var history: [SavedDiagnosis] = [] { didSet { persist(history, key: "history") } }
    @Published var purchases: PurchaseManaging = PurchaseManager.shared

    var deviceId: String {
        if storedDeviceId.isEmpty { storedDeviceId = UUID().uuidString }
        return storedDeviceId
    }

    /// Can the user run a diagnosis right now without seeing the paywall?
    var canDiagnoseFree: Bool { !freeDiagnosisUsed || purchases.isSubscribed }

    init() {
        vehicles = load([Vehicle].self, key: "vehicles") ?? []
        history = load([SavedDiagnosis].self, key: "history") ?? []
    }

    func consumeFreeCreditIfNeeded() {
        if !purchases.isSubscribed { freeDiagnosisUsed = true }
    }

    func refundCredit() {
        // Trust mechanic: "didn't match" refunds the free credit for non-subscribers.
        if !purchases.isSubscribed { freeDiagnosisUsed = false }
    }

    func save(_ result: DiagnoseResponse, vehicle: Vehicle, context: NoiseContext) {
        let item = SavedDiagnosis(
            date: Date(), vehicle: vehicle, context: context,
            sessionId: result.session_id, diagnoses: result.diagnoses
        )
        history.insert(item, at: 0)
    }

    // MARK: persistence helpers
    private func persist<T: Encodable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
    private func load<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}
