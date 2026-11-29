import SwiftUI

struct PaywallView: View {
    @EnvironmentObject var app: AppState
    var onDismissToRecord: () -> Void

    @State private var showSingleOffer = false
    @State private var busy = false
    @State private var purchaseError: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: "waveform.badge.mic")
                    .font(.system(size: 52)).foregroundStyle(.orange)

                Text("Your car is talking.\nKeep listening.")
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)

                VStack(alignment: .leading, spacing: 10) {
                    bullet("Unlimited sound diagnoses")
                    bullet("Repair cost estimates for your state")
                    bullet("\u{201C}What to tell your mechanic\u{201D} scripts")
                    bullet("Issue tracking — catch problems getting worse")
                }
                .padding(18)
                .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 16))

                Button {
                    purchase { try await app.purchases.purchaseWeekly() }
                } label: {
                    VStack(spacing: 2) {
                        Text("Start 3-Day Free Trial").font(.headline)
                        Text("then $6.99/week · cancel anytime")
                            .font(.caption)
                    }
                    .frame(maxWidth: .infinity).padding()
                    .background(.orange, in: RoundedRectangle(cornerRadius: 14))
                    .foregroundStyle(.black)
                }
                .disabled(busy)

                Button {
                    purchase { try await app.purchases.purchaseYearly() }
                } label: {
                    HStack {
                        Text("$39.99/year").font(.subheadline.weight(.semibold))
                        Text("SAVE 89%").font(.caption2.bold())
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(.green, in: Capsule()).foregroundStyle(.black)
                    }
                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
                }
                .disabled(busy)

                Button("Maybe later") {
                    showSingleOffer = true
                }
                .font(.footnote).foregroundStyle(.secondary)

                HStack(spacing: 16) {
                    Button("Restore") { purchase { try await app.purchases.restore() } }
                    Link("Terms", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                    Link("Privacy", destination: URL(string: "https://revvyai-mbo10.vercel.app/api/privacy")!)
                }
                .font(.caption2).foregroundStyle(.secondary)
            }
            .padding(24)
        }
        .alert("Purchase failed", isPresented: .init(
            get: { purchaseError != nil }, set: { if !$0 { purchaseError = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: { Text(purchaseError ?? "") }
        .confirmationDialog("One-time option", isPresented: $showSingleOffer, titleVisibility: .visible) {
            Button("Single diagnosis — $2.99") {
                purchase { try await app.purchases.purchaseSingle() }
            }
            Button("No thanks", role: .cancel) { onDismissToRecord() }
        } message: {
            Text("Not ready to subscribe? Get just this diagnosis.")
        }
    }

    private func bullet(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark").font(.footnote.bold()).foregroundStyle(.orange)
            Text(text).font(.subheadline)
        }
    }

    private func purchase(_ op: @escaping () async throws -> Void) {
        busy = true
        Task {
            defer { busy = false }
            do {
                try await op()
                onDismissToRecord()
            } catch {
                purchaseError = error.localizedDescription
            }
        }
    }
}
