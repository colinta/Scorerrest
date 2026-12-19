import SwiftUI

/// A column for each player: their name and score, above a tally on lined paper.
struct ScoreboardView: View {
    @Environment(Game.self) private var game
    let editPlayers: (() -> Void)?
    @State private var tallyPosition = ScrollPosition(edge: .bottom)

    var body: some View {
        GeometryReader { geometry in
            let columnsWidth = CGFloat(game.players.count + 1) * Metrics.playerSize.width
            let availableWidth = geometry.size.width - 2 * Metrics.spacing
            ScrollViewReader { proxy in
                ScrollView(.horizontal) {
                    VStack(alignment: .leading, spacing: 0) {
                        PlayerNames(editPlayers: editPlayers)
                        tallies(minHeight: geometry.size.height - Metrics.playerSize.height)
                            // The paper's lines run through the margins, to the edges of the screen.
                            .padding(.horizontal, -Metrics.spacing)
                    }
                    .frame(width: max(availableWidth, columnsWidth), alignment: .leading)
                }
                .scrollEdgeEffectHidden()
                .contentMargins(.horizontal, Metrics.spacing, for: .scrollContent)
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
                .onChange(of: game.selectedPlayerID, initial: true) { _, playerID in
                    withAnimation { proxy.scrollTo(playerID) }
                }
            }
        }
        // Scrolled columns would otherwise show beneath the status area on the side of iPhone Duo.
        .clipped()
        .onChange(of: game.tally.count) {
            withAnimation { tallyPosition.scrollTo(edge: .bottom) }
        }
    }

    private func tallies(minHeight: CGFloat) -> some View {
        ScrollView(.vertical) {
            HStack(alignment: .top, spacing: 0) {
                ForEach(game.players) { player in
                    TallyColumn(scores: game.runningScores(for: player.id))
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("\(player.name) tally")
                }
            }
            .padding(.horizontal, Metrics.spacing)
            .frame(maxWidth: .infinity, minHeight: max(0, minHeight), alignment: .topLeading)
            .background {
                PaperLines().stroke(Color.paperLine, lineWidth: 1)
            }
        }
        .scrollEdgeEffectHidden()
        .scrollPosition($tallyPosition)
        // Keep the newest scores in view when the number pad opens, or iPhone Duo is unfolded.
        .onScrollGeometryChange(for: CGFloat.self) { $0.containerSize.height } action: { _, _ in
            withAnimation { tallyPosition.scrollTo(edge: .bottom) }
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}

/// The first score, then each following score with the sum below it.
private struct TallyColumn: View {
    let scores: [RunningScore]

    var body: some View {
        VStack(alignment: .trailing, spacing: 0) {
            ForEach(scores) { score in
                if score.id == scores.first?.id {
                    Text(score.amount.formatted())
                } else {
                    Text("\(score.amount < 0 ? "-" : "+") \(abs(score.amount).formatted())")
                        .underline()
                    Text(score.total.formatted())
                }
            }
        }
        .font(.tally)
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .foregroundStyle(.black)
        .padding(.horizontal, Metrics.spacing)
        .frame(width: Metrics.playerSize.width, alignment: .trailing)
    }
}

nonisolated private struct PaperLines: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            for y in stride(from: rect.minY + Metrics.lineHeight, to: rect.maxY, by: Metrics.lineHeight) {
                path.move(to: CGPoint(x: rect.minX, y: y - 0.5))
                path.addLine(to: CGPoint(x: rect.maxX, y: y - 0.5))
            }
        }
    }
}
