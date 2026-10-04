//
//  ChordFlashApp.swift
//  ChordFlash
//
//  Created by Myron Snelson on 8/2/26.
//

import SwiftData
import SwiftUI

@main
struct ChordFlashApp: App {
    @State private var startupState: StartupState

    init() {
        _startupState = State(initialValue: Self.makeStartupState())
    }

    var body: some Scene {
        WindowGroup {
            switch startupState {
            case .ready(let container):
                ContentView()
                    .modelContainer(container)
            case .failed(let message):
                ChordStoreErrorView(message: message) {
                    startupState = Self.makeStartupState()
                }
            }
        }
    }

    private static func makeStartupState() -> StartupState {
        do {
            return .ready(try ChordStore.makeContainer())
        } catch {
            return .failed(error.localizedDescription)
        }
    }
}

private enum StartupState {
    case ready(ModelContainer)
    case failed(String)
}

private struct ChordStoreErrorView: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("Unable to Load Chords", systemImage: "exclamationmark.triangle")
        } description: {
            Text("ChordFlash could not open its chord library. \(message)")
        } actions: {
            Button("Try Again", action: retry)
                .buttonStyle(.borderedProminent)
        }
    }
}
