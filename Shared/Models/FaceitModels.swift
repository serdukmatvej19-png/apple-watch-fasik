import Foundation

// MARK: - Flexible JSON Value for FACEIT dynamic stats dictionaries

enum FlexibleJSONValue: Codable, Equatable {
    case string(String)
    case int(Int)
    case double(Double)
    case bool(Bool)
    case array([FlexibleJSONValue])
    case object([String: FlexibleJSONValue])
    case null

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else if let value = try? container.decode(String.self) {
            self = .string(value)
        } else if let value = try? container.decode(Int.self) {
            self = .int(value)
        } else if let value = try? container.decode(Double.self) {
            self = .double(value)
        } else if let value = try? container.decode(Bool.self) {
            self = .bool(value)
        } else if let value = try? container.decode([FlexibleJSONValue].self) {
            self = .array(value)
        } else if let value = try? container.decode([String: FlexibleJSONValue].self) {
            self = .object(value)
        } else {
            self = .null
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .string(let v): try container.encode(v)
        case .int(let v): try container.encode(v)
        case .double(let v): try container.encode(v)
        case .bool(let v): try container.encode(v)
        case .array(let v): try container.encode(v)
        case .object(let v): try container.encode(v)
        case .null: try container.encodeNil()
        }
    }

    var stringValue: String? {
        switch self {
        case .string(let v): return v
        case .int(let v): return String(v)
        case .double(let v): return String(v)
        case .bool(let v): return v ? "true" : "false"
        default: return nil
        }
    }

    var intValue: Int? {
        switch self {
        case .int(let v): return v
        case .double(let v): return Int(v)
        case .string(let v):
            let cleaned = v.replacingOccurrences(of: ",", with: "").trimmingCharacters(in: .whitespaces)
            return Int(cleaned) ?? Double(cleaned).map { Int($0) }
        default: return nil
        }
    }

    var doubleValue: Double? {
        switch self {
        case .double(let v): return v
        case .int(let v): return Double(v)
        case .string(let v):
            let cleaned = v.replacingOccurrences(of: "%", with: "").replacingOccurrences(of: ",", with: ".")
            return Double(cleaned.trimmingCharacters(in: .whitespaces))
        default: return nil
        }
    }

    var stringArrayValue: [String] {
        if case .array(let items) = self {
            return items.compactMap { $0.stringValue }
        }
        return []
    }
}

// MARK: - FACEIT Data API v4 DTOs

struct FaceitPlayerResponse: Decodable {
    let playerId: String
    let nickname: String
    let avatar: String?
    let country: String?
    let games: [String: FaceitGameDetail]?

    enum CodingKeys: String, CodingKey {
        case playerId = "player_id"
        case nickname
        case avatar
        case country
        case games
    }
}

struct FaceitGameDetail: Decodable {
    let region: String?
    let skillLevel: Int?
    let faceitElo: Int?

    enum CodingKeys: String, CodingKey {
        case region
        case skillLevel = "skill_level"
        case faceitElo = "faceit_elo"
    }
}

struct FaceitPlayerStatsResponse: Decodable {
    let playerId: String?
    let gameId: String?
    let lifetime: [String: FlexibleJSONValue]?

    enum CodingKeys: String, CodingKey {
        case playerId = "player_id"
        case gameId = "game_id"
        case lifetime
    }
}

struct FaceitMatchStatsListResponse: Decodable {
    let items: [FaceitMatchStatsItem]
}

struct FaceitMatchStatsItem: Decodable {
    let stats: [String: FlexibleJSONValue]
}

// MARK: - App Domain Models

struct FaceitMatchSummary: Identifiable, Codable, Equatable {
    let id: String
    let mapName: String
    let score: String
    let isWin: Bool
    let kills: Int
    let deaths: Int
    let assists: Int
    let kdRatio: String
    let headshotPercent: Int
    let finishedAt: Date

    var formattedMap: String {
        let stripped = mapName
            .replacingOccurrences(of: "de_", with: "")
            .replacingOccurrences(of: "cs_", with: "")
        return stripped.capitalized
    }

    var relativeTime: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: finishedAt, relativeTo: Date())
    }
}

struct FaceitProfileStats: Codable, Equatable {
    let playerId: String
    let nickname: String
    let avatarURL: String?
    let country: String
    let gameId: String
    let elo: Int
    let skillLevel: Int
    let matches: Int
    let wins: Int
    let losses: Int
    let winRatePercent: Double
    let averageKD: String
    let averageHeadshotsPercent: Int
    let currentWinStreak: Int
    let recentResults: [Bool]
    let recentMatches: [FaceitMatchSummary]

    /// Progress (0.0...1.0) within the current FACEIT Elo bracket (CS2 official brackets)
    var levelProgress: Double {
        let bounds = FaceitEloBrackets.bounds(for: skillLevel)
        guard bounds.upper > bounds.lower else { return 1.0 }
        let clamped = Double(max(bounds.lower, min(bounds.upper, elo)))
        return (clamped - Double(bounds.lower)) / Double(bounds.upper - bounds.lower)
    }

    var eloToNextLevel: Int? {
        guard skillLevel < 10 else { return nil }
        let upper = FaceitEloBrackets.bounds(for: skillLevel).upper
        return max(0, upper - elo + 1)
    }
}

enum FaceitEloBrackets {
    /// FACEIT CS2 Elo thresholds for levels 1..10
    static func bounds(for level: Int) -> (lower: Int, upper: Int) {
        switch level {
        case 1: return (100, 500)
        case 2: return (501, 750)
        case 3: return (751, 900)
        case 4: return (901, 1050)
        case 5: return (1051, 1200)
        case 6: return (1201, 1350)
        case 7: return (1351, 1530)
        case 8: return (1531, 1750)
        case 9: return (1751, 2000)
        default: return (2001, 2001)
        }
    }
}
