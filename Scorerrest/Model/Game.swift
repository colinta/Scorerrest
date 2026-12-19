import SwiftUI

struct Player: Identifiable, Hashable {
    var id = UUID()
    var name: String
    /// Players can sit out of the current game without leaving the roster.
    var isPlaying = true
}

/// One score in the tally: who it belongs to, and how much it was worth.
struct TallyEntry: Identifiable, Hashable, Codable {
    var id = UUID()
    let playerID: Player.ID
    let amount: Int
}

/// A tally entry along with the player's total after that entry was added.
struct RunningScore: Identifiable, Hashable {
    let id: TallyEntry.ID
    let amount: Int
    let total: Int
}

@Observable
final class Game {
    /// The most that fits on the digit display.
    static let scoreLimit = 999_999_999

    // Every change to the game's state is saved, so that it's still there after the app is closed.

    /// Everyone who could play, in order.
    private(set) var roster: [Player] {
        didSet { storage?.save(roster) }
    }
    private(set) var selectedPlayerID: Player.ID? {
        didSet { saveGame() }
    }
    /// Every score, for all players, in the order they were entered.
    private(set) var tally: [TallyEntry] {
        didSet { saveGame() }
    }
    /// The score being edited.
    private(set) var score: Int {
        didSet { saveGame() }
    }
    /// Amounts stored with M+, to be added to `score` when it is committed.
    private(set) var memory: [Int] {
        didSet { saveGame() }
    }

    @ObservationIgnored private let storage: GameStorage?

    /// Continues the saved game.
    convenience init(storage: GameStorage) {
        self.init(roster: storage.loadRoster(), state: storage.loadGame(), storage: storage)
    }

    /// A game without any storage isn't saved.
    init(roster: [Player], state: GameState = GameState(), storage: GameStorage? = nil) {
        let playing = roster.filter(\.isPlaying)
        let rosterIDs = Set(roster.map(\.id))
        self.storage = storage
        self.roster = roster
        selectedPlayerID = (playing.first { $0.id == state.selectedPlayerID } ?? playing.first)?.id
        tally = state.tally.filter { rosterIDs.contains($0.playerID) }
        score = state.score
        memory = state.memory
    }

    private func saveGame() {
        storage?.save(
            GameState(selectedPlayerID: selectedPlayerID, tally: tally, score: score, memory: memory)
        )
    }

    /// The players in the current game.
    var players: [Player] { roster.filter(\.isPlaying) }
    var canUndo: Bool { lastEntryIndex != nil }
    var memoryTotal: Int { memory.reduce(0, +) }

    /// The last score belonging to someone who is still in the game.
    private var lastEntryIndex: Int? {
        let playerIDs = Set(players.map(\.id))
        return tally.lastIndex { playerIDs.contains($0.playerID) }
    }

    func runningScores(for playerID: Player.ID) -> [RunningScore] {
        var total = 0
        return tally.filter { $0.playerID == playerID }.map { entry in
            total += entry.amount
            return RunningScore(id: entry.id, amount: entry.amount, total: total)
        }
    }
}

// MARK: - Editing the next score

extension Game {
    func adjustScore(by amount: Int) {
        setScore(score + amount)
    }

    /// Types digits on the end of the score, e.g. "7" or "000".
    func appendDigits(_ digits: String) {
        guard let newScore = Int("\(score)\(digits)") else { return }
        setScore(newScore)
    }

    func deleteLastDigit() {
        score /= 10
    }

    func negateScore() {
        score = -score
    }

    func storeInMemory() {
        guard score != 0 else { return }
        memory.append(score)
        score = 0
    }

    /// Resets everything that would go into the next score.
    func clearScore() {
        score = 0
        memory = []
    }

    private func setScore(_ newScore: Int) {
        guard abs(newScore) <= Self.scoreLimit else { return }
        score = newScore
    }
}

// MARK: - Tally

extension Game {
    /// Adds the score to the selected player, then moves on to the next player.
    func commitScore() {
        let players = players
        guard let index = players.firstIndex(where: { $0.id == selectedPlayerID }) else { return }
        tally.append(TallyEntry(playerID: players[index].id, amount: memoryTotal + score))
        selectedPlayerID = players[(index + 1) % players.count].id
        clearScore()
    }

    /// Removes the last score, and selects the player it belonged to.
    func undo() {
        guard let lastEntryIndex else { return }
        selectedPlayerID = tally.remove(at: lastEntryIndex).playerID
    }

    /// Clears all scores, but keeps the players.
    func restart() {
        tally = []
        selectedPlayerID = players.first?.id
        clearScore()
    }
}

// MARK: - Players

extension Game {
    func select(_ playerID: Player.ID) {
        guard players.contains(where: { $0.id == playerID }) else { return }
        selectedPlayerID = playerID
    }

    func addPlayer(named name: String) {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        updateRoster { $0.append(Player(name: name)) }
    }

    /// Includes the player in the current game, or not. Their scores are kept in case they return.
    func setPlaying(_ isPlaying: Bool, for playerID: Player.ID) {
        guard let index = roster.firstIndex(where: { $0.id == playerID }) else { return }
        updateRoster { $0[index].isPlaying = isPlaying }
    }

    /// Removes the players and their scores.
    func removeFromRoster(at offsets: IndexSet) {
        let removedIDs = Set(offsets.map { roster[$0].id })
        updateRoster { $0.removeAll { removedIDs.contains($0.id) } }
        tally.removeAll { removedIDs.contains($0.playerID) }
    }

    func moveInRoster(from source: IndexSet, to destination: Int) {
        updateRoster { $0.move(fromOffsets: source, toOffset: destination) }
    }

    /// If the selected player leaves the game, their turn passes to whoever was next.
    private func updateRoster(_ update: (inout [Player]) -> Void) {
        let oldPlayers = players
        update(&roster)

        let playerIDs = Set(players.map(\.id))
        let selectedIndex = oldPlayers.firstIndex { $0.id == selectedPlayerID } ?? 0
        let turnOrder = oldPlayers[selectedIndex...] + oldPlayers[..<selectedIndex]
        selectedPlayerID = turnOrder.first { playerIDs.contains($0.id) }?.id ?? players.first?.id
    }
}
