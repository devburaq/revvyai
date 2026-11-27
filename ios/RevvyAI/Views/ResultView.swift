import SwiftUI

struct ResultView: View {
    @EnvironmentObject var app: AppState
    let response: DiagnoseResponse
    let vehicle: Vehicle
    let context: NoiseContext
    var onNewDiagnosis: () -> Void

    @State private var feedbackSent = false
    @State private var showRefundThanks = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("\(vehicle.display) · \(context.label)")
                    .font(.footnote).foregroundStyle(.secondary)

                ForEach(Array(response.diagnoses.enumerated()), id: \.element.id) { index, d in
                    DiagnosisCard(diagnosis: d, rank: index + 1, state: app.usState)
                }

                Text("Informational guidance — always confirm with a certified mechanic before repairs.")
                    .font(.caption2).foregroundStyle(.secondary)

                // Trust loop
                if !feedbackSent {
                    HStack(spacing: 12) {
                        Button {
                            feedbackSent = true
                            Task { await APIClient.sendFeedback(
                                sessionId: response.session_id, deviceId: app.deviceId,
                                matched: true, state: app.usState) }
                        } label: {
                            Label("Matched", systemImage: "hand.thumbsup")
                                .frame(maxWidth: .infinity).padding(.vertical, 10)
                        }
                        .buttonStyle(.bordered)

                        Button {
                            feedbackSent = true
                            showRefundThanks = true
                            app.refundCredit()
                            Task { await APIClient.sendFeedback(
                                sessionId: response.session_id, deviceId: app.deviceId,
                                matched: false, state: app.usState) }
                        } label: {
                            Label("Didn't match — refund credit", systemImage: "hand.thumbsdown")
                                .frame(maxWidth: .infinity).padding(.vertical, 10)
                        }
                        .buttonStyle(.bordered)
                    }
                    .font(.footnote)
                }
                if showRefundThanks {
                    Text("Credit refunded. Thanks — your feedback trains the ear.")
                        .font(.footnote).foregroundStyle(.green)
                }

                Button {
                    onNewDiagnosis()
                } label: {
                    Text("Diagnose another noise")
                        .font(.headline).frame(maxWidth: .infinity).padding()
                        .background(.orange, in: RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(.black)
                }
                .padding(.top, 4)
            }
            .padding(20)
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if let top = response.diagnoses.first {
                    ShareLink(item: shareText(top)) { Image(systemName: "square.and.arrow.up") }
                }
            }
        }
    }

    private func shareText(_ d: Diagnosis) -> String {
        var s = "My \(vehicle.display) was making a noise \(context.label.lowercased()). RevvyAI says: \(d.title) (\(Int(d.confidence * 100))% confidence)."
        if let cost = d.costText { s += " Typical repair: \(cost)." }
        s += " — diagnosed with RevvyAI"
        return s
    }
}

struct DiagnosisCard: View {
    let diagnosis: Diagnosis
    let rank: Int
    let state: String

    private var urgencyColor: Color {
        switch diagnosis.urgency {
        case .green: return .green
        case .yellow: return .yellow
        case .red: return .red
        }
    }
    private var urgencyText: String {
        switch diagnosis.urgency {
        case .green: return "Monitor — not urgent"
        case .yellow: return "Service within ~2 weeks"
        case .red: return "Unsafe — check before driving"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("#\(rank)")
                    .font(.caption.bold())
                    .padding(6)
                    .background(Color(.secondarySystemBackground), in: Circle())
                Text(diagnosis.title).font(.headline)
                Spacer()
                Text("\(Int(diagnosis.confidence * 100))%")
                    .font(.subheadline.bold())
                    .foregroundStyle(.orange)
            }

            Label(urgencyText, systemImage: "circle.fill")
                .font(.footnote.weight(.medium))
                .foregroundStyle(urgencyColor)

            Text(diagnosis.explanation)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let cost = diagnosis.costText {
                HStack(spacing: 6) {
                    Image(systemName: "dollarsign.circle.fill").foregroundStyle(.orange)
                    Text("Typical repair: \(cost)")
                        .font(.subheadline.weight(.semibold))
                    if diagnosis.cost_source == .estimate {
                        Text("estimate").font(.caption2)
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(Color(.secondarySystemBackground), in: Capsule())
                    } else if !state.isEmpty {
                        Text(state).font(.caption2)
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(Color(.secondarySystemBackground), in: Capsule())
                    }
                }
            }

            if rank == 1 && !diagnosis.mechanic_script.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("WHAT TO TELL YOUR MECHANIC")
                        .font(.caption2.bold()).foregroundStyle(.secondary)
                    Text("\u{201C}\(diagnosis.mechanic_script)\u{201D}")
                        .font(.footnote.italic())
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(14)
        .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(rank == 1 ? Color.orange : .clear, lineWidth: 1.5)
        )
    }
}
