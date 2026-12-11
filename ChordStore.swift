//
//  ChordStore.swift
//  ChordFlash
//

import SwiftData

@MainActor
enum ChordStore {
    static let seedVersion = 1
    private static let metadataIdentifier = "default-chord-library"

    static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema([
            Chord.self,
            ChordLibraryMetadata.self
        ])
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: inMemory
        )
        let container = try ModelContainer(
            for: schema,
            configurations: [configuration]
        )

        try seedIfNeeded(in: container.mainContext)
        return container
    }

    static func reloadSeedChords(in context: ModelContext) throws {
        let savedChords = try context.fetch(FetchDescriptor<Chord>())
        var savedByIdentifier = Dictionary(uniqueKeysWithValues: savedChords.map { ($0.identifier, $0) })

        for seedChord in ChordLibrary.makeDefaultChords() {
            if let savedChord = savedByIdentifier.removeValue(forKey: seedChord.identifier) {
                savedChord.type = seedChord.type
                savedChord.name = seedChord.name
                savedChord.frets = seedChord.frets
                savedChord.fingerNumbers = seedChord.fingerNumbers
                savedChord.notes = seedChord.notes
                savedChord.displayOrder = seedChord.displayOrder
            } else {
                context.insert(seedChord)
            }
        }

        for chord in savedByIdentifier.values {
            context.delete(chord)
        }

        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    static func seedIfNeeded(in context: ModelContext) throws {
        var descriptor = FetchDescriptor<ChordLibraryMetadata>()
        descriptor.fetchLimit = 1

        guard try context.fetch(descriptor).isEmpty else {
            return
        }

        for chord in ChordLibrary.makeDefaultChords() {
            context.insert(chord)
        }

        context.insert(
            ChordLibraryMetadata(
                identifier: metadataIdentifier,
                seedVersion: seedVersion
            )
        )
        try context.save()
    }
}
