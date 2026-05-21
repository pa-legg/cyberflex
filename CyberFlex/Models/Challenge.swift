//
//  Challenge.swift
//  CyberFlex
//

import Foundation

struct Challenge: Identifiable, Hashable {
    let id: String
    let number: Int
    let title: String
    let topic: String
    let summary: String
    let learningGoal: String
    let hints: [String]
    let flag: String
    let icon: String
    let accent: ChallengeAccent

    enum ChallengeAccent: String, Hashable {
        case cyan, orange, purple, green, pink, yellow
    }
}

extension Challenge {
    static let all: [Challenge] = [
        Challenge(
            id: "hidden-files",
            number: 1,
            title: "Hidden Files",
            topic: "OSINT & Discovery",
            summary: "Secrets are not always visible. Learn how dotfiles and hidden folders work on Unix systems.",
            learningGoal: "Use `ls -a` or enable “Show hidden” in Files to reveal files starting with `.`",
            hints: [
                "In Terminal, try `ls` vs `ls -a` in your home folder.",
                "Look for a file named `.secret_flag` in /home/student.",
                "In Files, toggle “Show hidden files” in the toolbar."
            ],
            flag: "CYBER{hidden_in_plain_sight}",
            icon: "eye.slash.fill",
            accent: .cyan
        ),
        Challenge(
            id: "permissions",
            number: 2,
            title: "File Permissions",
            topic: "Access Control",
            summary: "Linux uses read/write/execute bits. A locked file cannot be read until permissions are fixed.",
            learningGoal: "Use `chmod` to grant read access, then `cat` the confidential file.",
            hints: [
                "Run `ls -l` in /home/student to see permission strings like `-rwx------`.",
                "Try `chmod 644 confidential.txt` or `chmod +r confidential.txt`.",
                "After fixing permissions, `cat confidential.txt`."
            ],
            flag: "CYBER{chmod_master}",
            icon: "lock.shield.fill",
            accent: .orange
        ),
        Challenge(
            id: "brute-force",
            number: 3,
            title: "Brute Force",
            topic: "Authentication",
            summary: "Weak passwords can be guessed by trying many combinations. Never reuse short dictionary words.",
            learningGoal: "Use the wordlist in Files, then the Browser login lab to find the correct password.",
            hints: [
                "Open /home/student/wordlists/common.txt in Files or Terminal.",
                "In Browser → Security Lab, try passwords from the list one by one.",
                "The correct password is a common English word from the list."
            ],
            flag: "CYBER{stop_reusing_passwords}",
            icon: "key.fill",
            accent: .purple
        ),
        Challenge(
            id: "hash-cracking",
            number: 4,
            title: "Hash Cracking",
            topic: "Cryptography",
            summary: "Hashes are one-way fingerprints of data. If the password is weak, it can still be recovered.",
            learningGoal: "Run `crack` on the hash in hashes.txt using the bundled wordlist.",
            hints: [
                "Read /home/student/hashes.txt with `cat`.",
                "In Terminal: `crack 5f4dcc3b5aa765d61d8327deb882cf99`",
                "The cracked password is a very common pet name."
            ],
            flag: "CYBER{hash_busted}",
            icon: "number.square.fill",
            accent: .green
        ),
        Challenge(
            id: "base64",
            number: 5,
            title: "Encoding (Base64)",
            topic: "Data Representation",
            summary: "Base64 is encoding, not encryption. It hides data from casual glances only.",
            learningGoal: "Decode the message in encoded_note.txt using `base64 -d`.",
            hints: [
                "Open encoded_note.txt from /home/student.",
                "In Terminal: `base64 -d encoded_note.txt`",
                "The decoded text contains your flag."
            ],
            flag: "CYBER{not_secret_encoding}",
            icon: "doc.text.fill",
            accent: .yellow
        ),
        Challenge(
            id: "directory-traversal",
            number: 6,
            title: "Path Traversal",
            topic: "Web Security",
            summary: "Poorly validated file paths let attackers escape the web root with `../` sequences.",
            learningGoal: "In the Browser file viewer, traverse up to read `admin_secrets.txt`.",
            hints: [
                "Open Browser → Intranet Files.",
                "The URL shows `?file=welcome.txt`. Try `../admin_secrets.txt`.",
                "Submit the flag you find inside the secret file."
            ],
            flag: "CYBER{dot_dot_slash}",
            icon: "folder.badge.gearshape",
            accent: .pink
        ),
        Challenge(
            id: "log-analysis",
            number: 7,
            title: "Log Analysis",
            topic: "Incident Response",
            summary: "Server logs record who did what and when. Analysts hunt anomalies to find attackers.",
            learningGoal: "Find the IP address with repeated failed SSH logins in auth.log.",
            hints: [
                "Read /var/log/auth.log in Terminal or Files.",
                "Look for lines containing `Failed password`.",
                "One IP appears far more often than the others."
            ],
            flag: "CYBER{203.0.113.77}",
            icon: "list.bullet.rectangle.fill",
            accent: .cyan
        ),
        Challenge(
            id: "sql-injection",
            number: 8,
            title: "SQL Injection",
            topic: "Application Security",
            summary: "Unsanitized input can break out of SQL queries and bypass login checks.",
            learningGoal: "Bypass the Staff Portal login using a classic SQLi payload.",
            hints: [
                "Open Browser → Staff Portal.",
                "Try username: admin'-- (any apostrophe style on iPhone works).",
                "Or use ' OR '1'='1 — smart quotes from the iOS keyboard are accepted too."
            ],
            flag: "CYBER{bobby_tables}",
            icon: "tablecells.fill",
            accent: .orange
        ),
        Challenge(
            id: "phishing",
            number: 9,
            title: "Phishing Awareness",
            topic: "Human Factors",
            summary: "Attackers impersonate trusted senders. Spot urgency, odd domains, and suspicious links.",
            learningGoal: "Identify the fraudulent email in Mail and report its fake domain.",
            hints: [
                "Open Browser → Mail. Read all three messages carefully.",
                "Compare sender domains to the real university domain `uwecyber.ac.uk`.",
                "Submit the typosquatted domain from the phishing message."
            ],
            flag: "CYBER{uwecyber-ac.uk}",
            icon: "envelope.badge.shield.half.filled",
            accent: .purple
        ),
        Challenge(
            id: "metadata",
            number: 10,
            title: "Metadata Leaks",
            topic: "Privacy",
            summary: "Files can carry hidden properties—titles, authors, GPS—beyond visible content.",
            learningGoal: "Inspect metadata on vacation.jpg in Files to recover the embedded flag.",
            hints: [
                "In Files, navigate to /home/student/photos.",
                "Tap vacation.jpg, then “View metadata”.",
                "The Comment field holds the flag."
            ],
            flag: "CYBER{exif_exposed}",
            icon: "camera.fill",
            accent: .green
        )
    ]
}
