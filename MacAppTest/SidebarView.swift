//
//  SidebarView.swift
//  MacAppTest
//
//  Created by 홍승현 on 3/11/26.
//

import SwiftUI

struct SidebarView: View {
    @Binding var isSidebarOpen: Bool
    let headerLeadingInset: CGFloat
    @State private var selectedFolder: String? = "AI"
    @State private var hoveredFolder: String?

    private let shortcutItems: [SidebarShortcut] = [
        .init(symbol: "chevron.left.forwardslash.chevron.right", tint: .black.opacity(0.78)),
        .init(symbol: "g.circle.fill", tint: .blue),
        .init(symbol: "g.circle.fill", tint: .blue),
        .init(symbol: "apple.logo", tint: .blue),
        .init(symbol: "safari.fill", tint: .blue),
        .init(symbol: "safari.fill", tint: .blue)
    ]

    private let folders = ["AI", "Pull Requests", "Back Office", "QA"]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header

            shortcutsGrid
                .padding(.horizontal, 8)
                .padding(.bottom, 14)

            pinnedTabsButton
                .padding(.horizontal, 8)
                .padding(.bottom, 4)

            VStack(spacing: 4) {
                ForEach(folders, id: \.self) { folder in
                    folderRow(title: folder)
                }
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 14)

            activeTabCard
                .padding(.horizontal, 8)
                .padding(.bottom, 8)

            Button {} label: {
                HStack(spacing: 10) {
                    Image(systemName: "plus")
                        .font(.system(size: 15, weight: .medium))
                    Text("New Tab")
                        .font(.system(size: 13, weight: .medium))
                    Spacer()
                }
                .foregroundStyle(.primary.opacity(0.52))
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 8)

            Spacer(minLength: 0)
        }
        .frame(maxHeight: .infinity, alignment: .top)
    }

    private var header: some View {
        HStack(spacing: 8) {
            Text("Work")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.primary.opacity(0.9))

            Spacer()

            Button {
                withAnimation(sidebarSpring) {
                    isSidebarOpen = false
                }
            } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.primary.opacity(0.56))
                    .frame(width: 24, height: 24)
            }
            .buttonStyle(.plain)
        }
        .padding(.leading, headerLeadingInset)
        .padding(.trailing, 12)
        .padding(.top, 10)
        .padding(.bottom, 12)
        .frame(height: 52, alignment: .bottom)
    }

    private var shortcutsGrid: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3),
            spacing: 10
        ) {
            ForEach(Array(shortcutItems.enumerated()), id: \.offset) { _, item in
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.white.opacity(0.16))
                    .frame(height: 46)
                    .overlay {
                        Image(systemName: item.symbol)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(item.tint)
                    }
            }
        }
    }

    private var pinnedTabsButton: some View {
        SidebarCapsuleButton {
            HStack(spacing: 10) {
                Text("📌")
                    .font(.system(size: 15))
                Text("Pinned Tabs from Arc")
                    .font(.system(size: 13, weight: .medium))
                Spacer()
            }
            .foregroundStyle(.primary.opacity(0.82))
        }
    }

    private var activeTabCard: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(Color.white.opacity(0.78))
            .frame(height: 42)
            .overlay {
                HStack(spacing: 10) {
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .fill(Color.black.opacity(0.08))
                        .frame(width: 18, height: 18)

                    Text("about:blank")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.primary.opacity(0.82))

                    Spacer()
                }
                .padding(.horizontal, 12)
            }
            .shadow(color: .black.opacity(0.04), radius: 5, y: 1)
    }

    private func folderRow(title: String) -> some View {
        let isSelected = selectedFolder == title
        let isHovered = hoveredFolder == title

        return SidebarCapsuleButton(background: backgroundColor(isSelected: isSelected, isHovered: isHovered)) {
            HStack(spacing: 10) {
                Image(systemName: "folder.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary.opacity(0.92))

                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.primary.opacity(0.82))

                Spacer()
            }
        }
        .onTapGesture {
            selectedFolder = title
        }
        .onHover { isHovered in
            hoveredFolder = isHovered ? title : nil
        }
    }

    private func backgroundColor(isSelected: Bool, isHovered: Bool) -> Color {
        if isSelected {
            return Color.white.opacity(0.22)
        }
        if isHovered {
            return Color.white.opacity(0.15)
        }
        return Color.white.opacity(0.11)
    }
}

private struct SidebarCapsuleButton<Content: View>: View {
    var background: Color = Color.white.opacity(0.12)
    @ViewBuilder var content: Content

    var body: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(background)
            .frame(height: 42)
            .overlay {
                content
                    .padding(.horizontal, 12)
            }
    }
}

private struct SidebarShortcut {
    let symbol: String
    let tint: Color
}

#Preview {
    @Previewable @State var isSidebarOpen = true
    SidebarView(isSidebarOpen: $isSidebarOpen, headerLeadingInset: 96)
        .frame(width: 220, height: 720)
        .background(Color(red: 0.84, green: 0.72, blue: 0.62))
}
