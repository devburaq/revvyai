import SwiftUI

struct AnalyzingView: View {
    @State private var stepIndex = 0
    private let steps = [
        "Cleaning up the recording…",
        "Analyzing frequency pattern…",
        "Matching against known failure sounds…",
        "Checking repair costs for your state…",
    ]

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            ProgressView()
                .controlSize(.large)
            Text(steps[min(stepIndex, steps.count - 1)])
                .font(.headline)
                .animation(.easeInOut, value: stepIndex)
            Text("Usually under 10 seconds")
                .font(.footnote).foregroundStyle(.secondary)
            Spacer()
        }
        .task {
            for i in 1..<steps.count {
                try? await Task.sleep(for: .seconds(1.8))
                stepIndex = i
            }
        }
    }
}
