//
//  SoundWindowApp.swift
//  Sound Window
//
//  Entry point for the macOS app. Creates a single window that behaves
//  as a reactive sound surface. No menus or chrome beyond system defaults.
//

import SwiftUI

@main
struct SoundWindowApp: App {
    // Shared state: window size drives tempo; visibility drives audio ramp
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .frame(minWidth: 200, minHeight: 150)
        }
        .windowStyle(.automatic)
        .defaultSize(width: 500, height: 400)
        .commands {
            // Remove extra menu items; keep only default app menu
            CommandGroup(replacing: .newItem) { }
        }
    }
}
