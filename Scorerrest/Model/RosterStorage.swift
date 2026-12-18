import Foundation

/// Keeps the roster in user defaults, as an array of `{name, isPlaying}` dictionaries.
enum RosterStorage {
    private static let key = "roster"

    static func load() -> [Player] {
        let items = UserDefaults.standard.array(forKey: key) as? [[String: Any]] ?? []
        return items.compactMap { item in
            guard let name = item["name"] as? String else { return nil }
            return Player(name: name, isPlaying: item["isPlaying"] as? Bool ?? true)
        }
    }

    static func save(_ roster: [Player]) {
        let items: [[String: Any]] = roster.map { ["name": $0.name, "isPlaying": $0.isPlaying] }
        UserDefaults.standard.set(items, forKey: key)
    }
}
