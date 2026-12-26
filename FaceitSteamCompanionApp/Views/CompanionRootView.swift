import SwiftUI

struct CompanionRootView: View {
    @EnvironmentObject private var viewModel: DashboardViewModel

    var body: some View {
        TabView {
            CompanionDashboardView()
                .tabItem {
                    Label("Обзор", systemImage: "flame.fill")
                }

            CompanionMatchesView()
                .tabItem {
                    Label("Матчи", systemImage: "list.bullet.rectangle.portrait")
                }

            CompanionSettingsView()
                .tabItem {
                    Label("Настройки", systemImage: "slider.horizontal.3")
                }
        }
        .tint(FaceitTheme.accentRed)
    }
}
