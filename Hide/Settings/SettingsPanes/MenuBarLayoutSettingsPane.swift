//
//  MenuBarLayoutSettingsPane.swift
//  Hide
//

import SwiftUI

struct MenuBarLayoutSettingsPane: View {
    @EnvironmentObject var appState: AppState
    @ObservedObject var itemManager: MenuBarItemManager

    private var hasItems: Bool {
        !itemManager.itemCache.managedItems.isEmpty
    }

    var body: some View {
        HideForm {
            if !ScreenCapture.cachedCheckPermissions() {
                message("Menu bar layout requires screen recording permissions.")
            } else if appState.menuBarManager.isMenuBarHiddenBySystemUserDefaults {
                message("Hide cannot arrange menu bar items in automatically hidden menu bars.")
            } else {
                layoutBars
            }
            permissions
        }
    }

    @ViewBuilder
    private var layoutBars: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(MenuBarSection.Name.allCases, id: \.self) { section in
                layoutBar(for: section)
            }
        }
        .opacity(hasItems ? 1 : 0.75)
        .blur(radius: hasItems ? 0 : 5)
        .allowsHitTesting(hasItems)
        .overlay {
            if !hasItems {
                VStack {
                    Text("Loading menu bar items…")
                    ProgressView()
                        .controlSize(.small)
                }
            }
        }
    }

    @ViewBuilder
    private func message(_ key: LocalizedStringKey) -> some View {
        Text(key)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 100)
    }

    @ViewBuilder
    private func header(_ key: LocalizedStringKey) -> some View {
        Text(key)
            .font(.system(size: 11, weight: .medium))
            .foregroundStyle(.secondary)
            .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder
    private func layoutBar(for name: MenuBarSection.Name) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                header(name.localized)
                if case .visible = name {
                    Spacer()
                    Text("drag between sections")
                        .font(.system(size: 11))
                        .foregroundStyle(.tertiary)
                        .help("Items can also be arranged by ⌘ Command + dragging them in the menu bar.")
                }
            }

            if appState.menuBarManager.section(withName: name)?.isEnabled == true {
                LayoutBar(imageCache: appState.imageCache, section: name)
            } else {
                Text("Section is off")
                    .font(.system(size: 11))
                    .foregroundStyle(.tertiary)
                    .frame(maxWidth: .infinity)
                    .frame(height: LayoutBar.height)
                    .overlay {
                        RoundedRectangle(cornerRadius: 7)
                            .strokeBorder(.quaternary, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    }
            }
        }
    }

    @ViewBuilder
    private var permissions: some View {
        VStack(alignment: .leading, spacing: 5) {
            header("Access")
            HideFormGroup {
                ForEach(appState.permissions.allPermissions) { permission in
                    LabeledContent(permission.title) {
                        if permission.hasPermission {
                            Image(systemName: "checkmark.circle")
                                .foregroundStyle(.green)
                                .accessibilityLabel("Permission Granted")
                        } else {
                            Button("Allow") {
                                permission.requestAndWait()
                            }
                        }
                    }
                }
            }
        }
    }
}
