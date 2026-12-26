import SwiftUI

struct CompanionDashboardView: View {
    @EnvironmentObject private var viewModel: DashboardViewModel
    @ObservedObject private var sessionManager = WatchSessionManager.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    watchConnectionBanner

                    faceitSection

                    notificationsSection
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(FaceitTheme.background.ignoresSafeArea())
            .navigationTitle("FACEIT Watch")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        Task { await viewModel.refresh(force: true) }
                    } label: {
                        if viewModel.isLoading {
                            ProgressView()
                                .tint(FaceitTheme.accentRed)
                        } else {
                            Image(systemName: "arrow.clockwise")
                                .foregroundColor(FaceitTheme.accentRed)
                        }
                    }
                }
            }
            .refreshable {
                await viewModel.refresh(force: true)
            }
        }
    }

    private var watchConnectionBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "applewatch")
                .font(.title3)
                .foregroundColor(sessionManager.isWatchAppInstalled ? FaceitTheme.accentRed : FaceitTheme.textSecondary)

            VStack(alignment: .leading, spacing: 2) {
                Text("Apple Watch")
                    .font(.subheadline.bold())
                    .foregroundColor(FaceitTheme.textPrimary)
                Text(sessionManager.syncStatusMessage)
                    .font(.caption)
                    .foregroundColor(FaceitTheme.textSecondary)
            }

            Spacer()

            if viewModel.config.useDemoData {
                Text("DEMO")
                    .font(.caption2.bold())
                    .foregroundColor(FaceitTheme.accentOrange)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(FaceitTheme.accentOrange.opacity(0.18))
                    .clipShape(Capsule())
            }
        }
        .faceitCard(cornerRadius: 16, padding: 14)
    }

    private var faceitSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(title: "FACEIT СТАТИСТИКА", color: FaceitTheme.accentRed)

            if let stats = viewModel.snapshot.faceit {
                VStack(spacing: 14) {
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .stroke(Color.white.opacity(0.08), lineWidth: 7)
                            Circle()
                                .trim(from: 0, to: max(0.06, stats.levelProgress))
                                .stroke(
                                    FaceitTheme.heroGradient,
                                    style: StrokeStyle(lineWidth: 7, lineCap: .round)
                                )
                                .rotationEffect(.degrees(-90))

                            FaceitLevelBadge(level: stats.skillLevel, size: 46)
                        }
                        .frame(width: 72, height: 72)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(stats.nickname)
                                .font(.headline)
                                .foregroundColor(FaceitTheme.textSecondary)

                            HStack(alignment: .firstTextBaseline, spacing: 6) {
                                Text("\(stats.elo)")
                                    .font(.system(size: 36, weight: .heavy, design: .rounded))
                                    .foregroundColor(FaceitTheme.textPrimary)
                                Text("ELO")
                                    .font(.subheadline.bold())
                                    .foregroundColor(FaceitTheme.accentRed)
                            }

                            if let next = stats.eloToNextLevel {
                                Text("До уровня \(stats.skillLevel + 1): +\(next) Elo")
                                    .font(.caption)
                                    .foregroundColor(FaceitTheme.textTertiary)
                            } else {
                                Text("Максимальный уровень 10")
                                    .font(.caption.bold())
                                    .foregroundColor(FaceitTheme.accentRed)
                            }
                        }

                        Spacer()
                    }

                    // Recent form pills
                    HStack {
                        Text("Последние 5 матчей")
                            .font(.caption)
                            .foregroundColor(FaceitTheme.textSecondary)
                        Spacer()
                        HStack(spacing: 6) {
                            ForEach(Array(stats.recentResults.prefix(5).enumerated()), id: \.offset) { _, win in
                                Text(win ? "W" : "L")
                                    .font(.caption2.bold())
                                    .foregroundColor(.white)
                                    .frame(width: 24, height: 24)
                                    .background(
                                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                                            .fill(win ? FaceitTheme.winGreen : FaceitTheme.lossRed)
                                    )
                            }
                        }
                    }

                    // 2x2 KPI metrics
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        metricCard(
                            title: "Win Rate",
                            value: String(format: "%.1f%%", stats.winRatePercent),
                            color: stats.winRatePercent >= 50 ? FaceitTheme.winGreen : FaceitTheme.lossRed
                        )
                        metricCard(
                            title: "Матчи",
                            value: "\(stats.matches)",
                            color: FaceitTheme.textPrimary
                        )
                        metricCard(
                            title: "Победы / Поражения",
                            value: "\(stats.wins)W / \(stats.losses)L",
                            color: FaceitTheme.accentOrange
                        )
                        metricCard(
                            title: "Avg K/D • HS%",
                            value: "\(stats.averageKD) • \(stats.averageHeadshotsPercent)%",
                            color: FaceitTheme.accentRed
                        )
                    }
                }
                .faceitCard(accentBorder: true, cornerRadius: 18, padding: 16)
            } else {
                Text(viewModel.faceitError ?? "Откройте вкладку «Настройки», чтобы ввести FACEIT API Key и никнейм.")
                    .font(.subheadline)
                    .foregroundColor(FaceitTheme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .faceitCard(cornerRadius: 16, padding: 14)
            }
        }
    }

    private var notificationsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                sectionHeader(title: "СОБЫТИЯ ELO И МАТЧЕЙ", color: FaceitTheme.accentOrange)
                Spacer()
                if !viewModel.snapshot.notifications.isEmpty {
                    Button("Очистить") {
                        viewModel.clearNotifications()
                    }
                    .font(.caption.bold())
                    .foregroundColor(FaceitTheme.accentRed)
                }
            }

            if viewModel.snapshot.notifications.isEmpty {
                Text("Событий пока нет. При изменении Elo или завершении матча FACEIT уведомления появятся здесь и на Apple Watch.")
                    .font(.caption)
                    .foregroundColor(FaceitTheme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .faceitCard(cornerRadius: 14, padding: 14)
            } else {
                ForEach(viewModel.snapshot.notifications.prefix(6)) { item in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: item.category.iconName)
                            .foregroundColor(item.category.tintColor)
                            .frame(width: 28, height: 28)
                            .background(item.category.tintColor.opacity(0.15))
                            .clipShape(Circle())

                        VStack(alignment: .leading, spacing: 3) {
                            HStack {
                                Text(item.title)
                                    .font(.subheadline.bold())
                                    .foregroundColor(FaceitTheme.textPrimary)
                                Spacer()
                                Text(item.relativeTime)
                                    .font(.caption2)
                                    .foregroundColor(FaceitTheme.textTertiary)
                            }
                            Text(item.body)
                                .font(.caption)
                                .foregroundColor(FaceitTheme.textSecondary)
                        }
                    }
                    .faceitCard(accentBorder: !item.isRead, cornerRadius: 14, padding: 12)
                }
            }
        }
    }

    private func sectionHeader(title: String, color: Color) -> some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 2)
                .fill(color)
                .frame(width: 4, height: 16)
            Text(title)
                .font(.caption.weight(.black))
                .tracking(1.0)
                .foregroundColor(FaceitTheme.textSecondary)
        }
    }

    private func metricCard(title: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption2)
                .foregroundColor(FaceitTheme.textTertiary)
            Text(value)
                .font(.headline.weight(.heavy))
                .foregroundColor(color)
                .minimumScaleFactor(0.8)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(Color.black.opacity(0.35))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
