//
//  GeneralSettingsPane.swift
//  Hide
//

import LaunchAtLogin
import SwiftUI

struct GeneralSettingsPane: View {
    @EnvironmentObject var appState: AppState
    @ObservedObject var settings: GeneralSettings
    @ObservedObject var advancedSettings: AdvancedSettings
    @State private var isImportingCustomHideIcon = false
    @State private var isPresentingError = false
    @State private var presentedError: LocalizedErrorWrapper?

    /// The location of the Hide Bar, or `nil` if the Hide Bar is off.
    private var hideBarLocation: Binding<HideBarLocation?> {
        Binding {
            settings.useHideBar ? settings.hideBarLocation : nil
        } set: { location in
            settings.useHideBar = location != nil
            if let location {
                settings.hideBarLocation = location
            }
        }
    }

    /// The rehide strategy, or `nil` if items are not automatically rehidden.
    private var rehideStrategy: Binding<RehideStrategy?> {
        Binding {
            settings.autoRehide ? settings.rehideStrategy : nil
        } set: { strategy in
            settings.autoRehide = strategy != nil
            if let strategy {
                settings.rehideStrategy = strategy
            }
        }
    }

    var body: some View {
        HideForm {
            missingPermissions
            HideFormGroup {
                LaunchAtLogin.Toggle { Text("Launch at login") }
                hideIconPicker
                if case .custom = settings.hideIcon.name {
                    customHideIconIsTemplate
                }
                hideBarPicker
                if !settings.useHideBar {
                    sectionDividerStyle
                }
                rehideStrategyPicker
                if settings.autoRehide, case .timed = settings.rehideStrategy {
                    SecondsPicker("After", selection: $settings.rehideInterval, options: [3, 5, 10, 15, 20, 30])
                }
            }
            HideFormGroup {
                SecondsPicker("Return icon after", selection: $advancedSettings.tempShowInterval, options: [1, 3, 5, 10, 15, 30, 60])
                    .help("The amount of time to wait before hiding temporarily shown menu bar items.")
                Toggle("Always-hidden section", isOn: $advancedSettings.enableAlwaysHiddenSection)
                    .help("Option-click the Hide icon to show this section.")
                Toggle("Show everything when ⌘-dragging", isOn: $advancedSettings.showAllSectionsOnUserDrag)
                    .help("Show all sections when ⌘ Command + dragging menu bar items")
            }
        }
    }

    // MARK: Permissions

    @ViewBuilder
    private var missingPermissions: some View {
        ForEach(appState.permissions.allPermissions.filter { !$0.hasPermission }) { permission in
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.yellow)
                    .accessibilityLabel("No access")
                Text(permission.title)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button("Allow") {
                    permission.requestAndWait()
                }
                .fixedSize()
            }
            .font(.system(size: 12))
            .padding(.leading, 10)
            .padding([.vertical, .trailing], 6)
            .background(.yellow.opacity(0.14), in: .rect(cornerRadius: 7))
        }
    }

    // MARK: Hide Icon

    @ViewBuilder
    private var hideIconPicker: some View {
        let labelKey = LocalizedStringKey("Menu bar icon")

        HideMenu(labelKey) {
            Picker(labelKey, selection: $settings.hideIcon) {
                ForEach(ControlItemImageSet.userSelectableHideIcons) { imageSet in
                    Button {
                        settings.hideIcon = imageSet
                    } label: {
                        hideIconMenuItem(for: imageSet)
                    }
                    .tag(imageSet)
                }
                if let lastCustomHideIcon = settings.lastCustomHideIcon {
                    Button {
                        settings.hideIcon = lastCustomHideIcon
                    } label: {
                        hideIconMenuItem(for: lastCustomHideIcon)
                    }
                    .tag(lastCustomHideIcon)
                }
            }
            .pickerStyle(.inline)
            .labelsHidden()

            Divider()

            Button("Choose image…") {
                isImportingCustomHideIcon = true
            }
        } title: {
            hideIconMenuItem(for: settings.hideIcon)
        }
        .help("Click to show hidden menu bar items. Right-click to access Hide's settings.")
        .fileImporter(
            isPresented: $isImportingCustomHideIcon,
            allowedContentTypes: [.image]
        ) { result in
            do {
                let url = try result.get()
                if url.startAccessingSecurityScopedResource() {
                    defer { url.stopAccessingSecurityScopedResource() }
                    let data = try Data(contentsOf: url)
                    settings.hideIcon = ControlItemImageSet(name: .custom, image: .data(data))
                }
            } catch {
                presentedError = LocalizedErrorWrapper(error)
                isPresentingError = true
            }
        }
        .alert(isPresented: $isPresentingError, error: presentedError) {
            Button("OK") {
                presentedError = nil
                isPresentingError = false
            }
        }
    }

    @ViewBuilder
    private func hideIconMenuItem(for imageSet: ControlItemImageSet) -> some View {
        Label {
            Text(LocalizedStringKey(imageSet.name.rawValue))
        } icon: {
            if let nsImage = imageSet.hidden.nsImage(for: appState) {
                switch imageSet.name {
                case .custom:
                    Image(size: CGSize(width: 18, height: 18)) { context in
                        context.draw(Image(nsImage: nsImage), in: context.clipBoundingRect)
                    }
                default:
                    Image(nsImage: nsImage)
                }
            }
        }
    }

    @ViewBuilder
    private var customHideIconIsTemplate: some View {
        Toggle("Custom icon uses dynamic appearance", isOn: $settings.customHideIconIsTemplate)
            .help(
                """
                Display the icon as a monochrome image that dynamically adjusts to match \
                the menu bar's appearance. This setting removes all color from the icon, \
                but ensures consistent rendering with both light and dark backgrounds.
                """
            )
    }

    // MARK: Hide Bar

    @ViewBuilder
    private var hideBarPicker: some View {
        HidePicker("Hide Bar", selection: hideBarLocation) {
            ForEach([.hideIcon, .mousePointer, .dynamic] as [HideBarLocation]) { location in
                Text(location.localized).tag(location as HideBarLocation?)
            }
            Divider()
            Text("Off").tag(nil as HideBarLocation?)
        }
        .help("Show hidden menu bar items in a separate bar below the menu bar.")
    }

    @ViewBuilder
    private var sectionDividerStyle: some View {
        HidePicker("Menu bar divider", selection: $advancedSettings.sectionDividerStyle) {
            ForEach(SectionDividerStyle.allCases) { style in
                Text(style.localized).tag(style)
            }
        }
    }

    // MARK: Rehide

    @ViewBuilder
    private var rehideStrategyPicker: some View {
        HidePicker("Rehide", selection: rehideStrategy) {
            ForEach(RehideStrategy.allCases) { strategy in
                Text(strategy.localized).tag(strategy as RehideStrategy?)
            }
            Divider()
            Text("Manually").tag(nil as RehideStrategy?)
        }
    }
}

// MARK: - SecondsPicker

private struct SecondsPicker: View {
    @Binding var selection: TimeInterval

    let titleKey: LocalizedStringKey
    let options: [TimeInterval]

    init(_ titleKey: LocalizedStringKey, selection: Binding<TimeInterval>, options: [TimeInterval]) {
        self._selection = selection
        self.titleKey = titleKey
        self.options = options
    }

    var body: some View {
        HidePicker(titleKey, selection: $selection) {
            // Keep a value that was chosen before this list existed.
            ForEach(Set(options + [selection]).sorted(), id: \.self) { seconds in
                Text(seconds == 1 ? "\(seconds.formatted()) second" : "\(seconds.formatted()) seconds").tag(seconds)
            }
        }
    }
}
