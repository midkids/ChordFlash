//
//  Chord.swift
//  ChordFlash
//

import Foundation
import SwiftData

enum ChordType: String, CaseIterable, Codable {
    case open
    case bar

    var title: String {
        switch self {
        case .open:
            "Open Chords"
        case .bar:
            "Bar Chords"
        }
    }
}

@Model
final class Chord {
    @Attribute(.unique) var identifier: String
    var typeRawValue: String
    var name: String
    var frets: [String]
    var fingerNumbers: [String]
    var notes: String
    var displayOrder: Int

    var type: ChordType {
        get { ChordType(rawValue: typeRawValue) ?? .open }
        set { typeRawValue = newValue.rawValue }
    }

    var stringNotes: [String] {
        Chord.notesForFingering(frets)
    }

    init(
        identifier: String = UUID().uuidString,
        type: ChordType,
        name: String,
        frets: [String],
        fingerNumbers: [String],
        notes: String,
        displayOrder: Int = 0
    ) {
        self.identifier = identifier
        self.typeRawValue = type.rawValue
        self.name = name
        self.frets = frets
        self.fingerNumbers = fingerNumbers
        self.notes = notes
        self.displayOrder = displayOrder
    }

    private static let openStringOffsets: [Int] = [4, 9, 2, 7, 11, 4]
    private static let noteNames: [String] = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]

    private static func notesForFingering(_ frets: [String]) -> [String] {
        var notes: [String] = []

        for index in frets.indices {
            guard index < openStringOffsets.count,
                  let fretNumber = Int(frets[index]) else {
                notes.append("")
                continue
            }

            let noteIndex = (openStringOffsets[index] + fretNumber) % noteNames.count
            notes.append(noteNames[noteIndex])
        }

        return notes
    }
}

@Model
final class ChordLibraryMetadata {
    @Attribute(.unique) var identifier: String
    var seedVersion: Int

    init(identifier: String, seedVersion: Int) {
        self.identifier = identifier
        self.seedVersion = seedVersion
    }
}
