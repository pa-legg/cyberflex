//
//  CyberFlexApp.swift
//  CyberFlex
//
//  Created by Phil Legg on 18/05/2026.
//

import SwiftUI

@main
struct CyberFlexApp: App {
    /// Owned at App scope so `GameState()` is created on the main actor, not during View struct copying.
    @State private var game = GameState()
    @State private var soundtrack = SoundtrackPlayer()

    var body: some Scene {
        WindowGroup {
            ContentView(game: game, soundtrack: soundtrack)
                .onAppear { soundtrack.startIfNeeded() }
        }
    }
}
