import SwiftUI

@main
struct FaceitSteamWatchApp: App {
    @StateObject private var viewModel = DashboardViewModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            WatchRootView()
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
