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
