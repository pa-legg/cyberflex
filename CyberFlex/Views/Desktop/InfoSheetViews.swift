//
//  InfoSheetViews.swift
//  CyberFlex
//

import SwiftUI

enum CyberFlexInfo {
    static let developerURL = URL(string: "http://pa-legg.github.io")!
    static let tagline = "Learn cyber security by doing"
}

struct InfoSheetHeader: View {
    var title: String = "CyberFlex"

    var body: some View {
        HStack {
            Image(systemName: "shield.checkered")
                .font(.system(size: 48))
                .foregroundStyle(CyberTheme.accent)
            VStack(alignment: .leading) {
                Text(title)
                    .font(.title.bold())
                Text(CyberFlexInfo.tagline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct DeveloperInfoSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Developer")
                .font(.subheadline.weight(.semibold))
            Text("Phil Legg")
                .foregroundStyle(.secondary)
            Link(destination: CyberFlexInfo.developerURL) {
                Label("pa-legg.github.io", systemImage: "link")
            }
        }
    }
}

struct ResetProgressButton: View {
    @Bindable var game: GameState

    var body: some View {
        Button("Reset Progress", role: .destructive) {
            game.resetProgress()
        }
        .frame(maxWidth: .infinity)
    }
}
