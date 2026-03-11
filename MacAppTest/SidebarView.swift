//
//  SidebarView.swift
//  MacAppTest
//
//  Created by 홍승현 on 3/11/26.
//

import SwiftUI

struct SidebarView: View {
    @Binding var isSidebarOpen: Bool
    @State private var selectedTab: String? = "SwiftUI Docs"
    @State private var hoveredTab: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // System traffic lights occupy this area + sidebar toggle
            HStack {
                Spacer()

                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.86)) {
                        isSidebarOpen = false
                    }
                } label: {
                    Image(systemName: "sidebar.leading")
                        .font(.system(size: 14))
                        .foregroundStyle(.primary.opacity(0.6))
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 7)
            .padding(.horizontal, 12)
            .frame(height: 52, alignment: .top)

            // Search bar
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 12))
                    .foregroundStyle(.primary.opacity(0.5))
                Text("Search or Enter URL...")
                    .font(.system(size: 13))
                    .foregroundStyle(.primary.opacity(0.5))
                Spacer()
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(Color.black.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
            .padding(.horizontal, 12)
            .padding(.bottom, 16)

            // Tabs
            ScrollView {
                VStack(alignment: .leading, spacing: 2) {
                    SidebarSection(title: "Pinned") {
                        tabItem(icon: "globe", title: "Apple", color: .blue)
                        tabItem(icon: "envelope.fill", title: "Gmail", color: .red)
                        tabItem(icon: "message.fill", title: "Messages", color: .green)
                    }

                    SidebarSection(title: "Today") {
                        tabItem(icon: "doc.text.fill", title: "SwiftUI Docs", color: .orange)
                        tabItem(
                            icon: "chevron.left.forwardslash.chevron.right",
                            title: "GitHub - MacAppTest",
                            color: .purple,
                            id: "GitHub"
                        )
                    }
                }
                .padding(.horizontal, 8)
            }

            Spacer()

            // Bottom bar
            HStack {
                Button {} label: {
                    Image(systemName: "plus")
                        .font(.system(size: 14))
                        .foregroundStyle(.primary.opacity(0.6))
                }
                .buttonStyle(.plain)

                Spacer()

                Button {} label: {
                    Image(systemName: "square.on.square")
                        .font(.system(size: 12))
                        .foregroundStyle(.primary.opacity(0.6))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .frame(maxHeight: .infinity)
    }

    private func tabItem(
        icon: String,
        title: String,
        color: Color,
        id: String? = nil
    ) -> some View {
        let tabId = id ?? title
        return SidebarTabItem(
            icon: icon,
            title: title,
            color: color,
            isSelected: selectedTab == tabId,
            isHovered: hoveredTab == tabId
        ) {
            selectedTab = tabId
        }
        .onHover { isHovered in
            hoveredTab = isHovered ? tabId : nil
        }
    }
}

// MARK: - Components

private struct SidebarSection<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.primary.opacity(0.4))
                .padding(.horizontal, 8)
                .padding(.top, 12)
                .padding(.bottom, 4)

            content
        }
    }
}

private struct SidebarTabItem: View {
    let icon: String
    let title: String
    let color: Color
    let isSelected: Bool
    let isHovered: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                RoundedRectangle(cornerRadius: 5)
                    .fill(color.gradient)
                    .frame(width: 22, height: 22)
                    .overlay {
                        Image(systemName: icon)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(.white)
                    }

                Text(title)
                    .font(.system(size: 13))
                    .lineLimit(1)
                    .foregroundStyle(.primary)

                Spacer()
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(backgroundColor)
            )
        }
        .buttonStyle(.plain)
    }

    private var backgroundColor: Color {
        if isSelected {
            return Color.white.opacity(0.2)
        } else if isHovered {
            return Color.white.opacity(0.1)
        }
        return .clear
    }
}

#Preview {
    @Previewable @State var isSidebarOpen = true
    SidebarView(isSidebarOpen: $isSidebarOpen)
        .frame(width: 220, height: 720)
        .background(Color(red: 0.84, green: 0.72, blue: 0.62))
}
