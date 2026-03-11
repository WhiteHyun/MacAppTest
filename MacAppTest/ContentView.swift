//
//  ContentView.swift
//  MacAppTest
//
//  Created by 홍승현 on 2/26/26.
//

import SwiftUI

struct ContentView: View {
    @Binding var isSidebarOpen: Bool

    private let sidebarWidth: CGFloat = 220
    private let borderWidth: CGFloat = 8
    private let contentCornerRadius: CGFloat = 16
    private let themeColor = Color(red: 0.84, green: 0.72, blue: 0.62)

    var body: some View {
        ZStack {
            // Window background = theme color (visible as border frame)
            themeColor

            HStack(spacing: 0) {
                // Sidebar
                SidebarView(isSidebarOpen: $isSidebarOpen)
                    .frame(width: sidebarWidth)
                    .frame(width: isSidebarOpen ? sidebarWidth : 0, alignment: .leading)
                    .clipped()

                // Content card — inset from edges, creating the border effect
                ZStack {
                    Color(nsColor: .textBackgroundColor)

                    VStack(spacing: 12) {
                        Image(systemName: "macwindow")
                            .font(.system(size: 48))
                            .foregroundStyle(.quaternary)
                        Text("Arc-Style Browser")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundStyle(.tertiary)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: contentCornerRadius, style: .continuous))
                .padding(borderWidth)
            }
        }
        .ignoresSafeArea()
        .background {
            WindowAccessor(isSidebarOpen: isSidebarOpen)
        }
    }
}

// MARK: - Window Configuration

/// Animates system traffic light buttons to slide in/out with the sidebar.
private struct WindowAccessor: NSViewRepresentable {
    let isSidebarOpen: Bool

    final class Coordinator {
        var isConfigured = false
        var lastSidebarState: Bool?
        var originalContainerFrame: NSRect?
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> WindowConfigView {
        let view = WindowConfigView()
        view.coordinator = context.coordinator
        view.isSidebarOpen = isSidebarOpen
        return view
    }

    func updateNSView(_ nsView: WindowConfigView, context: Context) {
        nsView.isSidebarOpen = isSidebarOpen

        guard let window = nsView.window else { return }

        if !context.coordinator.isConfigured {
            window.isMovableByWindowBackground = true
            context.coordinator.isConfigured = true
        }

        guard context.coordinator.lastSidebarState != isSidebarOpen else { return }
        context.coordinator.lastSidebarState = isSidebarOpen

        // Animate system traffic light buttons by moving their container
        guard let closeButton = window.standardWindowButton(.closeButton),
              let container = closeButton.superview else { return }

        if context.coordinator.originalContainerFrame == nil {
            context.coordinator.originalContainerFrame = container.frame
        }

        guard let originalFrame = context.coordinator.originalContainerFrame else { return }

        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.35
            ctx.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            if isSidebarOpen {
                container.animator().frame = originalFrame
                container.animator().alphaValue = 1
            } else {
                var offscreenFrame = originalFrame
                offscreenFrame.origin.x = -originalFrame.width
                container.animator().frame = offscreenFrame
                container.animator().alphaValue = 0
            }
        }
    }

    final class WindowConfigView: NSView {
        var coordinator: Coordinator?
        var isSidebarOpen = true

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard let window, let coordinator, !coordinator.isConfigured else { return }
            coordinator.isConfigured = true
            window.isMovableByWindowBackground = true
        }
    }
}

#Preview {
    @Previewable @State var isSidebarOpen = true
    ContentView(isSidebarOpen: $isSidebarOpen)
        .frame(width: 1100, height: 720)
}
