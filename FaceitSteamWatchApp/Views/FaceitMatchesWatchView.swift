import SwiftUI

struct FaceitMatchesWatchView: View {
    @EnvironmentObject private var viewModel: DashboardViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 7) {
                HStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(FaceitTheme.accentRed)
                        .frame(width: 3, height: 14)

                    Text("МАТЧИ")
                        .font(.system(size: 12, weight: .black, design: .rounded))
                        .tracking(0.8)
                        .foregroundColor(FaceitTheme.textPrimary)

                    Spacer()

                    if let count = viewModel.snapshot.faceit?.recentMatches.count, count > 0 {
                        Text("Последние \(count)")
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundColor(FaceitTheme.textTertiary)
                    }
                }
                .padding(.horizontal, 4)

                if let matches = viewModel.snapshot.faceit?.recentMatches, !matches.isEmpty {
                    ForEach(matches) { match in
                        matchRow(match)
                    }
                } else {
                    VStack(spacing: 6) {
                        Image(systemName: "list.bullet.rectangle")
                            .font(.title3)
                            .foregroundColor(FaceitTheme.accentRed)
                        Text("Нет данных о последних матчах")
                            .font(.system(size: 11, design: .rounded))
                            .foregroundColor(FaceitTheme.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .faceitCard(cornerRadius: 14, padding: 14)
                }
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 8)
        }
        .background(FaceitTheme.background.ignoresSafeArea())
    }

    private func matchRow(_ match: FaceitMatchSummary) -> some View {
        HStack(spacing: 8) {
            // W/L vertical accent stripe
            RoundedRectangle(cornerRadius: 3)
                .fill(match.isWin ? FaceitTheme.winGreen : FaceitTheme.lossRed)
                .frame(width: 4)

            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(match.formattedMap)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(FaceitTheme.textPrimary)
                        .lineLimit(1)

                    Spacer()

                    Text(match.score)
                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                        .foregroundColor(match.isWin ? FaceitTheme.winGreen : FaceitTheme.lossRed)
                }

                HStack(spacing: 6) {
                    Text("\(match.kills)/\(match.deaths)/\(match.assists)")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundColor(FaceitTheme.textSecondary)

                    Text("K/D \(match.kdRatio)")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundColor(FaceitTheme.accentOrange)

                    Spacer()

                    Text(match.relativeTime)
                        .font(.system(size: 9, design: .rounded))
                        .foregroundColor(FaceitTheme.textTertiary)
                        .lineLimit(1)
                }
            }
        }
        .faceitCard(cornerRadius: 12, padding: 8)
    }
}
