//
//  ContentView.swift
//  CyberFlex
//

import SwiftUI

struct ContentView: View {
    @Bindable var game: GameState
    @Bindable var soundtrack: SoundtrackPlayer

    var body: some View {
        DesktopView(game: game, soundtrack: soundtrack)
            .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView(game: GameState(), soundtrack: SoundtrackPlayer())
}
