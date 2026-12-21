import SwiftUI

/// Everything used to edit and submit the next score.
struct ControlsView: View {
    @Environment(Game.self) private var game
    @Binding var isKeypadVisible: Bool
    /// Keeps the number pad visible, above the other controls, without a key to toggle it.
    let isKeypadPinned: Bool
    @Binding var isShowingPlayers: Bool
    @State private var isConfirmingRestart = false

    var body: some View {
        VStack(spacing: 0) {
            // Centered in the space above the other controls.
            if isKeypadPinned {
                Spacer(minLength: Metrics.spacing)
                KeypadView()
                Spacer(minLength: Metrics.spacing)
            }
            VStack(spacing: Metrics.spacing) {
                displayRow
                memoryRow
                stepperRow
                if isKeypadVisible && !isKeypadPinned {
                    KeypadView()
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .padding(.horizontal, Metrics.spacing)
        .alert("Restart game?", isPresented: $isConfirmingRestart) {
            Button("Restart", role: .destructive) { game.restart() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("All scores will be cleared.")
        }
    }

    private var displayRow: some View {
        HStack(spacing: Metrics.spacing) {
            Button { isConfirmingRestart = true } label: { RestartIcon().keyIcon() }
                .buttonStyle(.key(.gray))
                .accessibilityLabel("Restart game")

            DigitDisplay(value: game.score)
                .offset(y: 2.5)
                .frame(maxWidth: .infinity)

            Button { game.undo() } label: { UndoIcon().keyIcon() }
                .buttonStyle(.key(.green))
                .disabled(!game.canUndo)
                .accessibilityLabel("Undo")
        }
    }

    private var memoryRow: some View {
        HStack(spacing: Metrics.spacing) {
            Button("C") { game.clearScore() }
                .buttonStyle(.key(.gray))
                .accessibilityLabel("Clear")

            MemoryTape(amounts: game.memory, total: game.memoryTotal)
                .frame(maxWidth: .infinity)

            Button("M+") { game.storeInMemory() }
                .buttonStyle(.key(.green))
                .accessibilityLabel("Add to memory")
        }
        .frame(height: KeyButtonStyle.defaultSize.height)
    }

    private var stepperRow: some View {
        HStack(spacing: Metrics.spacing) {
            Button("123") {
                withAnimation(.easeInOut(duration: 0.3)) { isKeypadVisible.toggle() }
            }
            .buttonStyle(.key(.gray))
            .accessibilityLabel(isKeypadVisible ? "Hide number pad" : "Show number pad")
            // Its space is kept, so that the stepper stays centered.
            .opacity(isKeypadPinned ? 0 : 1)
            .disabled(isKeypadPinned)
            .accessibilityHidden(isKeypadPinned)

            ScoreStepper()
                .frame(maxWidth: .infinity)

            Button("OK") {
                // There's nobody to give the score to until a player is added.
                if game.players.isEmpty {
                    isShowingPlayers = true
                } else {
                    game.commitScore()
                }
            }
            .buttonStyle(.key(.green))
        }
        // The stepper's middle keys are taller than the row, and shouldn't push the rows apart.
        .frame(height: KeyButtonStyle.defaultSize.height)
    }
}

/// The amounts stored with M+, and their sum.
private struct MemoryTape: View {
    let amounts: [Int]
    let total: Int

    var body: some View {
        ScrollView(.horizontal) {
            if !amounts.isEmpty {
                Text("\(amounts.map(signed).joined()) = \(total.formatted())")
                    .font(.tally)
                    .foregroundStyle(.black)
                    .padding(.horizontal, Metrics.spacing)
            }
        }
        .defaultScrollAnchor(.trailing)
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
    }

    private func signed(_ amount: Int) -> String {
        amount.formatted(.number.sign(strategy: .always()))
    }
}

private struct ScoreStepper: View {
    private static let sideSize = CGSize(width: 50, height: 40)
    private static let middleSize = CGSize(width: 55, height: 45)

    var body: some View {
        HStack(spacing: 0) {
            StepButton("–5", amount: -5, style: .key(.darkRed, size: Self.sideSize, roundedEdges: .leading))
            StepButton("–", amount: -1, style: .key(.red, size: Self.middleSize, roundedEdges: .leading))
                .background(alignment: .leading) { fillCorners(.darkRed) }
            StepButton("+", amount: 1, style: .key(.blue, size: Self.middleSize, roundedEdges: .trailing))
                .background(alignment: .trailing) { fillCorners(.darkBlue) }
            StepButton("+5", amount: 5, style: .key(.darkBlue, size: Self.sideSize, roundedEdges: .trailing))
        }
    }

    /// Extends the outer keys behind the rounded corners of the middle keys.
    private func fillCorners(_ palette: KeyButtonStyle.Palette) -> some View {
        palette.normal.frame(width: Metrics.cornerRadius, height: Self.sideSize.height)
    }
}

private struct StepButton: View {
    @Environment(Game.self) private var game
    let title: String
    let amount: Int
    let style: KeyButtonStyle

    init(_ title: String, amount: Int, style: KeyButtonStyle) {
        self.title = title
        self.amount = amount
        self.style = style
    }

    var body: some View {
        Button(title) { game.adjustScore(by: amount) }
            .buttonStyle(style)
            .accessibilityLabel(amount < 0 ? "Subtract \(-amount)" : "Add \(amount)")
    }
}
