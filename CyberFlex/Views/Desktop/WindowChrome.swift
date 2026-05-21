//
//  WindowChrome.swift
//  CyberFlex
//

import SwiftUI

struct WindowChrome<Content: View>: View {
    let title: String
    let icon: String
    let tint: Color
    let onClose: () -> Void
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundStyle(tint)
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.white)
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(.white.opacity(0.7))
                }
                .buttonStyle(TouchButton(minHeight: 44))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(CyberTheme.windowHeader)

            content()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .cyberWindow()
    }
}
