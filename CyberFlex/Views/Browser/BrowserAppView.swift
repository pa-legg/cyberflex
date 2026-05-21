//
//  BrowserAppView.swift
//  CyberFlex
//

import SwiftUI

/// Light “web page” palette — isolated from the app-wide dark color scheme.
private enum BrowserTheme {
    static let page = Color(red: 0.93, green: 0.94, blue: 0.97)
    static let chrome = Color(red: 0.98, green: 0.99, blue: 1.0)
    static let card = Color.white
    static let text = Color(red: 0.10, green: 0.12, blue: 0.18)
    static let textSecondary = Color(red: 0.38, green: 0.42, blue: 0.50)
    static let border = Color(red: 0.82, green: 0.85, blue: 0.90)
}

enum BrowserSection: String, CaseIterable, Identifiable {
    case home
    case bruteForce
    case intranet
    case sqlPortal
    case mail

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: "Home"
        case .bruteForce: "Security Lab"
        case .intranet: "Intranet Files"
        case .sqlPortal: "Staff Portal"
        case .mail: "Mail"
        }
    }
}

struct BrowserAppView: View {
    @Bindable var game: GameState
    @State private var section: BrowserSection = .home

    var body: some View {
        VStack(spacing: 0) {
            addressBar
            if section != .home {
                sitePicker
            }
            ScrollView {
                Group {
                    switch section {
                    case .home: homePage
                    case .bruteForce: BruteForceLab(game: game)
                    case .intranet: IntranetLab(game: game)
                    case .sqlPortal: SQLPortalLab(game: game)
                    case .mail: PhishingMailLab(game: game)
                    }
                }
                .padding(16)
            }
        }
        .background(BrowserTheme.page)
        .foregroundStyle(BrowserTheme.text)
        .colorScheme(.light)
    }

    private var addressBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "lock.fill")
                .foregroundStyle(CyberTheme.success)
            Text(urlForSection)
                .font(.caption.monospaced())
                .foregroundStyle(BrowserTheme.text)
                .lineLimit(1)
            Spacer()
            Button {
                section = .home
            } label: {
                Image(systemName: "house.fill")
                    .foregroundStyle(BrowserTheme.text)
            }
            .buttonStyle(TouchButton(minHeight: 40))
        }
        .padding(12)
        .background(BrowserTheme.chrome)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(BrowserTheme.border)
                .frame(height: 1)
        }
    }

    private var sitePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(BrowserSection.allCases.filter { $0 != .home }) { item in
                    Button(item.title) { section = item }
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(section == item ? CyberTheme.accent : BrowserTheme.card)
                        .foregroundStyle(section == item ? .white : BrowserTheme.text)
                        .clipShape(Capsule())
                        .overlay {
                            if section != item {
                                Capsule().stroke(BrowserTheme.border, lineWidth: 1)
                            }
                        }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .background(BrowserTheme.chrome)
    }

    private var urlForSection: String {
        switch section {
        case .home: "https://learn.cyberflex.local"
        case .bruteForce: "https://lab.cyberflex.local/login"
        case .intranet: "https://intranet.cyberflex.local/view?file=welcome.txt"
        case .sqlPortal: "https://staff.cyberflex.local/portal"
        case .mail: "https://mail.cyberflex.local"
        }
    }

    private var homePage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("CyberFlex Web")
                .font(.largeTitle.bold())
                .foregroundStyle(BrowserTheme.text)
            Text("Training sites for hands-on security labs.")
                .foregroundStyle(BrowserTheme.textSecondary)
            ForEach(BrowserSection.allCases.filter { $0 != .home }) { item in
                Button {
                    section = item
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.title)
                                .font(.headline)
                                .foregroundStyle(BrowserTheme.text)
                            Text(subtitle(for: item))
                                .font(.caption)
                                .foregroundStyle(BrowserTheme.textSecondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(BrowserTheme.textSecondary)
                    }
                    .padding()
                    .background(BrowserTheme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(BrowserTheme.border, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func subtitle(for section: BrowserSection) -> String {
        switch section {
        case .bruteForce: "Practice password guessing safely"
        case .intranet: "Path traversal practice"
        case .sqlPortal: "SQL injection login bypass"
        case .mail: "Spot the phishing email"
        default: ""
        }
    }
}

// MARK: - Labs

private struct BruteForceLab: View {
    @Bindable var game: GameState
    @State private var username = "admin"
    @State private var password = ""
    @State private var message = "Enter a password from the wordlist."

    var body: some View {
        labCard(title: "Login — Security Lab") {
            Text("This system has no lockout. Try passwords from common.txt in your VM.")
                .font(.subheadline)
            TextField("Username", text: $username)
                .textFieldStyle(.roundedBorder)
            SecureField("Password", text: $password)
                .textFieldStyle(.roundedBorder)
            Button("Sign in") { attempt() }
                .buttonStyle(.borderedProminent)
            Text(message)
                .font(.caption)
                .foregroundStyle(message.contains("Success") ? CyberTheme.success : BrowserTheme.textSecondary)
            Text("Attempts: \(game.bruteForceAttempts)")
                .font(.caption2.monospaced())
                .foregroundStyle(BrowserTheme.textSecondary)
        }
    }

    private func attempt() {
        if game.checkBruteForcePassword(password) {
            message = "Success! Flag auto-submitted to Challenges."
        } else {
            message = "Access denied. Keep trying dictionary words…"
        }
    }
}

private struct IntranetLab: View {
    @Bindable var game: GameState
    @State private var fileQuery = "welcome.txt"
    @State private var response = ""

    var body: some View {
        labCard(title: "Intranet File Viewer") {
            HStack {
                Text("?file=")
                    .font(.caption.monospaced())
                TextField("filename", text: $fileQuery)
                    .textFieldStyle(.roundedBorder)
            }
            Button("Load file") {
                response = game.unlockPathTraversal(fileName: fileQuery) ?? "Error loading file"
            }
            .buttonStyle(.borderedProminent)
            if !response.isEmpty {
                Text(response)
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(BrowserTheme.text)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(BrowserTheme.page)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(BrowserTheme.border, lineWidth: 1)
                    )
                    .textSelection(.enabled)
            }
        }
    }
}

private struct SQLPortalLab: View {
    @Bindable var game: GameState
    @State private var username = ""
    @State private var password = ""
    @State private var message = "Staff portal — authorized users only."

    var body: some View {
        labCard(title: "Staff Portal") {
            Text("Hint: the backend builds SQL like `SELECT * FROM users WHERE name='\(username)' AND pass='…'`")
                .font(.caption)
                .foregroundStyle(BrowserTheme.textSecondary)
            Text("Tip: iPhone curly apostrophes (’) count the same as straight quotes (').")
                .font(.caption2)
                .foregroundStyle(BrowserTheme.textSecondary)
            TextField("Username", text: $username)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(.asciiCapable)
                .textFieldStyle(.roundedBorder)
            SecureField("Password", text: $password)
                .textFieldStyle(.roundedBorder)
            Button("Login") {
                if game.checkSQLInjection(username: username, password: password) {
                    message = "Query broken — welcome, admin. Flag submitted!"
                } else {
                    message = "Invalid credentials."
                }
            }
            .buttonStyle(.borderedProminent)
            Text(message)
                .font(.caption)
                .foregroundStyle(BrowserTheme.textSecondary)
        }
    }
}

private struct PhishingMailLab: View {
    @Bindable var game: GameState
    @State private var domainGuess = ""
    @State private var feedback = ""

    var body: some View {
        labCard(title: "Inbox") {
            mailRow(
                from: "it-support@uwecyber.ac.uk",
                subject: "Scheduled maintenance tonight",
                body: "Services may be offline 02:00–04:00. No action required.",
                suspicious: false
            )
            mailRow(
                from: "security@uwecyber-ac.uk",
                subject: "URGENT: Your account will be deleted",
                body: "Click here immediately to verify your password or lose access.",
                suspicious: true
            )
            mailRow(
                from: "professor@uwecyber.ac.uk",
                subject: "Lab materials uploaded",
                body: "See the shared drive for this week's exercises.",
                suspicious: false
            )
            Divider().padding(.vertical, 8)
            Text("Report the phishing sender's domain (e.g. evil.com):")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(BrowserTheme.text)
            TextField("fake-domain", text: $domainGuess)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)
            Button("Submit report") {
                switch game.checkPhishingDomain(domainGuess) {
                case .accepted: feedback = "Correct! That typosquatted domain was the phish."
                case .alreadySolved: feedback = "Already reported."
                case .incorrect: feedback = "Not quite — compare domains character by character."
                }
            }
            .buttonStyle(.borderedProminent)
            if !feedback.isEmpty {
                Text(feedback)
                    .font(.caption)
                    .foregroundStyle(BrowserTheme.textSecondary)
            }
        }
    }

    private func mailRow(from: String, subject: String, body: String, suspicious: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(from)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(BrowserTheme.text)
                if suspicious {
                    Text("SUSPICIOUS")
                        .font(.caption2.weight(.bold))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(CyberTheme.danger.opacity(0.15))
                        .foregroundStyle(CyberTheme.danger)
                        .clipShape(Capsule())
                }
            }
            Text(subject)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(BrowserTheme.text)
            Text(body)
                .font(.caption)
                .foregroundStyle(BrowserTheme.textSecondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(BrowserTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(suspicious ? CyberTheme.danger.opacity(0.45) : BrowserTheme.border, lineWidth: 1)
        )
    }
}

@ViewBuilder
private func labCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
    VStack(alignment: .leading, spacing: 12) {
        Text(title)
            .font(.title2.bold())
            .foregroundStyle(BrowserTheme.text)
        content()
    }
    .foregroundStyle(BrowserTheme.text)
    .padding(16)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(BrowserTheme.card)
    .clipShape(RoundedRectangle(cornerRadius: 16))
    .overlay(
        RoundedRectangle(cornerRadius: 16)
            .stroke(BrowserTheme.border, lineWidth: 1)
    )
    .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
}
