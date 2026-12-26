import SwiftUI

@main
struct FaceitSteamCompanionApp: App {
    @StateObject private var viewModel = DashboardViewModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            CompanionRootView()
                .environmentObject(viewModel)
                .preferredColorScheme(.dark)
                .task {
                    await viewModel.refreshIfStale()
                }
                .onChange(of: scenePhase) { newPhase in
                    if newPhase == .active {
                        Task {
                            await viewModel.refreshIfStale()
                        }
                    }
                }
        }
    }
}
