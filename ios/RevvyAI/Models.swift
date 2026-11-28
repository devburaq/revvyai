import Foundation

// MARK: - Mirrors backend/lib/schema.ts

enum Urgency: String, Codable { case green, yellow, red }
enum CostSource: String, Codable { case db, estimate }
enum RecordingQuality: String, Codable { case ok, too_quiet, too_noisy, too_short }

enum NoiseContext: String, Codable, CaseIterable, Identifiable {
    case idle, accelerating, braking, turning, driving, startup
    var id: String { rawValue }
    var label: String {
        switch self {
        case .idle: return "At idle"
        case .accelerating: return "Accelerating"
        case .braking: return "Braking"
        case .turning: return "Turning"
        case .driving: return "While driving"
        case .startup: return "On startup"
        }
    }
    var icon: String {
        switch self {
        case .idle: return "parkingsign"
        case .accelerating: return "gauge.with.dots.needle.67percent"
        case .braking: return "exclamationmark.brakesignal"
        case .turning: return "arrow.turn.up.right"
        case .driving: return "road.lanes"
        case .startup: return "key.fill"
        }
    }
}

struct Diagnosis: Codable, Identifiable, Hashable {
    var id: String { repair_code }
    let repair_code: String
    let title: String
    let confidence: Double
    let urgency: Urgency
    let explanation: String
    let cost_low_usd: Int?
    let cost_high_usd: Int?
    let cost_source: CostSource
    let mechanic_script: String

    var costText: String? {
        guard let lo = cost_low_usd, let hi = cost_high_usd, hi > 0 else { return nil }
        return "$\(lo)–$\(hi)"
    }
}

struct DiagnoseResponse: Codable, Equatable {
    let diagnoses: [Diagnosis]
    let followup_questions: [String]
    let recording_quality: RecordingQuality
    let session_id: String
}

// MARK: - Local models

struct Vehicle: Codable, Identifiable, Hashable {
    var id = UUID()
    var year: String
    var make: String
    var model: String
    var display: String { "\(year) \(make) \(model)" }
}

struct SavedDiagnosis: Codable, Identifiable {
    var id = UUID()
    let date: Date
    let vehicle: Vehicle
    let context: NoiseContext
    let sessionId: String
    let diagnoses: [Diagnosis]
}
