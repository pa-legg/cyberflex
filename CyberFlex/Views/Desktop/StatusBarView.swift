//
//  StatusBarView.swift
//  CyberFlex
//

import Combine
import SwiftUI

struct StatusBarView: View {
    @Bindable var game: GameState
    let capturedFlags: Int
    let totalFlags: Int
    @Bindable var soundtrack: SoundtrackPlayer

    @State private var timeString = ""
    @State private var showAbout = false

    var body: some View {
        HStack(spacing: 16) {
            HStack(spacing: 6) {
                Image(systemName: "flag.fill")
                    .foregroundStyle(CyberTheme.flagPurple)
                Text("\(capturedFlags)/\(totalFlags)")
                    .font(.caption.weight(.bold).monospacedDigit())
            }
            Spacer()
            HStack(spacing: 14) {
                Button {
                    showAbout = true
                } label: {
                    Image(systemName: "info.circle")
                }
                .buttonStyle(.plain)
                .accessibilityLabel("About CyberFlex")

                Button {
                    soundtrack.toggleMute()
                } label: {
                    Image(systemName: soundtrack.isMuted ? "speaker.slash.fill" : "speaker.wave.1.fill")
                }
                .buttonStyle(.plain)
                .accessibilityLabel(soundtrack.isMuted ? "Unmute soundtrack" : "Mute soundtrack")

                Image(systemName: "battery.100")
                Image(systemName: "wifi")
                Text(timeString)
                    .font(.caption.weight(.semibold).monospacedDigit())
            }
            .font(.caption)
            .foregroundStyle(.white.opacity(0.85))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial.opacity(0.35))
        .onAppear { updateTime() }
        .onReceive(Timer.publish(every: 30, on: .main, in: .common).autoconnect()) { _ in
            updateTime()
        }
        .sheet(isPresented: $showAbout) {
            AboutSheet(game: game)
        }
    }

    private func updateTime() {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        timeString = formatter.string(from: Date())
    }
}

private struct AboutSheet: View {
    @Bindable var game: GameState
    @Environment(\.dismiss) private var dismiss
    @State private var detent: PresentationDetent = .fraction(0.72)

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                InfoSheetHeader()

                Text("CyberFlex is a hands-on cyber security learning app. Explore a safe virtual machine with **Files**, **Terminal**, and **Browser** apps, then complete capture-the-flag challenges covering hidden files, permissions, hashes, and more.")
                    .foregroundStyle(.secondary)

                DeveloperInfoSection()

                Spacer(minLength: 16)

                Button("Done") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .frame(maxWidth: .infinity)

                ResetProgressButton(game: game)
            }
            .padding()
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.fraction(0.72), .large], selection: $detent)
    }
}
