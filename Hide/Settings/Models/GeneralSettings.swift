//
//  GeneralSettings.swift
//  Hide
//

import Combine
import OSLog
import SwiftUI

// MARK: - GeneralSettings

/// Model for the app's General settings.
@MainActor
final class GeneralSettings: ObservableObject {
    /// An icon to show in the menu bar, with a different image
    /// for when items are visible or hidden.
    @Published var hideIcon: ControlItemImageSet = .defaultHideIcon

    /// The last user-selected custom Hide icon.
    @Published var lastCustomHideIcon: ControlItemImageSet?

    /// A Boolean value that indicates whether custom Hide icons
    /// should be rendered as template images.
    @Published var customHideIconIsTemplate = false

    /// A Boolean value that indicates whether to show hidden items
    /// in a separate bar below the menu bar.
    @Published var useHideBar = false

    /// The location where the Hide Bar appears.
    @Published var hideBarLocation: HideBarLocation = .dynamic

    /// A Boolean value that indicates whether the hidden section
    /// should automatically rehide.
    @Published var autoRehide = true

    /// A strategy that determines how the auto-rehide feature works.
    @Published var rehideStrategy: RehideStrategy = .smart

    /// A time interval for the auto-rehide feature when its rule
    /// is ``RehideStrategy/timed``.
    @Published var rehideInterval: TimeInterval = 15

    /// Encoder for properties.
    private let encoder = JSONEncoder()

    /// Decoder for properties.
    private let decoder = JSONDecoder()

    /// Storage for internal observers.
    private var cancellables = Set<AnyCancellable>()

    /// The shared app state.
    private(set) weak var appState: AppState?

    /// Performs the initial setup of the model.
    func performSetup(with appState: AppState) {
        self.appState = appState
        loadInitialState()
        configureCancellables()
    }

    /// Loads the model's initial state.
    private func loadInitialState() {
        Defaults.ifPresent(key: .customHideIconIsTemplate, assign: &customHideIconIsTemplate)
        Defaults.ifPresent(key: .useHideBar, assign: &useHideBar)
        Defaults.ifPresent(key: .autoRehide, assign: &autoRehide)
        Defaults.ifPresent(key: .rehideInterval, assign: &rehideInterval)

        Defaults.ifPresent(key: .hideBarLocation) { rawValue in
            if let location = HideBarLocation(rawValue: rawValue) {
                hideBarLocation = location
            }
        }
        Defaults.ifPresent(key: .rehideStrategy) { rawValue in
            if let strategy = RehideStrategy(rawValue: rawValue) {
                rehideStrategy = strategy
            }
        }

        if let data = Defaults.data(forKey: .hideIcon) {
            do {
                hideIcon = try decoder.decode(ControlItemImageSet.self, from: data)
            } catch {
                Logger.serialization.error("Error decoding Hide icon: \(error, privacy: .public)")
            }
            if case .custom = hideIcon.name {
                lastCustomHideIcon = hideIcon
            }
        }
    }

    /// Configures the internal observers for the model.
    private func configureCancellables() {
        var c = Set<AnyCancellable>()

        $hideIcon
            .receive(on: DispatchQueue.main)
            .sink { [weak self] hideIcon in
                guard let self else {
                    return
                }
                if case .custom = hideIcon.name {
                    lastCustomHideIcon = hideIcon
                }
                do {
                    let data = try encoder.encode(hideIcon)
                    Defaults.set(data, forKey: .hideIcon)
                } catch {
                    Logger.serialization.error("Error encoding Hide icon: \(error, privacy: .public)")
                }
            }
            .store(in: &c)

        $customHideIconIsTemplate
            .receive(on: DispatchQueue.main)
            .sink { isTemplate in
                Defaults.set(isTemplate, forKey: .customHideIconIsTemplate)
            }
            .store(in: &c)

        $useHideBar
            .receive(on: DispatchQueue.main)
            .sink { useHideBar in
                Defaults.set(useHideBar, forKey: .useHideBar)
            }
            .store(in: &c)

        $hideBarLocation
            .receive(on: DispatchQueue.main)
            .sink { location in
                Defaults.set(location.rawValue, forKey: .hideBarLocation)
            }
            .store(in: &c)

        $autoRehide
            .receive(on: DispatchQueue.main)
            .sink { autoRehide in
                Defaults.set(autoRehide, forKey: .autoRehide)
            }
            .store(in: &c)

        $rehideStrategy
            .receive(on: DispatchQueue.main)
            .sink { strategy in
                Defaults.set(strategy.rawValue, forKey: .rehideStrategy)
            }
            .store(in: &c)

        $rehideInterval
            .receive(on: DispatchQueue.main)
            .sink { interval in
                Defaults.set(interval, forKey: .rehideInterval)
            }
            .store(in: &c)

        cancellables = c
    }
}

// MARK: - RehideStrategy

/// A type that determines how the auto-rehide feature works.
enum RehideStrategy: Int, CaseIterable, Identifiable {
    /// Menu bar items are rehidden using a smart algorithm.
    case smart = 0
    /// Menu bar items are rehidden after a given time interval.
    case timed = 1
    /// Menu bar items are rehidden when the focused app changes.
    case focusedApp = 2

    var id: Int { rawValue }

    /// Localized string key representation.
    var localized: LocalizedStringKey {
        switch self {
        case .smart: "On click outside"
        case .timed: "Timed"
        case .focusedApp: "On app switch"
        }
    }
}
