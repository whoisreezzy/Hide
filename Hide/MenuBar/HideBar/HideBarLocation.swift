//
//  HideBarLocation.swift
//  Hide
//

import SwiftUI

/// Locations where the Hide Bar can appear.
enum HideBarLocation: Int, CaseIterable, Identifiable {
    /// The Hide Bar will appear in different locations based on context.
    case dynamic = 0

    /// The Hide Bar will appear centered below the mouse pointer.
    case mousePointer = 1

    /// The Hide Bar will appear centered below the Hide icon.
    case hideIcon = 2

    var id: Int { rawValue }

    /// Localized string key representation.
    var localized: LocalizedStringKey {
        switch self {
        case .dynamic: "Dynamic"
        case .mousePointer: "Below the pointer"
        case .hideIcon: "Below the icon"
        }
    }
}
