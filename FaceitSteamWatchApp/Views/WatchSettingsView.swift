import SwiftUI
import WatchKit

struct WatchSettingsView: View {
    @EnvironmentObject private var viewModel: DashboardViewModel
    @ObservedObject private var sessionManager = WatchSessionManager.shared

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                HStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(FaceitTheme.accentRed)
                        .frame(width: 3, height: 14)

                    Text("НАСТРОЙКИ")
                        .font(.system(size: 11, weight: .black, design: .rounded))
                        .tracking(0.6)
                        .foregroundColor(FaceitTheme.textPrimary)

                    Spacer()
                }
                .padding(.horizontal, 4)

                // Demo Mode toggle
                Toggle(isOn: Binding(
                    get: { viewModel.config.useDemoData },
                    set: { newValue in
                        WKInterfaceDevice.current().play(.click)
                        var updated = viewModel.config
                        updated.useDemoData = newValue
                        viewModel.applyConfig(updated, syncToWatch: false)
                    }
                )) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Демо-режим")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                        Text("Тестовые данные")
                            .font(.system(size: 9, design: .rounded))
                            .foregroundColor(FaceitTheme.textTertiary)
                    }
                }
                .tint(FaceitTheme.accentRed)
                .faceitCard(cornerRadius: 12, padding: 8)

                // FACEIT & iPhone sync status
                VStack(alignment: .leading, spacing: 6) {
                    statusRow(
                        label: "FACEIT",
                        active: viewModel.config.hasFaceitCredentials,
                        detail: viewModel.config.hasFaceitCredentials ? viewModel.config.faceitNickname : "Не задан"
                    )
                    statusRow(
                        label: "Игра",
                        active: true,
                        detail: viewModel.config.faceitGame.uppercased()
                    )
                    statusRow(
                        label: "iPhone",
                        active: sessionManager.isReachable,
                        detail: sessionManager.syncStatusMessage
                    )
                }
                .faceitCard(cornerRadius: 12, padding: 8)

                Text("Введите FACEIT API Key и никнейм в приложении FACEIT Watch на iPhone — они автоматически синхронизируются с часами.")
                    .font(.system(size: 10, design: .rounded))
                    .foregroundColor(FaceitTheme.textTertiary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 4)
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 8)
        }
        .background(FaceitTheme.background.ignoresSafeArea())
    }

    private func statusRow(label: String, active: Bool, detail: String) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(active ? FaceitTheme.winGreen : FaceitTheme.textTertiary)
                .frame(width: 6, height: 6)

            Text(label)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundColor(FaceitTheme.textSecondary)

            Spacer()

            Text(detail)
                .font(.system(size: 10, design: .rounded))
                .foregroundColor(FaceitTheme.textPrimary)
                .lineLimit(1)
        }
    }
}
