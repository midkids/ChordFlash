import SwiftData
import SwiftUI

struct ChordSearchView: View {
    @Query private var chords: [Chord]
    @State private var noteInput = ""
    @State private var searchedNote: String?
    @State private var hasInvalidInput = false
    @FocusState private var noteIsFocused: Bool

    private var matchingNames: [String] {
        guard let searchedNote else { return [] }
        return Set(chords.filter { $0.stringNotes.contains(searchedNote) }.map(\.name))
            .sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Find chords containing a note")
                .font(.headline)
                .foregroundStyle(Color.chordFlashSubtitle)

            HStack {
                TextField("Note, e.g. A, Bb, or C#", text: $noteInput)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($noteIsFocused)
                    .submitLabel(.search)
                    .onSubmit(search)

                Button("Search", action: search)
                    .buttonStyle(.borderedProminent)
            }

            if hasInvalidInput {
                Text("Enter one note from A to G, optionally followed by # or b.")
                    .foregroundStyle(.red)
            } else if let searchedNote {
                if matchingNames.isEmpty {
                    Text("No chords contain \(searchedNote).")
                        .foregroundStyle(.secondary)
                } else {
                    Text("Chords containing \(searchedNote)")
                        .font(.headline)
                    List(matchingNames, id: \.self) { name in
                        Text(name)
                    }
                    .listStyle(.plain)
                }
            } else {
                Text("Enter a note to search the chord library.")
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
        .padding()
        .background(Color.chordFlashBackground.ignoresSafeArea())
        .chordFlashNavigationTitle("Chord Search")
    }

    private func search() {
        noteIsFocused = false
        guard let note = Self.normalizedNote(noteInput) else {
            searchedNote = nil
            hasInvalidInput = true
            return
        }
        noteInput = note
        searchedNote = note
        hasInvalidInput = false
    }

    private static func normalizedNote(_ input: String) -> String? {
        let value = input.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "♯", with: "#")
            .replacingOccurrences(of: "♭", with: "b")
        guard let first = value.first else { return nil }

        let naturalNotes = ["C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11]
        guard let pitch = naturalNotes[String(first).uppercased()] else { return nil }

        let accidental = String(value.dropFirst())
        let offset: Int
        switch accidental {
        case "": offset = 0
        case "#": offset = 1
        case "b", "B": offset = -1
        default: return nil
        }

        let names = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
        return names[(pitch + offset + 12) % 12]
    }
}

#Preview {
    NavigationStack {
        ChordSearchView()
    }
    .modelContainer(for: [Chord.self, ChordLibraryMetadata.self], inMemory: true)
}
