import Foundation
import WatchConnectivity

final class WatchSessionManager: NSObject, ObservableObject {
    static let shared = WatchSessionManager()

    @Published private(set) var isReachable: Bool = false
    @Published private(set) var isWatchPaired: Bool = false
    @Published private(set) var isWatchAppInstalled: Bool = false
    @Published private(set) var lastSyncDate: Date?
    @Published private(set) var syncStatusMessage: String = "Ожидание подключения"

    var onConfigReceived: ((AppConfig) -> Void)?

    private override init() {
        super.init()
        activateSession()
    }

    func activateSession() {
        guard WCSession.isSupported() else {
            syncStatusMessage = "WatchConnectivity недоступен"
            return
        }
        let session = WCSession.default
        session.delegate = self
        session.activate()
    }

    func sendConfig(_ config: AppConfig) {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated else {
            activateSession()
            return
        }

        let payload = config.dictionaryRepresentation

        // Application context is guaranteed to be delivered even when the Watch app is not active
        do {
            try session.updateApplicationContext(payload)
            DispatchQueue.main.async {
                self.lastSyncDate = Date()
                self.syncStatusMessage = "Настройки переданы на часы"
            }
        } catch {
            DispatchQueue.main.async {
                self.syncStatusMessage = "Ошибка синхронизации: \(error.localizedDescription)"
            }
        }

        // Also send an immediate live message if reachable
        if session.isReachable {
            session.sendMessage(payload, replyHandler: nil) { _ in }
        }
    }

    private func updateState(from session: WCSession) {
        DispatchQueue.main.async {
            self.isReachable = session.isReachable
            #if os(iOS)
            self.isWatchPaired = session.isPaired
            self.isWatchAppInstalled = session.isWatchAppInstalled
            if !session.isPaired {
                self.syncStatusMessage = "Apple Watch не сопряжены"
            } else if !session.isWatchAppInstalled {
                self.syncStatusMessage = "Приложение не установлено на часы"
            } else if session.isReachable {
                self.syncStatusMessage = "Apple Watch на связи"
            } else {
                self.syncStatusMessage = "Часы готовы к фоновой синхронизации"
            }
            #else
            self.syncStatusMessage = session.isReachable ? "iPhone на связи" : "Автономный режим часов"
            #endif
        }
    }

    private func handleIncomingPayload(_ payload: [String: Any]) {
        guard let config = AppConfig.from(dictionary: payload) else { return }
        ConfigStore.shared.save(config)
        DispatchQueue.main.async {
            self.lastSyncDate = Date()
            self.syncStatusMessage = "Синхронизировано с iPhone"
            self.onConfigReceived?(config)
        }
    }
}

extension WatchSessionManager: WCSessionDelegate {
    func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: Error?
    ) {
        updateState(from: session)
        if !session.receivedApplicationContext.isEmpty {
            handleIncomingPayload(session.receivedApplicationContext)
        }
    }

    func sessionReachabilityDidChange(_ session: WCSession) {
        updateState(from: session)
    }

    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        handleIncomingPayload(applicationContext)
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        handleIncomingPayload(message)
    }

    #if os(iOS)
    func sessionDidBecomeInactive(_ session: WCSession) {
        updateState(from: session)
    }

    func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }

    func sessionWatchStateDidChange(_ session: WCSession) {
        updateState(from: session)
    }
    #endif
}
