//
//  ContentView.swift
//  MacAppTest
//
//  Created by 홍승현 on 2/26/26.
//

import SwiftUI

let sidebarSpring = Animation.spring(response: 0.42, dampingFraction: 0.88)

struct ContentView: View {
    @Binding var isSidebarOpen: Bool
    @State private var trafficLightsWidth: CGFloat = 64

    private let sidebarWidth: CGFloat = 220
    private let borderWidth: CGFloat = 8
    private let contentCornerRadius: CGFloat = 16
    private let themeColor = Color(red: 0.84, green: 0.72, blue: 0.62)
    private let trafficLightsLeadingInset: CGFloat = 18
    private let trafficLightsTopInset: CGFloat = 18
    private let trafficLightsTitleGap: CGFloat = 14

    private var sidebarTravel: CGFloat {
        sidebarWidth + borderWidth
    }

    private var contentLeadingInset: CGFloat {
        borderWidth + (isSidebarOpen ? sidebarTravel : 0)
    }

    private var sidebarHeaderLeadingInset: CGFloat {
        max(72, trafficLightsLeadingInset + trafficLightsWidth + trafficLightsTitleGap)
    }

    var body: some View {
        ZStack {
            themeColor

            ZStack(alignment: .leading) {
                browserCard
                    .padding(.top, borderWidth)
                    .padding(.bottom, borderWidth)
                    .padding(.trailing, borderWidth)
                    .padding(.leading, contentLeadingInset)

                SidebarView(
                    isSidebarOpen: $isSidebarOpen,
                    headerLeadingInset: sidebarHeaderLeadingInset
                )
                    .frame(width: sidebarWidth)
                    .padding(.leading, borderWidth)
                    .padding(.vertical, borderWidth)
                    .clipped()
                    .offset(x: isSidebarOpen ? 0 : -sidebarTravel)
                    .opacity(isSidebarOpen ? 1 : 0.001)
                    .allowsHitTesting(isSidebarOpen)
                    .accessibilityHidden(!isSidebarOpen)
            }
        }
        .ignoresSafeArea()
        .animation(sidebarSpring, value: isSidebarOpen)
        .background {
            WindowAccessor(
                isSidebarOpen: isSidebarOpen,
                sidebarTravel: sidebarTravel,
                leadingInset: borderWidth + trafficLightsLeadingInset,
                topInset: trafficLightsTopInset,
                trafficLightsWidth: $trafficLightsWidth
            )
        }
    }

    private var browserCard: some View {
        VStack(spacing: 0) {
            BrowserToolbarView(isSidebarOpen: $isSidebarOpen)

            Divider()
                .overlay(Color.black.opacity(0.05))

            Color(nsColor: .textBackgroundColor)
        }
        .background(Color(nsColor: .textBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: contentCornerRadius, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 3, y: 1)
    }
}

// MARK: - Browser Chrome

private struct BrowserToolbarView: View {
    @Binding var isSidebarOpen: Bool

    var body: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation(sidebarSpring) {
                    isSidebarOpen.toggle()
                }
            } label: {
                Image(systemName: "sidebar.leading")
                    .font(.system(size: 14, weight: .medium))
            }
            .buttonStyle(ToolbarIconButtonStyle())

            Button {} label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 13, weight: .medium))
            }
            .buttonStyle(ToolbarIconButtonStyle())

            Button {} label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .medium))
            }
            .buttonStyle(ToolbarIconButtonStyle())

            Button {} label: {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 13, weight: .medium))
            }
            .buttonStyle(ToolbarIconButtonStyle())

            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.black.opacity(0.035))
                .frame(height: 30)
                .overlay(alignment: .leading) {
                    Text("about:blank")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.primary.opacity(0.88))
                        .padding(.leading, 12)
                }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .frame(height: 54)
    }
}

private struct ToolbarIconButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(.primary.opacity(configuration.isPressed ? 0.95 : 0.72))
            .frame(width: 18, height: 18)
            .contentShape(Rectangle())
    }
}

// MARK: - Window Configuration

/// Positions the native traffic-light buttons in the sidebar header area.
private struct WindowAccessor: NSViewRepresentable {
    let isSidebarOpen: Bool
    let sidebarTravel: CGFloat
    let leadingInset: CGFloat
    let topInset: CGFloat
    @Binding var trafficLightsWidth: CGFloat

    final class Coordinator {
        var isConfigured = false
        var lastSidebarState: Bool?
        weak var buttonContainer: NSView?
        weak var themeFrame: NSView?
        weak var closeButton: NSButton?
        weak var minimizeButton: NSButton?
        weak var zoomButton: NSButton?
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> NSView { NSView() }

    func updateNSView(_ nsView: NSView, context: Context) {
        guard let window = nsView.window else { return }
        let coordinator = context.coordinator

        if !coordinator.isConfigured {
            window.isMovableByWindowBackground = true
            setupTrafficLights(in: window, coordinator: coordinator)
            coordinator.isConfigured = true
        }

        syncTrafficLightsWidth(using: coordinator)

        let shouldAnimate = coordinator.lastSidebarState != nil && coordinator.lastSidebarState != isSidebarOpen
        coordinator.lastSidebarState = isSidebarOpen
        positionTrafficLights(using: coordinator, animated: shouldAnimate)
    }

    private func setupTrafficLights(in window: NSWindow, coordinator: Coordinator) {
        guard let closeButton = window.standardWindowButton(.closeButton),
              let minimizeButton = window.standardWindowButton(.miniaturizeButton),
              let zoomButton = window.standardWindowButton(.zoomButton),
              let contentView = window.contentView,
              let themeFrame = contentView.superview else { return }

        let hostView: NSView

        if let existingHost = coordinator.buttonContainer {
            hostView = existingHost
        } else {
            let newHost = NSView(frame: .zero)
            newHost.wantsLayer = true
            newHost.layer?.backgroundColor = .clear
            themeFrame.addSubview(newHost, positioned: .above, relativeTo: nil)
            hostView = newHost
        }

        coordinator.buttonContainer = hostView
        coordinator.themeFrame = themeFrame
        coordinator.closeButton = closeButton
        coordinator.minimizeButton = minimizeButton
        coordinator.zoomButton = zoomButton

        layoutTrafficLights(in: hostView, closeButton: closeButton, minimizeButton: minimizeButton, zoomButton: zoomButton)
        hostView.autoresizingMask = [.maxXMargin, .minYMargin]
    }

    private func syncTrafficLightsWidth(using coordinator: Coordinator) {
        guard let container = coordinator.buttonContainer else { return }

        let measuredWidth = container.frame.width
        guard abs(trafficLightsWidth - measuredWidth) > 0.5 else { return }

        DispatchQueue.main.async {
            trafficLightsWidth = measuredWidth
        }
    }

    private func layoutTrafficLights(
        in hostView: NSView,
        closeButton: NSButton,
        minimizeButton: NSButton,
        zoomButton: NSButton
    ) {
        let buttons = [closeButton, minimizeButton, zoomButton]
        let spacing: CGFloat = 6
        let maxHeight = buttons.map(\.frame.height).max() ?? 14

        var x: CGFloat = 0

        for button in buttons {
            if button.superview !== hostView {
                button.removeFromSuperview()
                hostView.addSubview(button)
            }

            let y = (maxHeight - button.frame.height) / 2
            button.setFrameOrigin(NSPoint(x: x, y: y))
            button.autoresizingMask = []
            x += button.frame.width + spacing
        }

        if !buttons.isEmpty {
            x -= spacing
        }

        hostView.frame.size = NSSize(width: x, height: maxHeight)
    }

    private func positionTrafficLights(using coordinator: Coordinator, animated: Bool) {
        guard let container = coordinator.buttonContainer,
              let themeFrame = coordinator.themeFrame else { return }

        let origin = NSPoint(
            x: isSidebarOpen ? leadingInset : leadingInset - sidebarTravel,
            y: themeFrame.bounds.height - container.frame.height - topInset
        )

        guard container.frame.origin != origin || container.alphaValue != (isSidebarOpen ? 1 : 0) else { return }

        if animated {
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.26
                context.timingFunction = CAMediaTimingFunction(controlPoints: 0.22, 1, 0.36, 1)
                container.animator().setFrameOrigin(origin)
                container.animator().alphaValue = isSidebarOpen ? 1 : 0
            }
        } else {
            container.setFrameOrigin(origin)
            container.alphaValue = isSidebarOpen ? 1 : 0
        }
    }
}

#Preview {
    @Previewable @State var isSidebarOpen = true
    ContentView(isSidebarOpen: $isSidebarOpen)
        .frame(width: 1100, height: 720)
}
