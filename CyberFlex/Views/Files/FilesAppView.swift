//
//  FilesAppView.swift
//  CyberFlex
//

import SwiftUI

struct FilesAppView: View {
    @Bindable var game: GameState
    @State private var pathComponents: [String] = ["home", "student"]
    @State private var selectedFile: VirtualFile?
    @State private var showMetadata = false

    private var currentPath: String {
        if pathComponents.isEmpty { return "/" }
        return "/" + pathComponents.joined(separator: "/")
    }

    var body: some View {
        VStack(spacing: 0) {
            toolbar
            Divider().overlay(Color.white.opacity(0.1))
            breadcrumb
            List {
                if pathComponents.count > 0 || pathComponents != ["home", "student"] {
                    Button {
                        navigateUp()
                    } label: {
                        Label("..", systemImage: "arrow.turn.up.left")
                    }
                    .listRowBackground(CyberTheme.card)
                }
                ForEach(visibleEntries) { entry in
                    Button {
                        open(entry)
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: entry.isDirectory ? "folder.fill" : fileIcon(entry))
                                .font(.title2)
                                .foregroundStyle(entry.isDirectory ? CyberTheme.accentWarm : CyberTheme.accent)
                                .frame(width: 36)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(displayName(entry))
                                    .font(.body.weight(.medium))
                                    .foregroundStyle(.white)
                                Text(entry.permissionString)
                                    .font(.caption.monospaced())
                                    .foregroundStyle(CyberTheme.muted)
                            }
                            Spacer()
                            if !entry.canRead() && !entry.isDirectory {
                                Image(systemName: "lock.fill")
                                    .foregroundStyle(CyberTheme.danger)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .listRowBackground(CyberTheme.card)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
        .background(CyberTheme.windowBackground)
        .sheet(item: $selectedFile) { file in
            FilePreviewSheet(game: game, file: file, showMetadata: $showMetadata)
        }
    }

    private var toolbar: some View {
        HStack {
            Toggle(isOn: $game.showHiddenFiles) {
                Label("Hidden", systemImage: "eye.slash")
                    .font(.subheadline.weight(.medium))
            }
            .toggleStyle(.button)
            .tint(CyberTheme.accent)
            Spacer()
            Text(currentPath)
                .font(.caption.monospaced())
                .foregroundStyle(CyberTheme.muted)
                .lineLimit(1)
        }
        .padding(12)
    }

    private var breadcrumb: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 4) {
                Image(systemName: "internaldrive")
                Text("CyberFlex VM")
                ForEach(pathComponents, id: \.self) { part in
                    Image(systemName: "chevron.right")
                        .font(.caption2)
                    Text(part)
                }
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(CyberTheme.muted)
            .padding(.horizontal, 12)
            .padding(.bottom, 8)
        }
    }

    private var visibleEntries: [VirtualFile] {
        game.fileSystem.list(path: currentPath, showHidden: game.showHiddenFiles) ?? []
    }

    private func displayName(_ entry: VirtualFile) -> String {
        if entry.isHidden, !entry.name.hasPrefix(".") {
            return ".\(entry.name)"
        }
        return entry.name
    }

    private func fileIcon(_ entry: VirtualFile) -> String {
        if entry.name.hasSuffix(".jpg") { return "photo.fill" }
        if entry.name.hasSuffix(".txt") { return "doc.text.fill" }
        return "doc.fill"
    }

    private func navigateUp() {
        if !pathComponents.isEmpty {
            pathComponents.removeLast()
        }
    }

    private func open(_ entry: VirtualFile) {
        if entry.isDirectory {
            pathComponents.append(entry.name)
        } else {
            selectedFile = entry
            showMetadata = false
            if entry.name.contains("secret_flag"),
               let content = entry.content, content.contains(Challenge.all[0].flag) {
                _ = game.submitFlag(Challenge.all[0].flag, for: Challenge.all[0])
            }
        }
    }
}

private struct FilePreviewSheet: View {
    @Bindable var game: GameState
    let file: VirtualFile
    @Binding var showMetadata: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if showMetadata, !file.metadata.isEmpty {
                        metadataView
                    } else if let content = file.content {
                        if file.canRead() {
                            Text(content)
                                .font(.body.monospaced())
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        } else {
                            permissionDenied
                        }
                    }
                }
                .padding()
            }
            .background(CyberTheme.windowBackground)
            .navigationTitle(file.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                }
                if !file.metadata.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(showMetadata ? "Show content" : "View metadata") {
                            showMetadata.toggle()
                            if showMetadata, file.name == "vacation.jpg" {
                                _ = game.submitFlag(Challenge.all[9].flag, for: Challenge.all[9])
                            }
                        }
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private var metadataView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Metadata")
                .font(.headline)
            ForEach(file.metadata.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                HStack(alignment: .top) {
                    Text(key)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(CyberTheme.muted)
                        .frame(width: 90, alignment: .leading)
                    Text(value)
                        .font(.subheadline.monospaced())
                        .textSelection(.enabled)
                }
                .padding(.vertical, 4)
            }
        }
        .foregroundStyle(.white)
    }

    private var permissionDenied: some View {
        VStack(spacing: 12) {
            Image(systemName: "lock.fill")
                .font(.largeTitle)
                .foregroundStyle(CyberTheme.danger)
            Text("Permission denied")
                .font(.headline)
            Text("Fix permissions in Terminal with chmod, then try again.")
                .font(.subheadline)
                .foregroundStyle(CyberTheme.muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 40)
        .foregroundStyle(.white)
    }
}
