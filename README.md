# CyberFlex

**Learn cyber security by doing.** CyberFlex is an iOS app that puts you inside a safe, simulated virtual machine — complete with desktop apps, a terminal, and capture-the-flag (CTF) challenges inspired by hands-on security labs.

Built with SwiftUI for iPhone and iPad.

## Features

- **Desktop VM** — A cyber-themed desktop with a status bar, dock (iPhone), and windowed apps (iPad).
- **Files** — Browse a virtual filesystem, read documents, and discover hidden files.
- **Terminal** — Run Unix-style commands (`ls`, `cd`, `cat`, `chmod`, `base64`, `crack`, and more).
- **Browser** — Interactive security labs including login brute-force and SQL injection scenarios.
- **CTF Challenges** — 10 guided missions with hints, learning goals, and flag submission.
- **Progress tracking** — Flag counter in the status bar; progress persists between sessions.
- **Ambient soundtrack** — Optional background audio with mute control.

## Challenges

| # | Challenge | Topic |
|---|-----------|-------|
| 1 | Hidden Files | OSINT & Discovery |
| 2 | File Permissions | Access Control |
| 3 | Brute Force | Authentication |
| 4 | Hash Cracking | Cryptography |
| 5 | Encoding (Base64) | Data Encoding |
| 6 | Path Traversal | Web Security |
| 7 | Log Analysis | Incident Response |
| 8 | SQL Injection | Web Security |
| 9 | Phishing Awareness | Social Engineering |
| 10 | Metadata Leaks | OSINT |

Find flags in the format `CYBER{...}` and submit them from the Challenges app.

## Requirements

- Xcode 16 or later
- iOS 18+ (Simulator or device)
- Swift 5

## Getting Started

1. Clone the repository:
   ```bash
   git clone https://github.com/pa-legg/cyberflex.git
   cd cyberflex
   ```
2. Open `CyberFlex.xcodeproj` in Xcode.
3. Select an iPhone or iPad simulator (or a connected device).
4. Build and run (**⌘R**).

On first launch, a welcome sheet introduces the VM. Use the **info** icon in the status bar anytime to open the About screen.

## Project Structure

```
CyberFlex/
├── Models/          Challenge definitions and virtual file types
├── Services/        Game state, terminal engine, virtual filesystem
├── Theme/           Colors and shared styling
├── Views/           Desktop, Files, Terminal, Browser, Challenges UI
└── Resources/       Ambient soundtrack
Marketing/
└── Screenshots/     App Store screenshot assets
```

## Developer

**Phil Legg**

- Website: [pa-legg.github.io](http://pa-legg.github.io)
- GitHub: [@pa-legg](https://github.com/pa-legg)

## License

This project is provided for educational purposes. See the repository for license details.
