//
//  DesktopView.swift
//  CyberFlex
//

import SwiftUI

struct DesktopView: View {
    @Bindable var game: GameState
    @Bindable var soundtrack: SoundtrackPlayer
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private var columns: [GridItem] {
        [GridItem(.adaptive(minimum: 96, maximum: 120), spacing: 20)]
    }

    var body: some View {
        ZStack {
            CyberTheme.desktopGradient
                .ignoresSafeArea()

            // Subtle grid
            Canvas { context, size in
                let step: CGFloat = 48
                var path = Path()
                for x in stride(from: 0, through: size.width, by: step) {
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x, y: size.height))
                }
                for y in stride(from: 0, through: size.height, by: step) {
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: size.width, y: y))
                }
                context.stroke(path, with: .color(.white.opacity(0.03)), lineWidth: 1)
            }
            .ignoresSafeArea()

            VStack(spacing: 0) {
                StatusBarView(
                    game: game,
                    capturedFlags: game.completedCount,
                    totalFlags: game.totalChallenges,
                    soundtrack: soundtrack
                )

                HStack(alignment: .top, spacing: 0) {
                    if horizontalSizeClass == .regular {
                        desktopIcons
                            .frame(width: 120)
                            .padding(.top, 24)
                    }

                    ZStack {
                        if game.openApps.isEmpty {
                            emptyDesktop
                        } else {
                            windowStack
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }

                if horizontalSizeClass != .regular {
                    dock
                }
            }

            if let toast = game.toastMessage {
                toastBanner(toast)
            }
        }
        .sheet(isPresented: welcomeBinding) {
            WelcomeSheet(game: game)
        }
        .onChange(of: game.toastMessage) { _, new in
            guard new != nil else { return }
            Task {
                try? await Task.sleep(for: .seconds(2.5))
                await MainActor.run { game.toastMessage = nil }
            }
        }
    }

    private var welcomeBinding: Binding<Bool> {
        Binding(
            get: { !game.hasSeenWelcome },
            set: { _ in }
        )
    }

    private var desktopIcons: some View {
        LazyVGrid(columns: columns, spacing: 24) {
            ForEach(DesktopApp.allCases) { app in
                TouchIconButton(systemName: app.icon, label: app.title, tint: app.tint) {
                    game.open(app)
                }
            }
        }
        .padding(.horizontal, 8)
    }

    private var dock: some View {
        HStack(spacing: 12) {
            ForEach(DesktopApp.allCases) { app in
                Button {
                    game.open(app)
                } label: {
                    Image(systemName: app.icon)
                        .font(.title2)
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(
                            Circle()
                                .fill(game.activeApp == app ? app.tint : Color.white.opacity(0.12))
                        )
                }
                .buttonStyle(TouchButton())
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial.opacity(0.5))
    }

    private var emptyDesktop: some View {
        VStack(spacing: 16) {
            Image(systemName: "desktopcomputer")
                .font(.system(size: 56))
                .foregroundStyle(CyberTheme.accent.opacity(0.8))
            Text("CyberFlex VM")
                .font(.title.bold())
                .foregroundStyle(.white)
            Text("Explore the Challenges. Build your knowledge.")
                .foregroundStyle(CyberTheme.muted)
            if horizontalSizeClass != .regular {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 20) {
                    ForEach(DesktopApp.allCases) { app in
                        TouchIconButton(systemName: app.icon, label: app.title, tint: app.tint) {
                            game.open(app)
                        }
                    }
                }
                .padding(.top, 24)
            }
        }
        .padding()
    }

    @ViewBuilder
    private var windowStack: some View {
        if horizontalSizeClass == .regular {
            // iPad: show active window large
            if let active = game.activeApp {
                appWindow(active)
                    .padding(24)
            }
        } else {
            // iPhone: full-screen active app
            if let active = game.activeApp {
                appWindow(active)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 8)
            }
        }
    }

    @ViewBuilder
    private func appWindow(_ app: DesktopApp) -> some View {
        WindowChrome(title: app.title, icon: app.icon, tint: app.tint) {
            game.close(app)
        } content: {
            switch app {
            case .files: FilesAppView(game: game)
            case .terminal: TerminalAppView(game: game)
            case .browser: BrowserAppView(game: game)
            case .challenges: ChallengesAppView(game: game)
            }
        }
    }

    private func toastBanner(_ text: String) -> some View {
        VStack {
            Spacer()
            Text(text)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .background(CyberTheme.success.opacity(0.92))
                .clipShape(Capsule())
                .padding(.bottom, horizontalSizeClass == .regular ? 24 : 90)
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .animation(.spring(duration: 0.35), value: text)
    }
}

private struct WelcomeSheet: View {
    @Bindable var game: GameState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    InfoSheetHeader(title: "Welcome to CyberFlex")

                    Text("CyberFlex is a hands-on cyber security learning app. Explore a safe virtual machine with **Files**, **Terminal**, and **Browser** apps, then complete capture-the-flag challenges covering hidden files, permissions, hashes, and more.")
                        .foregroundStyle(.secondary)

                    VStack(alignment: .leading, spacing: 10) {
                        tip("Open CTF Challenges to see your missions")
                        tip("Use Terminal commands like ls, cat, chmod")
                        tip("Submit flags when you find CYBER{...} text")
                    }

                    DeveloperInfoSection()

                    Button("Enter the VM") {
                        game.markWelcomeSeen()
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)

                    ResetProgressButton(game: game)
                }
                .padding()
            }
            .navigationTitle("Start")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.medium, .large])
        .interactiveDismissDisabled()
    }

    private func tip(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(CyberTheme.success)
            Text(text)
                .font(.subheadline)
        }
    }
}
