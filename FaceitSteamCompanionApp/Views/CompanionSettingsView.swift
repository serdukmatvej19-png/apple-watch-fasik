import SwiftUI

struct CompanionSettingsView: View {
    @EnvironmentObject private var viewModel: DashboardViewModel
    @ObservedObject private var sessionManager = WatchSessionManager.shared

    @State private var faceitAPIKey: String = ""
    @State private var faceitNickname: String = ""
    @State private var faceitGame: String = "cs2"
    @State private var useDemoData: Bool = true
    @State private var autoRefreshMinutes: Int = 5
    @State private var notificationsEnabled: Bool = true
    @State private var savedBannerVisible: Bool = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Демо-режим (тестовые данные)", isOn: $useDemoData)
                        .tint(FaceitTheme.accentRed)
                } footer: {
                    Text("Отключите демо-режим, чтобы загружать реальную статистику через официальный FACEIT Data API v4.")
                }

                Section("FACEIT Data API v4") {
                    TextField("Никнейм FACEIT (например, s1mple)", text: $faceitNickname)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)

                    SecureField("FACEIT Server-side API Key", text: $faceitAPIKey)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)

                    Picker("Игра", selection: $faceitGame) {
                        Text("Counter-Strike 2 (cs2)").tag("cs2")
                        Text("CS:GO (csgo)").tag("csgo")
                    }
                }

                Section("Обновление и уведомления") {
                    Picker("Автообновление", selection: $autoRefreshMinutes) {
                        Text("Каждые 2 мин").tag(2)
                        Text("Каждые 5 мин").tag(5)
                        Text("Каждые 15 мин").tag(15)
                        Text("Каждые 30 мин").tag(30)
                    }

                    Toggle("Уведомления об изменении Elo и матчах", isOn: $notificationsEnabled)
                        .tint(FaceitTheme.accentRed)
                }

                Section {
                    Button {
                        saveAndSync()
                    } label: {
                        HStack {
                            Spacer()
                            Label("Сохранить и отправить на Apple Watch", systemImage: "applewatch.radiowaves.left.and.right")
                                .font(.headline)
                                .foregroundColor(.white)
                            Spacer()
                        }
                        .padding(.vertical, 6)
                    }
                    .listRowBackground(FaceitTheme.accentRed)

                    if savedBannerVisible {
                        Label("Сохранено! Настройки отправлены на часы.", systemImage: "checkmark.circle.fill")
                            .foregroundColor(FaceitTheme.winGreen)
                            .font(.caption)
                    }
                } footer: {
                    Text("Статус Apple Watch: \(sessionManager.syncStatusMessage)")
                }

                Section("Где получить FACEIT API Key") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("1. Откройте developers.faceit.com и войдите в аккаунт.")
                        Text("2. Перейдите в App Studio → создайте новое приложение.")
                        Text("3. Откройте API Keys → Create → Server-side API Key.")
                        Text("4. Вставьте ключ и свой точный никнейм выше.")
                    }
                    .font(.caption)
                    .foregroundColor(FaceitTheme.textSecondary)
                    .padding(.vertical, 4)
                }
            }
            .scrollContentBackground(.hidden)
            .background(FaceitTheme.background)
            .navigationTitle("Настройки")
            .onAppear(perform: loadFromViewModel)
        }
    }

    private func loadFromViewModel() {
        let cfg = viewModel.config
        faceitAPIKey = cfg.faceitAPIKey
        faceitNickname = cfg.faceitNickname
        faceitGame = cfg.faceitGame
        useDemoData = cfg.useDemoData
        autoRefreshMinutes = cfg.autoRefreshMinutes
        notificationsEnabled = cfg.notificationsEnabled
    }

    private func saveAndSync() {
        let updated = AppConfig(
            faceitAPIKey: faceitAPIKey.trimmingCharacters(in: .whitespacesAndNewlines),
            faceitNickname: faceitNickname.trimmingCharacters(in: .whitespacesAndNewlines),
            faceitGame: faceitGame,
            useDemoData: useDemoData,
            autoRefreshMinutes: autoRefreshMinutes,
            notificationsEnabled: notificationsEnabled
        )
        viewModel.applyConfig(updated, syncToWatch: true)
        savedBannerVisible = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            savedBannerVisible = false
        }
    }
}
