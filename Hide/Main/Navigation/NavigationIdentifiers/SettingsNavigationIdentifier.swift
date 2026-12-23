//
//  SettingsNavigationIdentifier.swift
//  Hide
//

import SwiftUI

/// The navigation identifier type for the "Settings" interface.
enum SettingsNavigationIdentifier: String, CaseIterable, Identifiable {
    case general = "Settings"
    case menuBarLayout = "Menu Bar Layout"

    var id: Self { self }

    /// A localized description for the identifier's navigation destination.
    var localized: LocalizedStringKey { LocalizedStringKey(rawValue) }

    /// The system symbol for the identifier's navigation destination.
    var systemImage: String {
        switch self {
        case .general: "gear"
        case .menuBarLayout: "display"
        }
    }
}
