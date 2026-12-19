import Foundation

/// Everything about the current game, except for the players.
struct GameState: Codable {
    var selectedPlayerID: Player.ID?
    var tally: [TallyEntry] = []
    var score = 0
    var memory: [Int] = []
}

/// Keeps the roster and the current game in user defaults.
struct GameStorage {
    private enum Key {
        static let roster = "roster"
        static let game = "game"
    }

    var defaults = UserDefaults.standard

    /// The roster is an array of `{id, name, isPlaying}` dictionaries.
    func loadRoster() -> [Player] {
        let items = defaults.array(forKey: Key.roster) as? [[String: Any]] ?? []
        return items.compactMap { item in
            guard let name = item["name"] as? String else { return nil }
            let id = (item["id"] as? String).flatMap(UUID.init) ?? UUID()
            return Player(id: id, name: name, isPlaying: item["isPlaying"] as? Bool ?? true)
        }
    }

    func save(_ roster: [Player]) {
        let items: [[String: Any]] = roster.map {
            ["id": $0.id.uuidString, "name": $0.name, "isPlaying": $0.isPlaying]
        }
        defaults.set(items, forKey: Key.roster)
    }

    func loadGame() -> GameState {
        guard let data = defaults.data(forKey: Key.game),
              let state = try? JSONDecoder().decode(GameState.self, from: data)
        else { return GameState() }
        return state
    }

    func save(_ state: GameState) {
        guard let data = try? JSONEncoder().encode(state) else { return }
        defaults.set(data, forKey: Key.game)
    }
}
