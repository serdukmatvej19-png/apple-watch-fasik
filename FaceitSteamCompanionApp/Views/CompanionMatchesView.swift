import SwiftUI

struct CompanionMatchesView: View {
    @EnvironmentObject private var viewModel: DashboardViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 10) {
                    if let matches = viewModel.snapshot.faceit?.recentMatches, !matches.isEmpty {
                        ForEach(matches) { match in
                            HStack(spacing: 12) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(match.isWin ? FaceitTheme.winGreen : FaceitTheme.lossRed)
                                    .frame(width: 5)

                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(match.formattedMap)
                                            .font(.headline)
                                            .foregroundColor(FaceitTheme.textPrimary)
                                        Spacer()
                                        Text(match.score)
                                            .font(.headline.weight(.heavy))
                                            .foregroundColor(match.isWin ? FaceitTheme.winGreen : FaceitTheme.lossRed)
                                    }

                                    HStack(spacing: 12) {
                                        Label("\(match.kills)/\(match.deaths)/\(match.assists)", systemImage: "scope")
                                            .font(.caption.monospacedDigit())
                                            .foregroundColor(FaceitTheme.textSecondary)

                                        Text("K/D \(match.kdRatio)")
                                            .font(.caption.bold())
                                            .foregroundColor(FaceitTheme.accentOrange)

                                        Text("HS \(match.headshotPercent)%")
                                            .font(.caption)
                                            .foregroundColor(FaceitTheme.textSecondary)

                                        Spacer()

                                        Text(match.relativeTime)
                                            .font(.caption2)
                                            .foregroundColor(FaceitTheme.textTertiary)
                                    }
                                }
                            }
                            .faceitCard(cornerRadius: 14, padding: 12)
                        }
                    } else {
                        VStack(spacing: 10) {
                            Image(systemName: "trophy.fill")
                                .font(.largeTitle)
                                .foregroundColor(FaceitTheme.accentRed)
                            Text("Нет загруженных матчей FACEIT")
                                .font(.headline)
                            Text("Включите демо-режим или введите FACEIT API Key в настройках.")
                                .font(.caption)
                                .foregroundColor(FaceitTheme.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 60)
                    }
                }
                .padding(16)
            }
            .background(FaceitTheme.background.ignoresSafeArea())
            .navigationTitle("Последние матчи")
            .refreshable {
                await viewModel.refresh(force: true)
            }
        }
    }
}
