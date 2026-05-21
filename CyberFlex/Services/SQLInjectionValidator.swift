//
//  SQLInjectionValidator.swift
//  CyberFlex
//

import Foundation

/// Normalizes quote characters so SQLi payloads work with iOS smart punctuation keyboards.
enum SQLInjectionValidator {
    /// Characters that users may type instead of ASCII `'` on mobile keyboards.
    private static let quoteCharacters: Set<Character> = [
        "'",       // U+0027 apostrophe
        "`",       // U+0060 grave accent
        "\u{00B4}", // acute accent
        "\u{2018}", // left single quotation mark
        "\u{2019}", // right single quotation mark (common iOS default)
        "\u{201A}", // single low-9 quotation mark
        "\u{201B}", // single high-reversed-9 quotation mark
        "\u{02BB}", // modifier letter turned comma
        "\u{02BC}", // modifier letter apostrophe
        "\u{2032}", // prime
    ]

    private static let doubleQuoteCharacters: Set<Character> = [
        "\"",      // U+0022
        "\u{201C}", // left double quotation mark
        "\u{201D}", // right double quotation mark
        "\u{201E}", // double low-9 quotation mark
        "\u{201F}", // double high-reversed-9 quotation mark
    ]

    static func normalizeQuotes(_ input: String) -> String {
        String(input.map { character in
            if quoteCharacters.contains(character) { return "'" }
            if doubleQuoteCharacters.contains(character) { return "\"" }
            return character
        })
    }

    static func isSuccessfulInjection(username: String, password: String) -> Bool {
        let user = normalizeQuotes(username).lowercased()
        _ = normalizeQuotes(password).lowercased()

        if matchesClassicPayloads(user) { return true }
        if matchesAdminCommentBypass(user) { return true }
        if matchesTautologyBypass(user) { return true }
        return false
    }

    private static func matchesClassicPayloads(_ user: String) -> Bool {
        let payloads = [
            "admin'--",
            "admin'#",
            "' or '1'='1",
            "' or 1=1--",
            "' or 1=1#",
            "\" or \"1\"=\"1",
            "' or ''='",
        ]
        return payloads.contains { user.contains($0) }
    }

    private static func matchesAdminCommentBypass(_ user: String) -> Bool {
        guard user.contains("admin") else { return false }
        return user.contains("--") || user.contains("#") || user.contains("/*")
    }

    private static func matchesTautologyBypass(_ user: String) -> Bool {
        guard user.contains(" or ") else { return false }
        let hasEquality = user.contains("=") || user.contains(" like ")
        let hasAlwaysTrue = user.contains("1=1")
            || user.contains("'1'='1")
            || user.contains("\"1\"=\"1")
            || user.contains("''=''")
        return hasEquality && hasAlwaysTrue
    }
}
