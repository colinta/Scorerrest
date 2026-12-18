import SwiftUI

struct MainView: View {
    @State private var isKeypadVisible = false
    @State private var isShowingPlayers = false
    @State private var displayShape = DisplayShape()

    var body: some View {
        GeometryReader { geometry in
            // When there's more width than height (iPhone Duo's inner display, or landscape), the
            // controls go beside the scores, split at the center of the display so that Duo's fold
            // runs between them. The safe area isn't symmetrical, so it can't just be halved.
            let isWide = geometry.size.width > geometry.size.height
            let insets = geometry.safeAreaInsets
            let displayWidth = geometry.size.width + insets.leading + insets.trailing
            let layout = isWide
                ? AnyLayout(HStackLayout(alignment: .bottom, spacing: 0))
                : AnyLayout(VStackLayout(spacing: 0))

            layout {
                ScoreboardView(isShowingPlayers: $isShowingPlayers)
                    .frame(width: isWide ? displayWidth / 2 - insets.leading : nil)
                    .frame(maxHeight: .infinity)
                ControlsView(isKeypadVisible: $isKeypadVisible, isShowingPlayers: $isShowingPlayers)
                    .frame(maxWidth: Metrics.controlsMaxWidth)
                    .frame(maxWidth: .infinity)
            }
        }
        // Otherwise typing a name in the players sheet would resize the scoreboard behind it.
        .ignoresSafeArea(.keyboard)
        .environment(\.displayShape, displayShape)
        .background {
            Color.paper
                .onGeometryChange(for: DisplayShape.self) { DisplayShape($0) } action: { displayShape = $0 }
                .ignoresSafeArea()
        }
        // The keys are a fixed size, so limit how far their labels can grow.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .sheet(isPresented: $isShowingPlayers) {
            PlayersView()
        }
    }
}

#Preview("Empty") {
    MainView().environment(Game(roster: []))
}

#Preview("Scores") {
    let game = Game(roster: ["Mr. White", "Mr. Blue", "Mr. Pink"].map { Player(name: $0) })
    for score in [10, 6, 16, 1, 6, -1] {
        game.adjustScore(by: score)
        game.commitScore()
    }
    return MainView().environment(game)
}
