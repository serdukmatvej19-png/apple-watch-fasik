import SwiftUI

struct WatchRootView: View {
    @EnvironmentObject private var viewModel: DashboardViewModel
    @State private var selectedTab: Int = 0

    var body: some View {
        ZStack {
            FaceitTheme.background.ignoresSafeArea()

            TabView(selection: $selectedTab) {
                FaceitOverviewWatchView()
                    .tag(0)

                FaceitMatchesWatchView()
                    .tag(1)

                NotificationsWatchView()
                    .tag(2)

                WatchSettingsView()
                    .tag(3)
            }
            .adaptiveWatchTabStyle()
        }
        .tint(FaceitTheme.accentRed)
    }
}
