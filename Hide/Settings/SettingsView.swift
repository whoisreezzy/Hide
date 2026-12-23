//
//  SettingsView.swift
//  Hide
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @ObservedObject var navigationState: AppNavigationState
    @State private var isConfirmingQuit = false

    var body: some View {
        VStack(spacing: 0) {
            settingsPane
                // Both tabs have the same height, so the window doesn't jump.
                .frame(minHeight: 287, alignment: .top)
            bottomBar
        }
        .frame(width: 320)
        .fixedSize()
        .navigationTitle(navigationState.settingsNavigationIdentifier.localized)
    }

    @ViewBuilder
    private var settingsPane: some View {
        switch navigationState.settingsNavigationIdentifier {
        case .general:
            GeneralSettingsPane(settings: appState.settings.general, advancedSettings: appState.settings.advanced)
        case .menuBarLayout:
            MenuBarLayoutSettingsPane(itemManager: appState.itemManager)
        }
    }

    @ViewBuilder
    private var bottomBar: some View {
        HStack(spacing: 8) {
            ForEach(SettingsNavigationIdentifier.allCases) { identifier in
                let isSelected = navigationState.settingsNavigationIdentifier == identifier
                Button {
                    navigationState.settingsNavigationIdentifier = identifier
                } label: {
                    Label(identifier.localized, systemImage: identifier.systemImage)
                }
                .buttonStyle(BottomBarButtonStyle(isSelected: isSelected))
                .help(identifier.localized)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .frame(maxWidth: .infinity)
        .overlay(alignment: .leading) {
            Text(Constants.versionString)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .padding(.leading, 6)
        }
        .overlay(alignment: .trailing) {
            Button("Quit Hide", systemImage: "xmark") {
                isConfirmingQuit = true
            }
            .buttonStyle(BottomBarButtonStyle(isSelected: isConfirmingQuit))
            .help("Quit Hide")
            .popover(isPresented: $isConfirmingQuit, arrowEdge: .bottom) {
                quitConfirmation
            }
        }
        .padding(.horizontal, 8)
        .frame(height: 44)
        .background(.quinary)
        .overlay(alignment: .top) {
            Divider()
        }
    }

    @ViewBuilder
    private var quitConfirmation: some View {
        HStack(spacing: 2) {
            Text("Quit?")
                .padding(.trailing, 6)
            Button("Quit", systemImage: "checkmark") {
                NSApp.terminate(nil)
            }
            .keyboardShortcut(.defaultAction)
            .help("Quit Hide")
            Button("Cancel", systemImage: "xmark") {
                isConfirmingQuit = false
            }
            .keyboardShortcut(.cancelAction)
            .help("Cancel")
        }
        .buttonStyle(BottomBarButtonStyle(isSelected: false))
        .padding(.leading, 14)
        .padding([.vertical, .trailing], 6)
    }
}

private struct BottomBarButtonStyle: ButtonStyle {
    @State private var isHovering = false

    let isSelected: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .labelStyle(.iconOnly)
            .font(.system(size: 17))
            .foregroundStyle(isSelected ? .primary : .secondary)
            .frame(width: 40, height: 30)
            .background {
                RoundedRectangle(cornerRadius: 7)
                    .fill(.quaternary)
                    .opacity(isSelected || configuration.isPressed ? 1 : isHovering ? 0.5 : 0)
            }
            .contentShape(.rect)
            .onHover { hovering in
                isHovering = hovering
            }
    }
}
