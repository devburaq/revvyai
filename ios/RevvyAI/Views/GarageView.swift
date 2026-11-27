import SwiftUI

/// Retention surface: saved vehicles + diagnosis history, grouped by vehicle,
/// so a recurring noise shows its trajectory ("is it getting worse?").
struct GarageView: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        NavigationStack {
            List {
                if app.history.isEmpty {
                    ContentUnavailableView(
                        "No diagnoses yet",
                        systemImage: "car.rear.road.lane.distance.2",
                        description: Text("Your saved diagnoses will appear here so you can track a noise over time.")
                    )
                } else {
                    ForEach(groupedByVehicle, id: \.key) { group in
                        Section(group.key) {
                            ForEach(group.items) { item in
                                NavigationLink {
                                    SavedDiagnosisDetail(item: item)
                                } label: {
                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack {
                                            Text(item.diagnoses.first?.title ?? "Diagnosis")
                                                .font(.subheadline.weight(.medium))
                                            Spacer()
                                            if let d = item.diagnoses.first {
                                                Circle()
                                                    .fill(color(for: d.urgency))
                                                    .frame(width: 10, height: 10)
                                            }
                                        }
                                        Text("\(item.context.label) · \(item.date.formatted(date: .abbreviated, time: .omitted))")
                                            .font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Garage")
        }
    }

    private var groupedByVehicle: [(key: String, items: [SavedDiagnosis])] {
        Dictionary(grouping: app.history, by: { $0.vehicle.display })
            .map { (key: $0.key, items: $0.value.sorted { $0.date > $1.date }) }
            .sorted { ($0.items.first?.date ?? .distantPast) > ($1.items.first?.date ?? .distantPast) }
    }

    private func color(for u: Urgency) -> Color {
        switch u { case .green: .green; case .yellow: .yellow; case .red: .red }
    }
}

struct SavedDiagnosisDetail: View {
    @EnvironmentObject var app: AppState
    let item: SavedDiagnosis

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("\(item.vehicle.display) · \(item.context.label) · \(item.date.formatted(date: .long, time: .shortened))")
                    .font(.footnote).foregroundStyle(.secondary)
                ForEach(Array(item.diagnoses.enumerated()), id: \.element.id) { i, d in
                    DiagnosisCard(diagnosis: d, rank: i + 1, state: app.usState)
                }
            }
            .padding(20)
        }
        .navigationTitle("Past diagnosis")
        .navigationBarTitleDisplayMode(.inline)
    }
}
