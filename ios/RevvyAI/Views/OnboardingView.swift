import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var app: AppState
    @State private var page = 0

    private let pages: [(icon: String, title: String, body: String)] = [
        ("waveform.badge.mic",
         "Your car is talking",
         "Record a weird noise for 10 seconds. RevvyAI's trained ear tells you what's likely wrong."),
        ("dollarsign.circle",
         "Know the cost before the shop",
         "Every diagnosis comes with a real repair cost range for your state — no more blank checks."),
        ("checkmark.shield",
         "Walk in prepared",
         "Get a plain-English script to read to your mechanic, and track if a noise is getting worse."),
    ]

    var body: some View {
        VStack(spacing: 24) {
            TabView(selection: $page) {
                ForEach(pages.indices, id: \.self) { i in
                    VStack(spacing: 20) {
                        Image(systemName: pages[i].icon)
                            .font(.system(size: 72))
                            .foregroundStyle(.orange)
                        Text(pages[i].title)
                            .font(.title.bold())
                            .multilineTextAlignment(.center)
                        Text(pages[i].body)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    .tag(i)
                }
            }
            .tabViewStyle(.page)

            Button {
                if page < pages.count - 1 { withAnimation { page += 1 } }
                else { app.hasCompletedOnboarding = true }
            } label: {
                Text(page < pages.count - 1 ? "Continue" : "Record my first noise — free")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.orange, in: RoundedRectangle(cornerRadius: 14))
                    .foregroundStyle(.black)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
    }
}
