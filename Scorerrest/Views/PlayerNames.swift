import SwiftUI

/// The players' names and scores. Tapping a player selects them.
struct PlayerNames: View {
    @Environment(Game.self) private var game
    /// Opens the players sheet. If this is nil, then there's no button for it.
    let editPlayers: (() -> Void)?

    var body: some View {
        HStack(spacing: 0) {
            ForEach(game.players) { player in
                PlayerHeader(
                    name: player.name,
                    score: game.runningScores(for: player.id).last?.total,
                    isSelected: player.id == game.selectedPlayerID
                ) {
                    game.select(player.id)
                }
                .id(player.id)
            }

            if let editPlayers {
                Button("+", action: editPlayers)
                    .buttonStyle(.key(.green, size: Metrics.playerSize))
                    .accessibilityLabel("Add or remove players")
            }
        }
        // Takes up the same space when there's nothing to show.
        .frame(height: Metrics.playerSize.height)
    }
}

/// A copy of the scoreboard's names, for when they're too far from the controls.
struct PlayerSelector: View {
    @Environment(Game.self) private var game
    let editPlayers: () -> Void

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                PlayerNames(editPlayers: editPlayers)
            }
            .contentMargins(.horizontal, Metrics.spacing, for: .scrollContent)
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
            .onChange(of: game.selectedPlayerID, initial: true) { _, playerID in
                withAnimation { proxy.scrollTo(playerID) }
            }
        }
        .frame(height: Metrics.playerSize.height)
    }
}

private struct PlayerHeader: View {
    let name: String
    let score: Int?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                Text(name)
                if let score {
                    Text(score.formatted())
                }
            }
            .font(.display)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .foregroundStyle(.black)
            .padding(.horizontal, 4)
            .frame(width: Metrics.playerSize.width, height: Metrics.playerSize.height)
            // Backgrounds extend into the safe area by default, which is under the status bar.
            .background(isSelected ? Color.playerHighlight : .clear, ignoresSafeAreaEdges: [])
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
