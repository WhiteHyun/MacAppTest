//
//  MacAppTestApp.swift
//  MacAppTest
//
//  Created by 홍승현 on 2/26/26.
//

import SwiftUI

@main
struct MacAppTestApp: App {
    @State private var isSidebarOpen = true

    var body: some Scene {
        WindowGroup {
            ContentView(isSidebarOpen: $isSidebarOpen)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1100, height: 720)
        .commands {
            CommandGroup(replacing: .saveItem) {
                Button("Toggle Sidebar") {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.86)) {
                        isSidebarOpen.toggle()
                    }
                }
                .keyboardShortcut("s", modifiers: .command)
            }
        }
    }
}
