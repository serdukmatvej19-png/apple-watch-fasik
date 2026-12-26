import Foundation

enum FaceitAPIError: LocalizedError {
    case missingCredentials
    case invalidURL
    case unauthorized
    case playerNotFound(String)
    case httpError(Int)
    case decodingError

    var errorDescription: String? {
        switch self {
        case .missingCredentials:
            return "Укажите FACEIT API Key и никнейм"
        case .invalidURL:
            return "Некорректный URL FACEIT API"
        case .unauthorized:
            return "Неверный FACEIT API Key (401)"
        case .playerNotFound(let nick):
            return "Игрок FACEIT «\(nick)» не найден"
        case .httpError(let code):
            return "Ошибка FACEIT API (HTTP \(code))"
        case .decodingError:
            return "Не удалось разобрать ответ FACEIT API"
        }
    }
}

final class FaceitAPIService {
    private let baseURL = "https://open.faceit.com/data/v4"
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchProfileAndStats(
        apiKey: String,
        nickname: String,
        preferredGame: String = "cs2"
    ) async throws -> FaceitProfileStats {
        let trimmedKey = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNick = nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedKey.isEmpty, !trimmedNick.isEmpty else {
            throw FaceitAPIError.missingCredentials
        }

        // 1. Lookup player profile by nickname
        guard let encodedNick = trimmedNick.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let playerURL = URL(string: "\(baseURL)/players?nickname=\(encodedNick)") else {
            throw FaceitAPIError.invalidURL
        }

        let player: FaceitPlayerResponse = try await performRequest(
            url: playerURL,
            apiKey: trimmedKey,
            notFoundContext: trimmedNick
        )

        // Choose game: preferredGame (cs2) -> csgo -> first available
        let selectedGameId: String
        let gameDetail: FaceitGameDetail?
        if let preferred = player.games?[preferredGame] {
            selectedGameId = preferredGame
            gameDetail = preferred
        } else if let cs2 = player.games?["cs2"] {
            selectedGameId = "cs2"
            gameDetail = cs2
        } else if let csgo = player.games?["csgo"] {
            selectedGameId = "csgo"
            gameDetail = csgo
        } else if let first = player.games?.first {
            selectedGameId = first.key
            gameDetail = first.value
        } else {
            selectedGameId = preferredGame
            gameDetail = nil
        }

        // 2. Fetch lifetime stats and recent match stats in parallel
        async let lifetimeTask = fetchLifetimeStats(
            playerId: player.playerId,
            gameId: selectedGameId,
            apiKey: trimmedKey
        )
        async let matchesTask = fetchRecentMatches(
            playerId: player.playerId,
            gameId: selectedGameId,
            apiKey: trimmedKey,
            limit: 10
        )

        let lifetimeResponse = try? await lifetimeTask
        let recentMatches = (try? await matchesTask) ?? []

        let lifetime = lifetimeResponse?.lifetime ?? [:]
        let totalMatches = lifetime["Matches"]?.intValue ?? 0
        let totalWins = lifetime["Wins"]?.intValue ?? 0
        let totalLosses = max(0, totalMatches - totalWins)

        let winRate: Double
        if let apiWinRate = lifetime["Win Rate %"]?.doubleValue {
            winRate = apiWinRate
        } else if totalMatches > 0 {
            winRate = (Double(totalWins) / Double(totalMatches)) * 100.0
        } else {
            winRate = 0.0
        }

        let avgKD = lifetime["Average K/D Ratio"]?.stringValue ?? "0.00"
        let avgHS = lifetime["Average Headshots %"]?.intValue ?? 0
        let winStreak = lifetime["Current Win Streak"]?.intValue ?? 0

        let recentResults: [Bool]
        if let rawResults = lifetime["Recent Results"]?.stringArrayValue, !rawResults.isEmpty {
            recentResults = rawResults.map { $0 == "1" || $0.lowercased() == "w" }
        } else {
            recentResults = Array(recentMatches.prefix(5).map { $0.isWin })
        }

        return FaceitProfileStats(
            playerId: player.playerId,
            nickname: player.nickname,
            avatarURL: player.avatar,
            country: (player.country ?? "").uppercased(),
            gameId: selectedGameId,
            elo: gameDetail?.faceitElo ?? 0,
            skillLevel: gameDetail?.skillLevel ?? 1,
            matches: totalMatches,
            wins: totalWins,
            losses: totalLosses,
            winRatePercent: winRate,
            averageKD: avgKD,
            averageHeadshotsPercent: avgHS,
            currentWinStreak: winStreak,
            recentResults: recentResults,
            recentMatches: recentMatches
        )
    }

    private func fetchLifetimeStats(
        playerId: String,
        gameId: String,
        apiKey: String
    ) async throws -> FaceitPlayerStatsResponse {
        guard let url = URL(string: "\(baseURL)/players/\(playerId)/stats/\(gameId)") else {
            throw FaceitAPIError.invalidURL
        }
        return try await performRequest(url: url, apiKey: apiKey)
    }

    private func fetchRecentMatches(
        playerId: String,
        gameId: String,
        apiKey: String,
        limit: Int
    ) async throws -> [FaceitMatchSummary] {
        guard let url = URL(string: "\(baseURL)/players/\(playerId)/games/\(gameId)/stats?limit=\(limit)") else {
            throw FaceitAPIError.invalidURL
        }

        let response: FaceitMatchStatsListResponse = try await performRequest(url: url, apiKey: apiKey)

        return response.items.enumerated().map { index, item in
            let stats = item.stats
            let matchId = stats["Match Id"]?.stringValue ?? "match-\(index)"
            let map = stats["Map"]?.stringValue ?? "Unknown"
            let score = stats["Score"]?.stringValue ?? "-"
            let resultRaw = stats["Result"]?.stringValue ?? "0"
            let isWin = resultRaw == "1" || resultRaw.lowercased() == "win"
            let kills = stats["Kills"]?.intValue ?? 0
            let deaths = stats["Deaths"]?.intValue ?? 0
            let assists = stats["Assists"]?.intValue ?? 0
            let kd = stats["K/D Ratio"]?.stringValue ?? String(format: "%.2f", deaths > 0 ? Double(kills) / Double(deaths) : Double(kills))
            let hs = stats["Headshots %"]?.intValue ?? 0

            let finishedDate: Date
            if let rawTimestamp = stats["Match Finished At"]?.doubleValue, rawTimestamp > 0 {
                // FACEIT returns epoch milliseconds in some endpoints and seconds in others
                let seconds = rawTimestamp > 10_000_000_000 ? rawTimestamp / 1000.0 : rawTimestamp
                finishedDate = Date(timeIntervalSince1970: seconds)
            } else {
                finishedDate = Date()
            }

            return FaceitMatchSummary(
                id: matchId,
                mapName: map,
                score: score,
                isWin: isWin,
                kills: kills,
                deaths: deaths,
                assists: assists,
                kdRatio: kd,
                headshotPercent: hs,
                finishedAt: finishedDate
            )
        }
    }

    private func performRequest<T: Decodable>(
        url: URL,
        apiKey: String,
        notFoundContext: String? = nil
    ) async throws -> T {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 15
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw FaceitAPIError.httpError(-1)
        }

        switch http.statusCode {
        case 200...299:
            do {
                return try JSONDecoder().decode(T.self, from: data)
            } catch {
                throw FaceitAPIError.decodingError
            }
        case 401, 403:
            throw FaceitAPIError.unauthorized
        case 404:
            throw FaceitAPIError.playerNotFound(notFoundContext ?? "Unknown")
        default:
            throw FaceitAPIError.httpError(http.statusCode)
        }
    }
}
