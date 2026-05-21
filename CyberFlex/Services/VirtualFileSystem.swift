//
//  VirtualFileSystem.swift
//  CyberFlex
//

import Foundation

final class VirtualFileSystem {
    private(set) var root: VirtualFile

    init() {
        root = Self.buildDefaultFilesystem()
    }

    func reset() {
        root = Self.buildDefaultFilesystem()
    }

    func node(at path: String) -> (parent: VirtualFile?, node: VirtualFile, name: String)? {
        let normalized = normalize(path)
        if normalized == "/" {
            return (nil, root, "/")
        }
        var components = normalized.split(separator: "/").map(String.init)
        guard !components.isEmpty else { return (nil, root, "/") }

        var current = root
        var parent: VirtualFile?
        var lastName = "/"

        for (index, part) in components.enumerated() {
            guard let childIndex = current.children.firstIndex(where: { $0.name == part }) else {
                return nil
            }
            parent = current
            lastName = part
            current = current.children[childIndex]
            if index < components.count - 1, !current.isDirectory {
                return nil
            }
        }
        return (parent, current, lastName)
    }

    func list(path: String, showHidden: Bool) -> [VirtualFile]? {
        guard let (_, node, _) = node(at: path), node.isDirectory else { return nil }
        return node.children.filter { showHidden || !$0.isHidden }
    }

    func read(path: String) -> String? {
        guard let (_, node, _) = node(at: path), !node.isDirectory else { return nil }
        guard node.canRead() else { return nil }
        return node.content
    }

    func chmod(path: String, mode: String) -> String? {
        guard let (parent, node, name) = node(at: path) else {
            return "chmod: cannot access '\(path)': No such file or directory"
        }
        var updated = node
        if let newMode = parseChmod(mode: mode, current: node.permissions) {
            updated.permissions = newMode
        } else {
            return "chmod: invalid mode '\(mode)'"
        }
        replace(node: updated, name: name, parent: parent)
        return nil
    }

    func normalize(_ path: String) -> String {
        var baseComponents: [String] = []
        if path.hasPrefix("/") {
            baseComponents = []
        } else {
            baseComponents = cwdComponents
        }
        for part in path.split(separator: "/", omittingEmptySubsequences: true) {
            if part == "." { continue }
            if part == ".." {
                if !baseComponents.isEmpty { baseComponents.removeLast() }
            } else {
                baseComponents.append(String(part))
            }
        }
        if baseComponents.isEmpty { return "/" }
        return "/" + baseComponents.joined(separator: "/")
    }

    var cwdComponents: [String] = ["home", "student"]

    var currentPath: String {
        if cwdComponents.isEmpty { return "/" }
        return "/" + cwdComponents.joined(separator: "/")
    }

    func changeDirectory(_ path: String) -> String? {
        let target = normalize(path)
        guard let (_, node, _) = node(at: target) else {
            return "cd: \(path): No such file or directory"
        }
        guard node.isDirectory else {
            return "cd: not a directory: \(path)"
        }
        if target == "/" {
            cwdComponents = []
        } else {
            cwdComponents = target.split(separator: "/").map(String.init)
        }
        return nil
    }

    private func replace(node: VirtualFile, name: String, parent: VirtualFile?) {
        if let parent {
            replaceInTree(&root, parentID: parent.id, childName: name, newChild: node)
        } else {
            root = node
        }
    }

    private func replaceInTree(_ current: inout VirtualFile, parentID: UUID, childName: String, newChild: VirtualFile) {
        if current.id == parentID {
            if let idx = current.children.firstIndex(where: { $0.name == childName }) {
                current.children[idx] = newChild
            }
            return
        }
        for i in current.children.indices {
            replaceInTree(&current.children[i], parentID: parentID, childName: childName, newChild: newChild)
        }
    }

    private func parseChmod(mode: String, current: String) -> String? {
        if mode.allSatisfy(\.isNumber), mode.count == 3 {
            return mode
        }
        if mode.hasPrefix("+") || mode.hasPrefix("-") {
            var perms = current.padding(toLength: 3, withPad: "0", startingAt: 0)
            var digits = perms.compactMap { Int(String($0)) }
            guard digits.count == 3 else { return nil }
            let adding = mode.hasPrefix("+")
            for op in mode.dropFirst() {
                let bit: Int
                let index: Int
                switch op {
                case "r": bit = 4; index = 0
                case "w": bit = 2; index = 0
                case "x": bit = 1; index = 0
                default: continue
                }
                if adding {
                    digits[index] |= bit
                } else {
                    digits[index] &= ~bit
                }
            }
            return digits.map(String.init).joined()
        }
        return nil
    }

    private static func buildDefaultFilesystem() -> VirtualFile {
        VirtualFile(
            name: "/",
            isDirectory: true,
            permissions: "755",
            children: [
                VirtualFile(
                    name: "home",
                    isDirectory: true,
                    permissions: "755",
                    children: [
                        VirtualFile(
                            name: "student",
                            isDirectory: true,
                            permissions: "755",
                            children: [
                                VirtualFile(
                                    name: ".secret_flag",
                                    isHidden: true,
                                    permissions: "644",
                                    content: "CYBER{hidden_in_plain_sight}\n\nNice work! Dotfiles are often config files—or CTF flags."
                                ),
                                VirtualFile(
                                    name: "confidential.txt",
                                    permissions: "600",
                                    content: "CYBER{chmod_master}\n\nTop secret: always principle of least privilege."
                                ),
                                VirtualFile(
                                    name: "encoded_note.txt",
                                    permissions: "644",
                                    content: "Q1lCRVJ7bm90X3NlY3JldF9lbmNvZGluZ30=\n"
                                ),
                                VirtualFile(
                                    name: "hashes.txt",
                                    permissions: "644",
                                    content: """
                                    # MD5 hashes from the breached database
                                    admin: 21232f297a57a5a743894a0e4a801fc3
                                    user1: 5f4dcc3b5aa765d61d8327deb882cf99
                                    """
                                ),
                                VirtualFile(
                                    name: "readme.txt",
                                    permissions: "644",
                                    content: """
                                    Welcome to CyberFlex VM!
                                    ─────────────────────────
                                    • Use the Terminal for commands
                                    • Open Challenges to track flags
                                    • Type `help` in the terminal

                                    Good luck, agent.
                                    """
                                ),
                                VirtualFile(
                                    name: "wordlists",
                                    isDirectory: true,
                                    permissions: "755",
                                    children: [
                                        VirtualFile(
                                            name: "common.txt",
                                            permissions: "644",
                                            content: """
                                            password
                                            123456
                                            qwerty
                                            letmein
                                            sunshine
                                            dragon
                                            """
                                        )
                                    ]
                                ),
                                VirtualFile(
                                    name: "photos",
                                    isDirectory: true,
                                    permissions: "755",
                                    children: [
                                        VirtualFile(
                                            name: "vacation.jpg",
                                            permissions: "644",
                                            content: "[Binary image data — use Metadata view]",
                                            metadata: [
                                                "Camera": "CyberFlex Cam 2",
                                                "Location": "Bristol, UK",
                                                "Comment": "CYBER{exif_exposed}",
                                                "Author": "student"
                                            ]
                                        )
                                    ]
                                )
                            ]
                        )
                    ]
                ),
                VirtualFile(
                    name: "var",
                    isDirectory: true,
                    permissions: "755",
                    children: [
                        VirtualFile(
                            name: "log",
                            isDirectory: true,
                            permissions: "755",
                            children: [
                                VirtualFile(
                                    name: "auth.log",
                                    permissions: "644",
                                    content: """
                                    Apr 18 09:01:01 sshd[1201]: Failed password for root from 192.0.2.10 port 4222
                                    Apr 18 09:01:03 sshd[1201]: Failed password for root from 192.0.2.10 port 4222
                                    Apr 18 09:01:05 sshd[1201]: Failed password for admin from 203.0.113.77 port 5111
                                    Apr 18 09:01:06 sshd[1201]: Failed password for admin from 203.0.113.77 port 5111
                                    Apr 18 09:01:07 sshd[1201]: Failed password for admin from 203.0.113.77 port 5111
                                    Apr 18 09:01:08 sshd[1201]: Failed password for admin from 203.0.113.77 port 5111
                                    Apr 18 09:01:09 sshd[1201]: Failed password for admin from 203.0.113.77 port 5111
                                    Apr 18 09:01:10 sshd[1201]: Accepted password for student from 198.51.100.5 port 2200
                                    """
                                )
                            ]
                        ),
                        VirtualFile(
                            name: "www",
                            isDirectory: true,
                            permissions: "755",
                            children: [
                                VirtualFile(
                                    name: "public",
                                    isDirectory: true,
                                    permissions: "755",
                                    children: [
                                        VirtualFile(
                                            name: "welcome.txt",
                                            permissions: "644",
                                            content: "Welcome to the Intranet file viewer."
                                        )
                                    ]
                                ),
                                VirtualFile(
                                    name: "admin_secrets.txt",
                                    permissions: "644",
                                    content: "CYBER{dot_dot_slash}\n\nYou escaped the web root. In real life, validate and canonicalize paths!"
                                )
                            ]
                        )
                    ]
                )
            ]
        )
    }
}
