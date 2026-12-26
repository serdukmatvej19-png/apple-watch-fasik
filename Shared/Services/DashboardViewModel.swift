import Foundation
import Combine

@MainActor
final class DashboardViewModel: ObservableObject {
    @Published var config: AppConfig
    @Published var snapshot: DashboardSnapshot
    @Published var isLoading: Bool = false
    @Published var faceitError: String?

    private let faceitService = FaceitAPIService()
    private let cacheKey = "faceit_watch_snapshot_cache_v2"
    private var autoRefreshTimer: Timer?

    var unreadNotificationsCount: Int {
        snapshot.notifications.filter { !$0.isRead }.count
    }

    init() {
        let savedConfig = ConfigStore.shared.load()
        self.config = savedConfig

        if savedConfig.useDemoData {
            self.snapshot = .demo
        } else if let cached = Self.loadCachedSnapshot(key: "faceit_watch_snapshot_cache_v2") {
            self.snapshot = cached
        } else {
            self.snapshot = .empty
        }

        WatchSessionManager.shared.onConfigReceived = { [weak self] incomingConfig in
            Task { @MainActor in
                guard let self else { return }
                self.config = incomingConfig
                ConfigStore.shared.save(incomingConfig)
                self.restartAutoRefresh()
                await self.refresh(force: true)
            }
        }

        if savedConfig.notificationsEnabled {
            NotificationManager.shared.requestAuthorization()
        }

        restartAutoRefresh()
    }

    deinit {
        autoRefreshTimer?.invalidate()
    }

    func applyConfig(_ newConfig: AppConfig, syncToWatch: Bool = true) {
        config = newConfig
        ConfigStore.shared.save(newConfig)

        if newConfig.notificationsEnabled {
            NotificationManager.shared.requestAuthorization()
        }

        if syncToWatch {
            WatchSessionManager.shared.sendConfig(newConfig)
        }

        restartAutoRefresh()

        Task {
            await refresh(force: true)
        }
    }

    func markAllNotificationsRead() {
        for idx in snapshot.notifications.indices {
            snapshot.notifications[idx].isRead = true
        }
        saveCachedSnapshot(snapshot)
    }

    func clearNotifications() {
        snapshot.notifications.removeAll()
        saveCachedSnapshot(snapshot)
    }

    func refreshIfStale() async {
        guard let last = snapshot.lastUpdated else {
            await refresh(force: true)
            return
        }
        let maxAge = TimeInterval(max(1, config.autoRefreshMinutes) * 60)
        if Date().timeIntervalSince(last) >= maxAge {
            await refresh(force: false)
        }
    }

    func refresh(force: Bool = true) async {
        if isLoading && !force { return }
        isLoading = true
        faceitError = nil

        defer {
            isLoading = false
        }

        if config.useDemoData {
            var demo = DashboardSnapshot.demo
            demo.lastUpdated = Date()
            snapshot = demo
            return
        }

        guard config.hasFaceitCredentials else {
            snapshot = DashboardSnapshot(faceit: nil, notifications: snapshot.notifications, lastUpdated: Date())
            faceitError = "Укажите FACEIT API Key и никнейм в настройках"
            return
        }

        let previous = snapshot
        var fetchedFaceit: FaceitProfileStats? = previous.faceit

        do {
            fetchedFaceit = try await faceitService.fetchProfileAndStats(
                apiKey: config.faceitAPIKey,
                nickname: config.faceitNickname,
                preferredGame: config.faceitGame
            )
        } catch {
            faceitError = error.localizedDescription
        }

        let changeAlerts = NotificationManager.shared.detectChanges(
            previous: previous,
            newFaceit: fetchedFaceit,
            sendPush: config.notificationsEnabled
        )

        let mergedAlerts = mergeNotifications(
            existing: previous.notifications,
            incoming: changeAlerts
        )

        let updatedSnapshot = DashboardSnapshot(
            faceit: fetchedFaceit,
            notifications: mergedAlerts,
            lastUpdated: Date()
        )
        snapshot = updatedSnapshot
        saveCachedSnapshot(updatedSnapshot)
    }

    private func mergeNotifications(
        existing: [WatchNotificationItem],
        incoming: [WatchNotificationItem]
    ) -> [WatchNotificationItem] {
        var byId: [String: WatchNotificationItem] = [:]
        for item in existing {
            byId[item.id] = item
        }
        for item in incoming {
            if byId[item.id] == nil {
                byId[item.id] = item
            }
        }
        return Array(
            byId.values
                .sorted(by: { $0.timestamp > $1.timestamp })
                .prefix(25)
        )
    }

    private func restartAutoRefresh() {
        autoRefreshTimer?.invalidate()
        let interval = TimeInterval(max(1, config.autoRefreshMinutes) * 60)
        autoRefreshTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                await self?.refresh(force: false)
            }
        }
    }

    private func saveCachedSnapshot(_ snapshot: DashboardSnapshot) {
        if let data = try? JSONEncoder().encode(snapshot) {
            UserDefaults.standard.set(data, forKey: cacheKey)
        }
    }

    private static func loadCachedSnapshot(key: String) -> DashboardSnapshot? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(DashboardSnapshot.self, from: data)
    }
}
