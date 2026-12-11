//
//  ContentView.swift
//  ChordFlash
//
//  Created by Myron Snelson on 8/2/26.
//
// Future Improvements:
// 1. Create a screen with an option off
//    ContentView - done
// 2. In Mastery, show random chords but keep track
//    of the chords shown and allow the
//    user to indicate whether or not they know a chord
//    via a "Got it!" button
//    and then do not show that chord any longer
//    in that session if they know it - done
// 3. Create a settings screen that allows the user to
//    customize the behavior of the mastery screen
//    a. keep showing chords randomly until they are all
//       shown once, keeping track of the got-its,
//       and then present a score (default)
//    b. keep showing chords until they are all indicated
//       as got-its by the user
// 4. Set a default limit of all chords on the number
//    of random chords to be shown before giving a score
//    but allow a lower number to be set
// 5. Create a search field for both open and bar chords

import SwiftData
import SwiftUI

extension Color {
    init(hex: Int) {
        self.init(
            red: Double((hex >> 16) & 0xff) / 255.0,
            green: Double((hex >> 8) & 0xff) / 255.0,
            blue: Double(hex & 0xff) / 255.0
        )
    }

    static let chordFlashForeground = Color(hex: 0x2B8F8A)
    static let chordFlashSecondary = Color(hex: 0xE5B854)
    static let chordFlashBackground = Color(hex: 0xE8F5F0)
    static let chordFlashSubtitle = Color(hex: 0x355451)
}

extension View {
    func chordFlashNavigationTitle(_ title: String = "ChordFlash") -> some View {
        self
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(title)
                        .font(.largeTitle.bold())
                        .foregroundStyle(Color.chordFlashForeground)
                }
            }
    }
}

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var isShowingReloadResult = false
    @State private var reloadFailed = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.chordFlashBackground
                    .ignoresSafeArea()

                ScrollView {
 //               VStack(spacing: 10) {
                    VStack {
                    Image("ChordFlashHeader")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 220, height: 120)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .accessibilityLabel("Guitar fretboard with chord flashcards")

//                    VStack(spacing: 6) {
                    VStack {
                        Text("Practice")
                        //    .font(.largeTitle.bold())
                            .font(.largeTitle)
                            .foregroundStyle(Color.chordFlashForeground)

                       Text("Choose a chord set and Practice or Mastery Mode")
                            .font(.system(size: 15))
                            .foregroundStyle(Color.chordFlashSubtitle)
/*                        Text("and")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text("Practice or Mastery Mode")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
 */
                    }

//                    VStack(spacing: 14) {
                    VStack {
                        Text("Open Chords")
                            .font(.title)
                            .foregroundStyle(Color.chordFlashSecondary)
                        NavigationLink {
                            ChordSetView(chordType: .open, mode: "practice")
                        } label: {
                            MenuRow(title: "Practice Mode", systemImage: "music.note.list")
                        }
                        NavigationLink {
                            ChordSetView(chordType: .open, mode: "mastery")
                        } label: {
                            MenuRow(title: "Mastery Mode", systemImage: "guitars")
                        }
                        Text("Bar Chords")
                            .font(.title)
                            .foregroundStyle(Color.chordFlashSecondary)
                        NavigationLink {
                            ChordSetView(chordType: .bar, mode: "practice")
                        } label: {
                            MenuRow(title: "Practice Mode", systemImage: "music.note.list")
                        }
                        NavigationLink {
                            ChordSetView(chordType: .bar, mode: "mastery")
                        } label: {
                            MenuRow(title: "Mastery Mode", systemImage: "guitars")
                        }
                        Text("Bonus Feature")
                            .font(.title)
                            .foregroundStyle(Color.chordFlashForeground)
                        Text("Choose a note to find all chords that contain it")
                            .font(.system(size: 15))
                            .foregroundStyle(Color.chordFlashSubtitle)
                        NavigationLink {
                            ChordSearchView()
                        } label: {
                            MenuRow(title: "Chord Search", systemImage: "magnifyingglass")
                        }
                        Button(action: reloadSeedChords) {
                            Label("Reload Seed Chords", systemImage: "arrow.clockwise")
                                .padding(8)
                        }
                        .foregroundStyle(Color.chordFlashSubtitle)
                    }
                    .buttonStyle(.plain)
                }
                .padding()
                }
            }
            .chordFlashNavigationTitle()
            .alert(
                reloadFailed ? "Couldn’t Reload Seed Chords" : "Seed Chords Reloaded",
                isPresented: $isShowingReloadResult
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                if reloadFailed {
                    Text("Your saved chords are unchanged. Please try again.")
                } else {
                    Text("Your chord library now matches the chords bundled with this build.")
                }
            }
        }
    }

    private func reloadSeedChords() {
        do {
            try ChordStore.reloadSeedChords(in: modelContext)
            reloadFailed = false
        } catch {
            reloadFailed = true
        }
        isShowingReloadResult = true
    }
}

struct MenuRow: View {
    let title: String
    let systemImage: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: systemImage)
                .font(.title2)
                .frame(width: 32)
                .foregroundStyle(.tint)

            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.primary)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: 420)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Chord.self, ChordLibraryMetadata.self], inMemory: true)
}
