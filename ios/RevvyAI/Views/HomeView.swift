import SwiftUI

struct HomeView: View {
    var body: some View {
        TabView {
            DiagnoseFlowView()
                .tabItem { Label("Diagnose", systemImage: "waveform.badge.mic") }
            GarageView()
                .tabItem { Label("Garage", systemImage: "car.2") }
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
        .tint(.orange)
    }
}

/// The main flow coordinator: record -> vehicle -> analyzing -> result,
/// with follow-up and paywall branches.
struct DiagnoseFlowView: View {
    @EnvironmentObject var app: AppState
    @StateObject private var recorder = RecorderService()

    enum Step: Equatable {
        case record
        case vehicle(URL)
        case analyzing(URL, Vehicle, NoiseContext, String?, [String: Bool]?)
        case followUp(URL, Vehicle, NoiseContext, DiagnoseResponse)
        case result(DiagnoseResponse, Vehicle, NoiseContext)
        case paywall
    }
    @State private var step: Step = .record
    @State private var context: NoiseContext = .driving
    @State private var errorText: String?

    var body: some View {
        NavigationStack {
            Group {
                switch step {
                case .record:
                    RecordView(recorder: recorder, context: $context) { url in
                        if app.canDiagnoseFree {
                            step = .vehicle(url)
                        } else {
                            step = .paywall
                        }
                    }
                case .vehicle(let url):
                    VehicleFormView { vehicle in
                        step = .analyzing(url, vehicle, context, nil, nil)
                    }
                case .analyzing(let url, let vehicle, let ctx, let sessionId, let answers):
                    AnalyzingView()
                        .task { await runDiagnosis(url: url, vehicle: vehicle, ctx: ctx,
                                                   sessionId: sessionId, answers: answers) }
                case .followUp(let url, let vehicle, let ctx, let resp):
                    FollowUpView(questions: resp.followup_questions) { answers in
                        step = .analyzing(url, vehicle, ctx, resp.session_id, answers)
                    }
                case .result(let resp, let vehicle, let ctx):
                    ResultView(response: resp, vehicle: vehicle, context: ctx) {
                        recorder.cancel()
                        step = .record
                    }
                case .paywall:
                    PaywallView {
                        step = .record
                    }
                }
            }
            .navigationTitle("RevvyAI")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Something went wrong", isPresented: .init(
                get: { errorText != nil }, set: { if !$0 { errorText = nil } }
            )) {
                Button("OK") { step = .record }
            } message: { Text(errorText ?? "") }
        }
    }

    private func runDiagnosis(
        url: URL, vehicle: Vehicle, ctx: NoiseContext,
        sessionId: String? = nil, answers: [String: Bool]? = nil
    ) async {
        do {
            let resp = try await APIClient.diagnose(
                audioURL: url, vehicle: vehicle, context: ctx,
                state: app.usState, deviceId: app.deviceId,
                sessionId: sessionId, followupAnswers: answers
            )
            if resp.recording_quality == .too_short || resp.diagnoses.isEmpty {
                errorText = "The recording was too short or unclear. Hold the phone closer to the noise and try again — this didn't use your diagnosis."
                return
            }
            // charge the credit only on a delivered result, and only once per session
            if sessionId == nil { app.consumeFreeCreditIfNeeded() }

            if !resp.followup_questions.isEmpty && answers == nil {
                step = .followUp(url, vehicle, ctx, resp)
            } else {
                app.save(resp, vehicle: vehicle, context: ctx)
                step = .result(resp, vehicle, ctx)
            }
        } catch is CancellationError {
            // view was torn down mid-flight; not a real failure
        } catch let e as URLError where e.code == .cancelled {
            // duplicate/cancelled request; not a real failure
        } catch {
            errorText = "Couldn't reach the diagnosis service. Check your connection and try again — nothing was charged.\n\n[\(error.localizedDescription)]"
        }
    }
}
