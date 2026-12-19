import SwiftUI

@main
struct ScorerrestApp: App {
    @State private var game = Game(storage: GameStorage())

    var body: some Scene {
        WindowGroup {
            MainView()
                .environment(game)
                // The design is black ink on white paper, so there is no dark variant.
                .preferredColorScheme(.light)
        }
    }
}
