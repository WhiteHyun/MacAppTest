//
//  ContentView.swift
//  MacAppTest
//
//  Created by 홍승현 on 2/26/26.
//

import SwiftUI

let sidebarSpring = Animation.spring(response: 0.42, dampingFraction: 0.88)

@MainActor
final class WindowBridge {
    weak var window: NSWindow?

    func attach(_ window: NSWindow) {
        self.window = window
    }

    func performClose() {
        window?.performClose(nil)
    }

    func performMiniaturize() {
        window?.miniaturize(nil)
    }

    func performZoom() {
        window?.zoom(nil)
    }
}

struct ContentView: View {
    @Binding var isSidebarOpen: Bool
    @State private var windowBridge = WindowBridge()

    private let sidebarWidth: CGFloat = 220
    private let borderWidth: CGFloat = 6
    private let contentCornerRadius: CGFloat = 10
    private let themeColor = Color(red: 0.84, green: 0.72, blue: 0.62)

    private var sidebarTravel: CGFloat {
        sidebarWidth + borderWidth
    }

    private var contentLeadingInset: CGFloat {
        borderWidth + (isSidebarOpen ? sidebarTravel : 0)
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
                    onCloseWindow: { windowBridge.performClose() },
                    onMinimizeWindow: { windowBridge.performMiniaturize() },
                    onZoomWindow: { windowBridge.performZoom() }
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
            WindowAccessor(windowBridge: windowBridge)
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

private struct WindowAccessor: NSViewRepresentable {
    let windowBridge: WindowBridge

    func makeNSView(context: Context) -> TrafficLightHidingView {
        TrafficLightHidingView(windowBridge: windowBridge)
    }

    func updateNSView(_ nsView: TrafficLightHidingView, context: Context) {}
}

private final class TrafficLightHidingView: NSView {
    private let windowBridge: WindowBridge
    private var isConfigured = false

    init(windowBridge: WindowBridge) {
        self.windowBridge = windowBridge
        super.init(frame: .zero)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        guard let window, !isConfigured else { return }
        isConfigured = true

        window.isMovableByWindowBackground = true
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        windowBridge.attach(window)

        hideTrafficLights()
        DispatchQueue.main.async { [weak self] in
            self?.hideTrafficLights()
        }
    }

    private func hideTrafficLights() {
        guard let window else { return }
        for buttonType: NSWindow.ButtonType in [.closeButton, .miniaturizeButton, .zoomButton] {
            window.standardWindowButton(buttonType)?.isHidden = true
        }
        window.standardWindowButton(.closeButton)?.superview?.isHidden = true
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView(isSidebarOpen: .constant(true))
            .frame(width: 1100, height: 720)
    }
}
