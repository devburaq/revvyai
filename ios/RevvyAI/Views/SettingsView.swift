import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        NavigationStack {
            Form {
                Section("Subscription") {
                    HStack {
                        Text("Status")
                        Spacer()
                        Text(app.purchases.isSubscribed ? "Pro" : (app.freeDiagnosisUsed ? "Free (used)" : "Free (1 left)"))
                            .foregroundStyle(.secondary)
                    }
                    Button("Restore purchases") {
                        Task { try? await app.purchases.restore() }
                    }
                }
                Section("Vehicles") {
                    ForEach(app.vehicles) { v in Text(v.display) }
                        .onDelete { app.vehicles.remove(atOffsets: $0) }
                }
                Section("About") {
                    Link("Privacy Policy", destination: URL(string: "https://revvyai-mbo10.vercel.app/api/privacy")!)
                    Link("Terms of Use", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                    Link("Contact support", destination: URL(string: "mailto:burakolgun242@gmail.com")!)
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}
