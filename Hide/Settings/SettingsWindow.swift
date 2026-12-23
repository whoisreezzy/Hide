//
//  SettingsWindow.swift
//  Hide
//

import SwiftUI

struct SettingsWindow: Scene {
    @ObservedObject var appState: AppState

    var body: some Scene {
        HideWindow(id: .settings) {
            SettingsView(navigationState: appState.navigationState)
        }
        .commandsRemoved()
        .windowResizability(.contentSize)
        .environmentObject(appState)
    }
}
