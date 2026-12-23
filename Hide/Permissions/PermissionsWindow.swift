//
//  PermissionsWindow.swift
//  Hide
//

import SwiftUI

struct PermissionsWindow: Scene {
    @ObservedObject var appState: AppState

    var body: some Scene {
        HideWindow(id: .permissions) {
            PermissionsView()
                .onWindowChange { window in
                    guard let window else {
                        return
                    }
                    window.standardWindowButton(.closeButton)?.isHidden = true
                    window.standardWindowButton(.miniaturizeButton)?.isHidden = true
                    window.standardWindowButton(.zoomButton)?.isHidden = true
                }
        }
        .windowResizability(.contentSize)
        .environmentObject(appState)
        .environmentObject(appState.permissions)
    }
}
