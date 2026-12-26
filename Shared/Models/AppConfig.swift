import Foundation

struct AppConfig: Codable, Equatable {
    var faceitAPIKey: String
    var faceitNickname: String
    var faceitGame: String
    var useDemoData: Bool
    var autoRefreshMinutes: Int
    var notificationsEnabled: Bool

    static let defaultConfig = AppConfig(
        faceitAPIKey: "",
        faceitNickname: "",
        faceitGame: "cs2",
        useDemoData: true,
        autoRefreshMinutes: 5,
        notificationsEnabled: true
    )

    var hasFaceitCredentials: Bool {
        !faceitAPIKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !faceitNickname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var dictionaryRepresentation: [String: Any] {
        [
            "faceitAPIKey": faceitAPIKey,
            "faceitNickname": faceitNickname,
            "faceitGame": faceitGame,
            "useDemoData": useDemoData,
            "autoRefreshMinutes": autoRefreshMinutes,
            "notificationsEnabled": notificationsEnabled
        ]
    }

    static func from(dictionary: [String: Any]) -> AppConfig? {
        guard dictionary["faceitNickname"] != nil || dictionary["faceitAPIKey"] != nil else {
            return nil
        }
        return AppConfig(
            faceitAPIKey: (dictionary["faceitAPIKey"] as? String) ?? "",
            faceitNickname: (dictionary["faceitNickname"] as? String) ?? "",
            faceitGame: (dictionary["faceitGame"] as? String) ?? "cs2",
            useDemoData: (dictionary["useDemoData"] as? Bool) ?? false,
            autoRefreshMinutes: (dictionary["autoRefreshMinutes"] as? Int) ?? 5,
            notificationsEnabled: (dictionary["notificationsEnabled"] as? Bool) ?? true
        )
    }
}

final class ConfigStore {
    static let shared = ConfigStore()
    private let key = "faceit_watch_config_v2"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> AppConfig {
        guard let data = defaults.data(forKey: key),
              let config = try? JSONDecoder().decode(AppConfig.self, from: data) else {
            return .defaultConfig
        }
        return config
    }

    func save(_ config: AppConfig) {
        if let data = try? JSONEncoder().encode(config) {
            defaults.set(data, forKey: key)
        }
    }
}
