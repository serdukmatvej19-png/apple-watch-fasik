import Foundation
import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()

    private init() {}

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    func postLocalNotification(id: String, title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    /// Detects FACEIT Elo changes and newly finished matches between snapshots.
    func detectChanges(
        previous: DashboardSnapshot,
        newFaceit: FaceitProfileStats?,
        sendPush: Bool
    ) -> [WatchNotificationItem] {
        var generated: [WatchNotificationItem] = []
        let now = Date()

        guard let oldF = previous.faceit, let newF = newFaceit, oldF.playerId == newF.playerId else {
            return generated
        }

        let eloDelta = newF.elo - oldF.elo
        if eloDelta != 0 {
            let sign = eloDelta > 0 ? "+" : ""
            let title = "FACEIT Elo \(sign)\(eloDelta)"
            let body = "Уровень \(newF.skillLevel) • Текущий Elo: \(newF.elo)"
            let item = WatchNotificationItem(
                id: "faceit-elo-\(newF.elo)-\(Int(now.timeIntervalSince1970))",
                category: .faceitElo,
                title: title,
                body: body,
                timestamp: now,
                isRead: false
            )
            generated.append(item)
            if sendPush {
                postLocalNotification(id: item.id, title: title, body: body)
            }
        } else if let latestMatch = newF.recentMatches.first,
                  let prevMatch = oldF.recentMatches.first,
                  latestMatch.id != prevMatch.id {
            let outcome = latestMatch.isWin ? "Победа" : "Поражение"
            let title = "Матч FACEIT: \(outcome)"
            let body = "\(latestMatch.formattedMap) (\(latestMatch.score)) • K/D \(latestMatch.kdRatio)"
            let item = WatchNotificationItem(
                id: "faceit-match-\(latestMatch.id)",
                category: .faceitMatch,
                title: title,
                body: body,
                timestamp: now,
                isRead: false
            )
            generated.append(item)
            if sendPush {
                postLocalNotification(id: item.id, title: title, body: body)
            }
        }

        return generated
    }
}
