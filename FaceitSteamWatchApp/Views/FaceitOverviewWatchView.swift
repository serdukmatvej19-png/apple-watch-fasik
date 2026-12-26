import SwiftUI
import WatchKit

struct FaceitOverviewWatchView: View {
    @EnvironmentObject private var viewModel: DashboardViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                headerBar

                if let stats = viewModel.snapshot.faceit {
                    eloHeroCard(stats: stats)
                    formStrip(results: stats.recentResults)
                    statsGrid(stats: stats)
                } else {
                    emptyStateCard
                }

                refreshButton
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 8)
        }
        .background(FaceitTheme.background.ignoresSafeArea())
    }

    private var headerBar: some View {
        HStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 2)
                .fill(FaceitTheme.heroGradient)
                .frame(width: 3, height: 14)

            Text("FACEIT")
                .font(.system(size: 12, weight: .black, design: .rounded))
                .tracking(0.8)
                .foregroundColor(FaceitTheme.textPrimary)

            Spacer()

            if viewModel.config.useDemoData {
                Text("DEMO")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .foregroundColor(FaceitTheme.accentOrange)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(FaceitTheme.accentOrange.opacity(0.16))
                    .clipShape(Capsule())
            } else if viewModel.isLoading {
                ProgressView()
                    .scaleEffect(0.6)
                    .tint(FaceitTheme.accentRed)
            }
        }
        .padding(.horizontal, 4)
    }

    private func eloHeroCard(stats: FaceitProfileStats) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                // Circular Elo progress ring + Level badge
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.08), lineWidth: 5)
                    Circle()
                        .trim(from: 0, to: max(0.06, stats.levelProgress))
                        .stroke(
                            FaceitTheme.heroGradient,
                            style: StrokeStyle(lineWidth: 5, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))

                    FaceitLevelBadge(level: stats.skillLevel, size: 34)
                }
                .frame(width: 52, height: 52)

                VStack(alignment: .leading, spacing: 2) {
                    Text(stats.nickname)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(FaceitTheme.textSecondary)
                        .lineLimit(1)

                    HStack(alignment: .firstTextBaseline, spacing: 3) {
                        Text("\(stats.elo)")
                            .font(.system(size: 24, weight: .heavy, design: .rounded))
                            .foregroundColor(FaceitTheme.textPrimary)
                            .minimumScaleFactor(0.7)
                            .lineLimit(1)

                        Text("ELO")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundColor(FaceitTheme.accentRed)
                    }

                    if let remaining = stats.eloToNextLevel {
                        Text("LVL \(stats.skillLevel + 1): +\(remaining)")
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundColor(FaceitTheme.textTertiary)
                    } else {
                        Text("MAX LEVEL 10")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .foregroundColor(FaceitTheme.accentRed)
                    }
                }
                Spacer(minLength: 0)
            }
        }
        .faceitCard(accentBorder: true, cornerRadius: 16, padding: 10)
    }

    private func formStrip(results: [Bool]) -> some View {
        HStack(spacing: 5) {
            Text("Форма")
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundColor(FaceitTheme.textSecondary)

            Spacer()

            ForEach(Array(results.prefix(5).enumerated()), id: \.offset) { _, isWin in
                Text(isWin ? "W" : "L")
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .frame(width: 18, height: 18)
                    .background(
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(isWin ? FaceitTheme.winGreen : FaceitTheme.lossRed)
                    )
            }
        }
        .faceitCard(cornerRadius: 12, padding: 8)
    }

    private func statsGrid(stats: FaceitProfileStats) -> some View {
        let columns = [
            GridItem(.flexible(), spacing: 6),
            GridItem(.flexible(), spacing: 6)
        ]

        return LazyVGrid(columns: columns, spacing: 6) {
            statTile(
                title: "WIN RATE",
                value: String(format: "%.1f%%", stats.winRatePercent),
                accent: stats.winRatePercent >= 50 ? FaceitTheme.winGreen : FaceitTheme.lossRed
            )
            statTile(
                title: "МАТЧИ",
                value: "\(stats.matches)",
                accent: FaceitTheme.textPrimary
            )
            statTile(
                title: "W / L",
                value: "\(stats.wins)/\(stats.losses)",
                accent: FaceitTheme.accentOrange
            )
            statTile(
                title: "K/D • HS",
                value: "\(stats.averageKD) • \(stats.averageHeadshotsPercent)%",
                accent: FaceitTheme.accentRed
            )
        }
    }

    private func statTile(title: String, value: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.system(size: 9, weight: .bold, design: .rounded))
                .foregroundColor(FaceitTheme.textTertiary)
                .lineLimit(1)

            Text(value)
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundColor(accent)
                .minimumScaleFactor(0.75)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .faceitCard(cornerRadius: 12, padding: 8)
    }

    private var emptyStateCard: some View {
        VStack(spacing: 6) {
            Image(systemName: "flame.fill")
                .font(.title3)
                .foregroundColor(FaceitTheme.accentRed)
            Text(viewModel.faceitError ?? "Настройте FACEIT на iPhone")
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .multilineTextAlignment(.center)
                .foregroundColor(FaceitTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .faceitCard(accentBorder: true, cornerRadius: 14, padding: 12)
    }

    private var refreshButton: some View {
        Button {
            WKInterfaceDevice.current().play(.click)
            Task {
                await viewModel.refresh(force: true)
            }
        } label: {
            HStack(spacing: 6) {
                if viewModel.isLoading {
                    ProgressView()
                        .scaleEffect(0.65)
                        .tint(.white)
                } else {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 11, weight: .bold))
                }
                Text(refreshLabel)
                    .font(.system(size: 11, weight: .bold, design: .rounded))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 7)
            .background(FaceitTheme.heroGradient)
            .foregroundColor(.white)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(viewModel.isLoading)
    }

    private var refreshLabel: String {
        if viewModel.isLoading { return "Обновление..." }
        guard let last = viewModel.snapshot.lastUpdated else { return "Обновить" }
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return "Обновить • \(formatter.string(from: last))"
    }
}
