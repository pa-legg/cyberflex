//
//  GameState.swift
//  CyberFlex
//

import Foundation
import SwiftUI

enum DesktopApp: String, CaseIterable, Identifiable {
    case files
    case terminal
    case browser
    case challenges

    var id: String { rawValue }

    var title: String {
        switch self {
        case .files: "Files"
        case .terminal: "Terminal"
        case .browser: "Web Browser"
        case .challenges: "CTF Challenges"
        }
    }

    var icon: String {
        switch self {
        case .files: "folder.fill"
        case .terminal: "terminal.fill"
        case .browser: "globe"
        case .challenges: "flag.fill"
        }
    }

    var tint: Color {
        switch self {
        case .files: Color(red: 0.95, green: 0.78, blue: 0.25)
        case .terminal: CyberTheme.terminalGreen
        case .browser: CyberTheme.accent
        case .challenges: CyberTheme.flagPurple
        }
    }
}

@Observable
final class GameState {
    let fileSystem = VirtualFileSystem()
    private(set) var terminal: TerminalEngine

    var openApps: [DesktopApp] = []
    var activeApp: DesktopApp?
    var showHiddenFiles = false
    var completedChallengeIDs: Set<String> = []
    var toastMessage: String?
    var hasSeenWelcome = false

    // Browser lab state
    var bruteForceAttempts = 0
    var pathTraversalUnlocked = false

    private let progressKey = "cyberflex.completed"
    private let welcomeKey = "cyberflex.welcome"

    init() {
        terminal = TerminalEngine(fileSystem: fileSystem)
        loadProgress()
    }

    var completedCount: Int { completedChallengeIDs.count }
    var totalChallenges: Int { Challenge.all.count }

    func loadProgress() {
        if let saved = UserDefaults.standard.array(forKey: progressKey) as? [String] {
            completedChallengeIDs = Set(saved)
        }
        hasSeenWelcome = UserDefaults.standard.bool(forKey: welcomeKey)
    }

    func saveProgress() {
        UserDefaults.standard.set(Array(completedChallengeIDs), forKey: progressKey)
        UserDefaults.standard.set(hasSeenWelcome, forKey: welcomeKey)
    }

    func open(_ app: DesktopApp) {
        if !openApps.contains(app) {
            openApps.append(app)
        }
        activeApp = app
    }

    func close(_ app: DesktopApp) {
        openApps.removeAll { $0 == app }
        if activeApp == app {
            activeApp = openApps.last
        }
    }

    func submitFlag(_ input: String, for challenge: Challenge) -> FlagResult {
        let normalized = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard normalized.caseInsensitiveCompare(challenge.flag) == .orderedSame else {
            return .incorrect
        }
        if completedChallengeIDs.contains(challenge.id) {
            return .alreadySolved
        }
        completedChallengeIDs.insert(challenge.id)
        saveProgress()
        showToast("Flag captured! \(challenge.title) complete.")
        return .accepted
    }

    func markWelcomeSeen() {
        hasSeenWelcome = true
        saveProgress()
    }

    func resetProgress() {
        completedChallengeIDs.removeAll()
        fileSystem.reset()
        terminal = TerminalEngine(fileSystem: fileSystem)
        bruteForceAttempts = 0
        pathTraversalUnlocked = false
        showHiddenFiles = false
        saveProgress()
        showToast("Progress reset. Good luck!")
    }

    func showToast(_ message: String) {
        toastMessage = message
    }

    func checkBruteForcePassword(_ password: String) -> Bool {
        bruteForceAttempts += 1
        if password == "sunshine" {
            _ = submitFlag(Challenge.all[2].flag, for: Challenge.all[2])
            return true
        }
        return false
    }

    func checkSQLInjection(username: String, password: String) -> Bool {
        guard SQLInjectionValidator.isSuccessfulInjection(username: username, password: password) else {
            return false
        }
        _ = submitFlag(Challenge.all[7].flag, for: Challenge.all[7])
        return true
    }

    func checkPhishingDomain(_ input: String) -> FlagResult {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let challenge = Challenge.all[8]
        if trimmed == challenge.flag.lowercased()
            || trimmed == "uwecyber-ac.uk"
            || trimmed == "cyber{uwecyber-ac.uk}" {
            return submitFlag(challenge.flag, for: challenge)
        }
        if completedChallengeIDs.contains(challenge.id) {
            return .alreadySolved
        }
        return .incorrect
    }

    func unlockPathTraversal(fileName: String) -> String? {
        let normalized = fileName.replacingOccurrences(of: "\\", with: "/")
        if normalized.contains("admin_secrets") {
            pathTraversalUnlocked = true
            if let content = fileSystem.read(path: "/var/www/admin_secrets.txt") {
                _ = submitFlag(Challenge.all[5].flag, for: Challenge.all[5])
                return content
            }
        }
        if normalized.contains("..") {
            return fileSystem.read(path: "/var/www/admin_secrets.txt")
                ?? "403 Forbidden — but you are on the right track. Try `../admin_secrets.txt`"
        }
        return fileSystem.read(path: "/var/www/public/\(fileName)")
            ?? "404 Not Found"
    }

    enum FlagResult {
        case accepted
        case incorrect
        case alreadySolved
    }
}
