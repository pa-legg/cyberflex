//
//  TerminalEngine.swift
//  CyberFlex
//

import CryptoKit
import Foundation

struct TerminalLine: Identifiable, Hashable {
    let id = UUID()
    let text: String
    let isCommand: Bool
    let isError: Bool

    init(_ text: String, isCommand: Bool = false, isError: Bool = false) {
        self.text = text
        self.isCommand = isCommand
        self.isError = isError
    }
}

final class TerminalEngine {
    private let fs: VirtualFileSystem
    private(set) var lines: [TerminalLine] = []
    private let crackWordlist = ["password", "123456", "sunshine", "letmein", "dragon", "qwerty"]

    init(fileSystem: VirtualFileSystem) {
        self.fs = fileSystem
        lines.append(TerminalLine("CyberFlex Terminal v1.0 — type `help` to begin."))
    }

    func run(_ input: String) {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        lines.append(TerminalLine("\(fs.currentPath)$ \(trimmed)", isCommand: true))

        let parts = trimmed.split(separator: " ", omittingEmptySubsequences: true).map(String.init)
        guard let command = parts.first?.lowercased() else { return }
        let args = Array(parts.dropFirst())

        switch command {
        case "help":
            print("""
            Available commands:
              ls [-a]          list directory
              cd <path>        change directory
              pwd              print working directory
              cat <file>       print file (needs read permission)
              chmod <mode> <f> change permissions (e.g. 644, +r)
              base64 -d <file> decode base64 file
              crack <hash>     crack MD5 against wordlist
              clear            clear screen
              whoami           current user
            """)

        case "clear":
            lines.removeAll()
            lines.append(TerminalLine("Screen cleared."))

        case "whoami":
            print("student")

        case "pwd":
            print(fs.currentPath)

        case "ls":
            let showHidden = args.contains("-a") || args.contains("-la")
            let path = args.last(where: { !$0.hasPrefix("-") }) ?? "."
            let resolved = fs.normalize(path == "." ? fs.currentPath : path)
            guard let entries = fs.list(path: resolved, showHidden: showHidden) else {
                err("ls: cannot access '\(path)': No such file or directory")
                return
            }
            let listing = entries.map { entry in
                let hidden = entry.isHidden ? "" : ""
                let suffix = entry.isDirectory ? "/" : ""
                return (entry.isHidden ? ".\(entry.name)" : entry.name) + suffix
            }.joined(separator: "  ")
            print(listing.isEmpty ? "(empty)" : listing)

        case "cd":
            guard let target = args.first else {
                err("cd: missing operand")
                return
            }
            if let error = fs.changeDirectory(target) {
                err(error)
            }

        case "cat":
            guard let file = args.first else {
                err("cat: missing file operand")
                return
            }
            let path = fs.normalize(file)
            if let content = fs.read(path: path) {
                print(content.trimmingCharacters(in: .newlines))
            } else if fs.node(at: path) != nil {
                err("cat: \(file): Permission denied")
            } else {
                err("cat: \(file): No such file or directory")
            }

        case "chmod":
            guard args.count >= 2 else {
                err("chmod: missing operand")
                return
            }
            let mode = args[0]
            let file = args[1]
            let path = fs.normalize(file)
            if let error = fs.chmod(path: path, mode: mode) {
                err(error)
            }

        case "base64":
            if args.first == "-d", let file = args.dropFirst().first {
                let path = fs.normalize(file)
                guard let raw = fs.read(path: path) else {
                    err("base64: cannot read '\(file)'")
                    return
                }
                if let data = Data(base64Encoded: raw.trimmingCharacters(in: .whitespacesAndNewlines)),
                   let decoded = String(data: data, encoding: .utf8) {
                    print(decoded)
                } else {
                    err("base64: invalid input")
                }
            } else {
                err("Usage: base64 -d <file>")
            }

        case "crack":
            guard let hash = args.first?.lowercased() else {
                err("Usage: crack <md5hash>")
                return
            }
            print("Cracking \(hash) ...")
            for word in crackWordlist {
                if md5(word) == hash {
                    print("Match found: \(word)")
                    print("Flag hint: submit CYBER{hash_busted} in Challenges after cracking.")
                    return
                }
            }
            err("No match in wordlist. Try hashes from ~/hashes.txt")

        default:
            err("\(command): command not found")
        }
    }

    private func print(_ text: String) {
        for line in text.split(separator: "\n", omittingEmptySubsequences: false) {
            lines.append(TerminalLine(String(line)))
        }
    }

    private func err(_ text: String) {
        lines.append(TerminalLine(text, isError: true))
    }

    private func md5(_ string: String) -> String {
        Insecure.MD5.hash(data: Data(string.utf8)).map { String(format: "%02x", $0) }.joined()
    }
}
