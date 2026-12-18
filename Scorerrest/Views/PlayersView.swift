import SwiftUI

/// Edits the roster: who there is, their order, and who is in the current game.
struct PlayersView: View {
    @Environment(Game.self) private var game
    @Environment(\.dismiss) private var dismiss
    @State private var newName = ""
    @FocusState private var isNameFocused: Bool

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(game.roster) { player in
                        Toggle(player.name, isOn: Binding {
                            player.isPlaying
                        } set: { isPlaying in
                            withAnimation { game.setPlaying(isPlaying, for: player.id) }
                        })
                    }
                    .onDelete(perform: game.removeFromRoster)
                    .onMove(perform: game.moveInRoster)

                    HStack {
                        TextField("New player", text: $newName)
                            .focused($isNameFocused)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                            .submitLabel(.done)
                            .onSubmit(addPlayer)
                        Button("Add", action: addPlayer)
                            .buttonStyle(.borderless)
                            .disabled(isNameBlank)
                    }
                } footer: {
                    Text("Players who are switched off sit out of the current game, but keep their scores. Deleting a player also deletes their scores.")
                }
            }
            .environment(\.editMode, .constant(.active))
            .navigationTitle("Players")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        addPlayer()
                        dismiss()
                    }
                }
            }
            .onAppear { isNameFocused = game.roster.isEmpty }
        }
    }

    private var isNameBlank: Bool {
        newName.allSatisfy(\.isWhitespace)
    }

    private func addPlayer() {
        guard !isNameBlank else { return }
        game.addPlayer(named: newName)
        newName = ""
        isNameFocused = true
    }
}

#Preview {
    PlayersView().environment(Game(roster: [Player(name: "Mr. White"), Player(name: "Mr. Blue", isPlaying: false)]))
}
