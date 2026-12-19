import SwiftUI

struct MainView: View {
    @State private var isKeypadVisible = false
    /// There's always room for the number pad below iPhone Duo's fold, so it starts out visible.
    @State private var isKeypadVisibleBelowFold = true
    @State private var isShowingPlayers = false
    @State private var displayShape = DisplayShape()

    var body: some View {
        GeometryReader { geometry in
            content(in: geometry)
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
    }

    private func content(in geometry: GeometryProxy) -> some View {
        // When there's more width than height (iPhone Duo's inner display, or landscape), the
        // controls go beside the scores, split at the center of the display so that Duo's fold
        // runs between them. The safe area isn't symmetrical, so it can't just be halved.
        //
        // When iPhone Duo is open in portrait, the fold runs across the middle instead. The
        // scores go above it, and everything that can be tapped goes below it.
        let fold = geometry.horizontalFold
        let isWide = geometry.size.width > geometry.size.height
        let insets = geometry.safeAreaInsets
        let displayWidth = geometry.size.width + insets.leading + insets.trailing
        // The players sheet stays below the fold too, along with the button that opens it.
        let sheetDetent = fold.map { PresentationDetent.height(geometry.size.height - $0.maxY) } ?? .large
        let layout = isWide
            ? AnyLayout(HStackLayout(alignment: .bottom, spacing: 0))
            : AnyLayout(VStackLayout(spacing: 0))

        return layout {
            ScoreboardView(editPlayers: fold == nil ? { isShowingPlayers = true } : nil)
                .frame(width: isWide ? displayWidth / 2 - insets.leading : nil, height: fold?.minY)
                .frame(maxHeight: fold == nil ? .infinity : nil)
            VStack(spacing: 0) {
                if fold != nil {
                    PlayerSelector { isShowingPlayers = true }
                    Spacer(minLength: 0)
                }
                ControlsView(
                    isKeypadVisible: fold == nil ? $isKeypadVisible : $isKeypadVisibleBelowFold,
                    isShowingPlayers: $isShowingPlayers
                )
                .frame(maxWidth: Metrics.controlsMaxWidth)
                .frame(maxWidth: .infinity)
            }
            .padding(.top, fold?.height ?? 0)
        }
        .sheet(isPresented: $isShowingPlayers) {
            PlayersView()
                .presentationDetents([sheetDetent])
                // Sheets that aren't full height are translucent, and the keys would show through.
                .presentationBackground(Color(.systemGroupedBackground))
        }
    }
}

private extension GeometryProxy {
    /// The area around iPhone Duo's fold, if it crosses the view from side to side. It's the same
    /// whether the device is flat or partially folded, so that the layout doesn't change between them.
    var horizontalFold: CGRect? {
        guard #available(iOS 27.1, *) else { return nil }
        return reservedRegions(kind: .division, options: .includeInactive)
            .map(\.frame)
            .first { $0.width > $0.height }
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
