import Foundation
import SwiftUI

enum WatchAlertCategory: String, Codable {
    case faceitElo
    case faceitMatch

    var iconName: String {
        switch self {
        case .faceitElo: return "flame.fill"
        case .faceitMatch: return "trophy.fill"
        }
    }

    var tintColor: Color {
        switch self {
        case .faceitElo: return FaceitTheme.accentRed
        case .faceitMatch: return FaceitTheme.accentOrange
        }
    }
}

struct WatchNotificationItem: Identifiable, Codable, Equatable {
    let id: String
    let category: WatchAlertCategory
    let title: String
    let body: String
    let timestamp: Date
    var isRead: Bool

    var relativeTime: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: timestamp, relativeTo: Date())
    }
}

struct DashboardSnapshot: Codable, Equatable {
    var faceit: FaceitProfileStats?
    var notifications: [WatchNotificationItem]
    var lastUpdated: Date?

    static let empty = DashboardSnapshot(
        faceit: nil,
        notifications: [],
        lastUpdated: nil
    )

    static var demo: DashboardSnapshot {
        let now = Date()
        let matches: [FaceitMatchSummary] = [
            FaceitMatchSummary(
                id: "demo-1",
                mapName: "de_mirage",
                score: "13 - 9",
                isWin: true,
                kills: 24,
                deaths: 14,
                assists: 6,
                kdRatio: "1.71",
                headshotPercent: 54,
                finishedAt: now.addingTimeInterval(-35 * 60)
            ),
            FaceitMatchSummary(
                id: "demo-2",
                mapName: "de_ancient",
                score: "13 - 11",
                isWin: true,
                kills: 19,
                deaths: 16,
                assists: 4,
                kdRatio: "1.19",
                headshotPercent: 47,
                finishedAt: now.addingTimeInterval(-2.5 * 3600)
            ),
            FaceitMatchSummary(
                id: "demo-3",
                mapName: "de_inferno",
                score: "9 - 13",
                isWin: false,
                kills: 15,
                deaths: 18,
                assists: 3,
                kdRatio: "0.83",
                headshotPercent: 40,
                finishedAt: now.addingTimeInterval(-6 * 3600)
            ),
            FaceitMatchSummary(
                id: "demo-4",
                mapName: "de_anubis",
                score: "13 - 7",
                isWin: true,
                kills: 22,
                deaths: 12,
                assists: 5,
                kdRatio: "1.83",
                headshotPercent: 61,
                finishedAt: now.addingTimeInterval(-21 * 3600)
            ),
            FaceitMatchSummary(
                id: "demo-5",
                mapName: "de_nuke",
                score: "11 - 13",
                isWin: false,
                kills: 18,
                deaths: 19,
                assists: 7,
                kdRatio: "0.95",
                headshotPercent: 44,
                finishedAt: now.addingTimeInterval(-30 * 3600)
            )
        ]

        let faceitDemo = FaceitProfileStats(
            playerId: "demo-player",
            nickname: "s1mple_watch",
            avatarURL: nil,
            country: "RU",
            gameId: "cs2",
            elo: 1894,
            skillLevel: 9,
            matches: 842,
            wins: 476,
            losses: 366,
            winRatePercent: 56.5,
            averageKD: "1.24",
            averageHeadshotsPercent: 51,
            currentWinStreak: 2,
            recentResults: [true, true, false, true, false],
            recentMatches: matches
        )

        let demoNotifications: [WatchNotificationItem] = [
            WatchNotificationItem(
                id: "notif-1",
                category: .faceitElo,
                title: "FACEIT Elo +26",
                body: "Победа на Mirage (13 - 9). Текущий Elo: 1894",
                timestamp: now.addingTimeInterval(-34 * 60),
                isRead: false
            ),
            WatchNotificationItem(
                id: "notif-2",
                category: .faceitMatch,
                title: "Матч FACEIT: Победа",
                body: "Ancient (13 - 11) • K/D 1.19",
                timestamp: now.addingTimeInterval(-2.5 * 3600),
                isRead: true
            )
        ]

        return DashboardSnapshot(
            faceit: faceitDemo,
            notifications: demoNotifications,
            lastUpdated: now
        )
    }
}
