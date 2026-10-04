//
//  ChordSetView.swift
//  ChordFlash
//

import SwiftData
import SwiftUI

struct ChordSetView: View {
    let chordType: ChordType
    let mode: String

    @Query private var chords: [Chord]

    init(chordType: ChordType, mode: String) {
        self.chordType = chordType
        self.mode = mode

        let typeRawValue = chordType.rawValue
        let descriptor = FetchDescriptor<Chord>(
            predicate: #Predicate { chord in
                chord.typeRawValue == typeRawValue
            },
            sortBy: [
                SortDescriptor(\Chord.displayOrder),
                SortDescriptor(\Chord.name)
            ]
        )
        _chords = Query(descriptor)
    }

    private var title: String {
        "\(chordType.title) \(mode == "mastery" ? "Mastery" : "Practice")"
    }

    var body: some View {
        Group {
            if chords.isEmpty {
                EmptyChordSetView(chordType: chordType)
            } else if mode == "mastery" {
                ChordMasteryView(title: title, chords: chords)
            } else {
                ChordPracticeView(title: title, chords: chords)
            }
        }
        .chordFlashNavigationTitle()
    }
}

private struct EmptyChordSetView: View {
    let chordType: ChordType

    var body: some View {
        ContentUnavailableView {
            Label("No Chords", systemImage: "guitars")
        } description: {
            Text("There are no \(chordType.title.lowercased()) in your library.")
        }
    }
}

#Preview {
    NavigationStack {
        ChordSetView(chordType: .open, mode: "practice")
    }
    .modelContainer(
        for: [Chord.self, ChordLibraryMetadata.self],
        inMemory: true
    )
}
