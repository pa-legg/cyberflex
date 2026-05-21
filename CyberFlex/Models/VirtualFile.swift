//
//  VirtualFile.swift
//  CyberFlex
//

import Foundation

struct VirtualFile: Identifiable, Hashable {
    let id: UUID
    var name: String
    var isDirectory: Bool
    var isHidden: Bool
    /// Unix-style permission string e.g. "644" or "600"
    var permissions: String
    var content: String?
    var metadata: [String: String]
    var children: [VirtualFile]

    init(
        id: UUID = UUID(),
        name: String,
        isDirectory: Bool = false,
        isHidden: Bool = false,
        permissions: String = "644",
        content: String? = nil,
        metadata: [String: String] = [:],
        children: [VirtualFile] = []
    ) {
        self.id = id
        self.name = name
        self.isDirectory = isDirectory
        self.isHidden = isHidden
        self.permissions = permissions
        self.content = content
        self.metadata = metadata
        self.children = children
    }

    var permissionString: String {
        let p = permissions.padding(toLength: 3, withPad: "0", startingAt: 0)
        func triplet(_ digit: Character) -> String {
            let n = Int(String(digit)) ?? 0
            return "\(n & 4 != 0 ? "r" : "-")\(n & 2 != 0 ? "w" : "-")\(n & 1 != 0 ? "x" : "-")"
        }
        let chars = Array(p)
        guard chars.count == 3 else { return "----------" }
        let prefix = isDirectory ? "d" : "-"
        return prefix + triplet(chars[0]) + triplet(chars[1]) + triplet(chars[2])
    }

    func canRead() -> Bool {
        let p = permissions.padding(toLength: 3, withPad: "0", startingAt: 0)
        guard let first = p.first, let v = Int(String(first)) else { return false }
        return v & 4 != 0
    }
}
