//
//  TouchButton.swift
//  CyberFlex
//

import SwiftUI

struct TouchButton: ButtonStyle {
    var minHeight: CGFloat = CyberTheme.minTouch

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(minHeight: minHeight)
            .opacity(configuration.isPressed ? 0.75 : 1)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct TouchIconButton: View {
    let systemName: String
    let label: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: systemName)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: CyberTheme.iconSize, height: CyberTheme.iconSize)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(tint.gradient)
                            .shadow(color: tint.opacity(0.4), radius: 8, y: 4)
                    )
                Text(label)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.white.opacity(0.92))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .frame(width: 88)
            }
        }
        .buttonStyle(TouchButton())
    }
}
