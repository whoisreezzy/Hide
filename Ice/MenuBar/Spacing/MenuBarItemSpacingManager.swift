//
//  MenuBarItemSpacingManager.swift
//  Ice
//

import Cocoa
import Combine
import OSLog

/// Manager for menu bar item spacing.
@MainActor
final class MenuBarItemSpacingManager {
    /// UserDefaults keys.
    private enum Key: String {
        case spacing = "NSStatusItemSpacing"
        case padding = "NSStatusItemSelectionPadding"

        /// The default value for the key.
        var defaultValue: Int {
            switch self {
            case .spacing: 16
            case .padding: 16
            }
        }
    }

    /// An error that groups multiple failed app relaunches.
    private struct GroupedRelaunchError: LocalizedError {
        let failedApps: [String]

        var errorDescription: String? {
            String(localized: "The following applications failed to quit and were not restarted:") + "\n" + failedApps.joined(separator: "\n")
        }

        var recoverySuggestion: String? {
            String(localized: "You may need to log out for the changes to take effect.")
        }
    }

    /// Logger for the menu bar item spacing manager.
    private let logger = Logger(category: "MenuBarItemSpacingManager")

    /// The offset to apply to the default spacing and padding.
    /// Does not take effect until ``applyOffset()`` is called.
    var offset = 0

    /// Runs a command with the given arguments.
    private func runCommand(_ command: String, with arguments: [String]) async throws {
        let process = Process()

        process.executableURL = URL(filePath: "/usr/bin/env")
        process.arguments = CollectionOfOne(command) + arguments

        let task = Task.detached {
            try process.run()
            process.waitUntilExit()
        }

        return try await task.value
    }

    /// Removes the value for the specified key.
    private func removeValue(forKey key: Key) async throws {
        try await runCommand("defaults", with: ["-currentHost", "delete", "-globalDomain", key.rawValue])
    }

    /// Sets the value for the specified key to the key's default value plus the given offset.
    private func setOffset(_ offset: Int, forKey key: Key) async throws {
        try await runCommand("defaults", with: ["-currentHost", "write", "-globalDomain", key.rawValue, "-int", String(key.defaultValue + offset)])
    }

    /// Waits up to the given duration for the app to terminate.
    private func waitForTermination(of app: NSRunningApplication, timeout: Duration) async -> Bool {
        let deadline = ContinuousClock.now + timeout
        while !app.isTerminated, ContinuousClock.now < deadline {
            try? await Task.sleep(for: .milliseconds(50))
        }
        return app.isTerminated
    }

    /// Returns a Boolean value that indicates whether the given app is
    /// a background agent that belongs to the system.
    private func isSystemAgent(_ app: NSRunningApplication) -> Bool {
        app.bundleIdentifier?.hasPrefix("com.apple.") == true && app.activationPolicy != .regular
    }

    /// Returns a Boolean value that indicates whether the given app has
    /// a window on screen, not counting its menu bar items.
    private func hasOpenWindow(_ app: NSRunningApplication) -> Bool {
        WindowInfo.createWindows(option: .onScreen).contains { window in
            window.ownerPID == app.processIdentifier && window.layer < CGWindowLevelForKey(.statusWindow)
        }
    }

    /// Asynchronously signals the given app to quit.
    ///
    /// Background apps that ignore the signal are force terminated. Apps
    /// that appear in the Dock or have an open window may be asking the
    /// user to save their work, so they are left running.
    private func signalAppToQuit(_ app: NSRunningApplication) async {
        logger.debug("Signaling application \"\(app.logString, privacy: .public)\" to quit")
        app.terminate()

        let isSystemAgent = isSystemAgent(app)

        if await waitForTermination(of: app, timeout: .seconds(isSystemAgent ? 1 : 5)) {
            logger.debug("Application \"\(app.logString, privacy: .public)\" terminated successfully")
            return
        }

        guard isSystemAgent || (app.activationPolicy != .regular && !hasOpenWindow(app)) else {
            logger.warning("Application \"\(app.logString, privacy: .public)\" did not quit, so leaving it running")
            return
        }

        logger.debug("Force terminating application \"\(app.logString, privacy: .public)\"")
        app.forceTerminate()
        _ = await waitForTermination(of: app, timeout: .seconds(1))
    }

    /// Asynchronously launches the app at the given URL.
    private nonisolated func launchApp(at applicationURL: URL, bundleIdentifier: String) async throws {
        if let app = NSWorkspace.shared.runningApplications.first(where: { $0.bundleIdentifier == bundleIdentifier }) {
            logger.debug("Application \"\(app.logString, privacy: .public)\" is already open, so skipping launch")
            return
        }
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = false
        configuration.addsToRecentItems = false
        configuration.createsNewApplicationInstance = false
        configuration.promptsUserIfNeeded = false
        try await NSWorkspace.shared.openApplication(at: applicationURL, configuration: configuration)
    }

    /// Asynchronously relaunches the given app.
    private func relaunchApp(_ app: NSRunningApplication) async throws {
        struct RelaunchError: Error { }
        guard
            let url = app.bundleURL,
            let bundleIdentifier = app.bundleIdentifier
        else {
            throw RelaunchError()
        }
        let isSystemAgent = isSystemAgent(app)
        await signalAppToQuit(app)
        guard app.isTerminated else {
            throw RelaunchError()
        }
        do {
            try await launchApp(at: url, bundleIdentifier: bundleIdentifier)
        } catch where isSystemAgent {
            // The system relaunches its own agents, often before we do.
            logger.debug("System relaunches \"\(app.logString, privacy: .public)\": \(error, privacy: .public)")
        }
    }

    /// Applies the current ``offset``.
    ///
    /// - Note: Calling this restarts all apps with a menu bar item.
    func applyOffset() async throws {
        if offset == 0 {
            try await removeValue(forKey: .spacing)
            try await removeValue(forKey: .padding)
        } else {
            try await setOffset(offset, forKey: .spacing)
            try await setOffset(offset, forKey: .padding)
        }

        try? await Task.sleep(for: .milliseconds(100))

        let items = await MenuBarItem.getMenuBarItems(option: .activeSpace)
        let pids = Set(items.map { $0.sourcePID ?? $0.ownerPID })

        var failedApps = [String]()

        await withTaskGroup(of: Void.self) { group in
            for pid in pids {
                guard
                    let app = NSRunningApplication(processIdentifier: pid),
                    app.bundleIdentifier != "com.apple.controlcenter", // ControlCenter handles its own relaunch, so skip it.
                    app != .current
                else {
                    continue
                }
                group.addTask { @MainActor in
                    do {
                        try await self.relaunchApp(app)
                    } catch {
                        if let name = app.localizedName {
                            failedApps.append(name)
                        }
                    }
                }
            }
        }

        try? await Task.sleep(for: .milliseconds(100))

        if let app = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.controlcenter").first {
            await signalAppToQuit(app)
            if !app.isTerminated, let name = app.localizedName {
                failedApps.append(name)
            }
        }

        if !failedApps.isEmpty {
            throw GroupedRelaunchError(failedApps: failedApps)
        }
    }
}

private extension NSRunningApplication {
    /// A string to use for logging purposes.
    var logString: String {
        localizedName ?? bundleIdentifier ?? "<NIL>"
    }
}
