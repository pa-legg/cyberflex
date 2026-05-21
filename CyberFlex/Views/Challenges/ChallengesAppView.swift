//
//  ChallengesAppView.swift
//  CyberFlex
//

import SwiftUI

struct ChallengesAppView: View {
    @Bindable var game: GameState
    @State private var selected: Challenge?

    var body: some View {
        VStack(spacing: 0) {
            progressHeader
            List(Challenge.all) { challenge in
                Button {
                    selected = challenge
                } label: {
                    ChallengeRow(challenge: challenge, isComplete: game.completedChallengeIDs.contains(challenge.id))
                }
                .listRowBackground(CyberTheme.card)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
        .background(CyberTheme.windowBackground)
        .sheet(item: $selected) { challenge in
            ChallengeDetailView(game: game, challenge: challenge)
        }
    }

    private var progressHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "flag.fill")
                    .foregroundStyle(CyberTheme.flagPurple)
                Text("Activities")
                    .font(.headline)
                Spacer()
                Text("\(game.completedCount)/\(game.totalChallenges)")
                    .font(.title3.weight(.bold).monospacedDigit())
                    .foregroundStyle(CyberTheme.flagPurple)
            }
            ProgressView(value: Double(game.completedCount), total: Double(game.totalChallenges))
                .tint(CyberTheme.flagPurple)
            Text("Capture flags by exploring the VM — Files, Terminal, and Browser.")
                .font(.caption)
                .foregroundStyle(CyberTheme.muted)
        }
        .padding(16)
        .foregroundStyle(.white)
    }
}

private struct ChallengeRow: View {
    let challenge: Challenge
    let isComplete: Bool

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(accentColor.opacity(0.2))
                    .frame(width: 48, height: 48)
                Image(systemName: challenge.icon)
                    .foregroundStyle(accentColor)
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("#\(challenge.number)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(accentColor)
                    Text(challenge.title)
                        .font(.headline)
                        .foregroundStyle(.white)
                }
                Text(challenge.topic)
                    .font(.caption)
                    .foregroundStyle(CyberTheme.muted)
            }
            Spacer()
            Image(systemName: isComplete ? "checkmark.seal.fill" : "chevron.right")
                .foregroundStyle(isComplete ? CyberTheme.success : CyberTheme.muted)
                .font(.title3)
        }
        .padding(.vertical, 6)
    }

    private var accentColor: Color {
        switch challenge.accent {
        case .cyan: CyberTheme.accent
        case .orange: CyberTheme.accentWarm
        case .purple: Color.purple
        case .green: CyberTheme.success
        case .pink: Color.pink
        case .yellow: CyberTheme.flagPurple
        }
    }
}

struct ChallengeDetailView: View {
    @Bindable var game: GameState
    let challenge: Challenge
    @State private var flagInput = ""
    @State private var hintIndex = 0
    @State private var statusMessage = ""
    @Environment(\.dismiss) private var dismiss

    private var isComplete: Bool {
        game.completedChallengeIDs.contains(challenge.id)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(challenge.summary)
                        .foregroundStyle(.secondary)
                    Label(challenge.learningGoal, systemImage: "graduationcap.fill")
                        .font(.subheadline)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(CyberTheme.accent.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Hints")
                            .font(.headline)
                        ForEach(challenge.hints.prefix(hintIndex + 1), id: \.self) { hint in
                            Text("• \(hint)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        if hintIndex < challenge.hints.count - 1 {
                            Button("Show next hint") { hintIndex += 1 }
                                .font(.subheadline.weight(.semibold))
                        }
                    }

                    if isComplete {
                        HStack {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundStyle(CyberTheme.success)
                            Text("Challenge complete!")
                                .font(.headline)
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Submit flag")
                                .font(.headline)
                            TextField("CYBER{...}", text: $flagInput)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .font(.body.monospaced())
                                .padding(12)
                                .background(Color(.secondarySystemBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            Button("Submit") { submit() }
                                .buttonStyle(.borderedProminent)
                                .frame(maxWidth: .infinity)
                        }
                    }

                    if !statusMessage.isEmpty {
                        Text(statusMessage)
                            .font(.caption)
                            .foregroundStyle(statusMessage.contains("Correct") ? CyberTheme.success : CyberTheme.danger)
                    }
                }
                .padding()
            }
            .navigationTitle(challenge.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func submit() {
        switch game.submitFlag(flagInput, for: challenge) {
        case .accepted:
            statusMessage = "Correct flag! Great work."
        case .alreadySolved:
            statusMessage = "You already solved this one."
        case .incorrect:
            statusMessage = "Not quite — keep investigating the VM."
        }
    }
}
