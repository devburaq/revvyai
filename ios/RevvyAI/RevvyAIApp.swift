import SwiftUI

@main
struct RevvyAIApp: App {
    @StateObject private var app = AppState()

    var body: some Scene {
        WindowGroup {
            Group {
                if app.hasCompletedOnboarding {
                    HomeView()
                } else {
                    OnboardingView()
                }
            }
            .environmentObject(app)
            .preferredColorScheme(.dark) // garage-tool aesthetic; remove to follow system
        }
    }
}
