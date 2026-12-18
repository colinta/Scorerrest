import SwiftUI

struct KeypadView: View {
    @Environment(Game.self) private var game

    private let rows = [
        ["7", "8", "9"],
        ["4", "5", "6"],
        ["1", "2", "3"],
        ["0", "00", "000"],
    ]

    var body: some View {
        HStack(alignment: .bottom, spacing: Metrics.spacing) {
            Button("+/–") { game.negateScore() }
                .buttonStyle(.key(.gray))
                .accessibilityLabel("Change sign")

            digitKeys

            Button { game.deleteLastDigit() } label: {
                Image(systemName: "delete.left").fontWeight(.light)
            }
            .buttonStyle(.key(.red))
            .accessibilityLabel("Backspace")
        }
    }

    private var digitKeys: some View {
        VStack(spacing: Metrics.spacing) {
            ForEach(rows, id: \.self) { row in
                HStack(spacing: Metrics.spacing) {
                    ForEach(row, id: \.self) { digits in
                        Button(digits) { game.appendDigits(digits) }
                            .buttonStyle(.key(.blue))
                    }
                }
            }
        }
    }
}
