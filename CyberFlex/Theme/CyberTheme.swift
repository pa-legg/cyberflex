//
//  CyberTheme.swift
//  CyberFlex
//

import SwiftUI

enum CyberTheme {
    static let desktopGradient = LinearGradient(
        colors: [
            Color(red: 0.06, green: 0.09, blue: 0.18),
            Color(red: 0.10, green: 0.14, blue: 0.28),
            Color(red: 0.05, green: 0.08, blue: 0.14)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let windowBackground = Color(red: 0.11, green: 0.13, blue: 0.20)
    static let windowHeader = Color(red: 0.16, green: 0.19, blue: 0.30)
    static let terminalBackground = Color(red: 0.02, green: 0.05, blue: 0.04)
    static let terminalGreen = Color(red: 0.35, green: 0.95, blue: 0.55)
    static let terminalDim = Color(red: 0.25, green: 0.55, blue: 0.38)
    static let accent = Color(red: 0.35, green: 0.75, blue: 1.0)
    static let accentWarm = Color(red: 1.0, green: 0.55, blue: 0.25)
    static let flagPurple = Color(red: 0.62, green: 0.38, blue: 0.95)
    static let danger = Color(red: 1.0, green: 0.35, blue: 0.40)
    static let success = Color(red: 0.30, green: 0.90, blue: 0.55)
    static let muted = Color.white.opacity(0.55)
    static let card = Color.white.opacity(0.06)
    static let cardBorder = Color.white.opacity(0.12)

    static let minTouch: CGFloat = 48
    static let iconSize: CGFloat = 64
    static let cornerRadius: CGFloat = 14
}

struct CyberWindowStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(CyberTheme.windowBackground)
            .clipShape(RoundedRectangle(cornerRadius: CyberTheme.cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: CyberTheme.cornerRadius)
                    .stroke(CyberTheme.cardBorder, lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.45), radius: 24, y: 12)
    }
}

extension View {
    func cyberWindow() -> some View {
        modifier(CyberWindowStyle())
    }
}
