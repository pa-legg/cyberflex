//
//  TerminalAppView.swift
//  CyberFlex
//

import SwiftUI

struct TerminalAppView: View {
    @Bindable var game: GameState
    @State private var input = ""
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 4) {
                        ForEach(game.terminal.lines) { line in
                            Text(line.text)
                                .font(.system(.body, design: .monospaced))
                                .foregroundStyle(line.isError ? CyberTheme.danger : (line.isCommand ? CyberTheme.terminalGreen : CyberTheme.terminalDim))
                                .textSelection(.enabled)
                                .id(line.id)
                        }
                    }
                    .padding(12)
                }
                .onChange(of: game.terminal.lines.count) { _, _ in
                    if let last = game.terminal.lines.last?.id {
                        withAnimation { proxy.scrollTo(last, anchor: .bottom) }
                    }
                }
            }

            HStack(spacing: 10) {
                Text("\(game.fileSystem.currentPath)$")
                    .font(.system(.subheadline, design: .monospaced))
                    .foregroundStyle(CyberTheme.terminalGreen)
                TextField("command", text: $input)
                    .font(.system(.body, design: .monospaced))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($focused)
                    .submitLabel(.go)
                    .onSubmit(runCommand)
                Button(action: runCommand) {
                    Image(systemName: "return")
                        .font(.title3.weight(.bold))
                        .frame(width: 48, height: 48)
                        .background(CyberTheme.terminalGreen.opacity(0.2))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(TouchButton())
            }
            .padding(12)
            .background(Color.black.opacity(0.35))
        }
        .background(CyberTheme.terminalBackground)
    }

    private func runCommand() {
        let cmd = input
        input = ""
        game.terminal.run(cmd)
        autoSubmitFlags(from: cmd)
    }

    private func autoSubmitFlags(from command: String) {
        let challenges = Challenge.all
        if command.contains("cat") && command.contains(".secret_flag") {
            _ = game.submitFlag(challenges[0].flag, for: challenges[0])
        }
        if command.contains("chmod") && command.contains("confidential") {
            if let content = game.fileSystem.read(path: "/home/student/confidential.txt"),
               content.contains(challenges[1].flag) {
                _ = game.submitFlag(challenges[1].flag, for: challenges[1])
            }
        }
        if command.contains("base64") && command.contains("encoded_note") {
            _ = game.submitFlag(challenges[4].flag, for: challenges[4])
        }
        if command.contains("crack") {
            _ = game.submitFlag(challenges[3].flag, for: challenges[3])
        }
        if command.contains("auth.log") {
            _ = game.submitFlag(challenges[6].flag, for: challenges[6])
        }
    }
}
