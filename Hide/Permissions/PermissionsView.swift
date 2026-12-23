//
//  PermissionsView.swift
//  Hide
//

import SwiftUI

struct PermissionsView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var manager: AppPermissions

    private var continueButtonText: LocalizedStringKey {
        if case .hasRequired = manager.permissionsState {
            "Continue in Limited Mode"
        } else {
            "Continue"
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HideForm {
                explanation
                HideFormGroup {
                    ForEach(manager.allPermissions) { permission in
                        permissionRow(permission)
                    }
                }
            }
            footer
        }
        .frame(width: 320)
        .fixedSize()
    }

    @ViewBuilder
    private var explanation: some View {
        HStack(spacing: 10) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 40, height: 40)
                .accessibilityHidden(true)
            Text("Hide needs access to manage the menu bar. No personal information is collected.")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var footer: some View {
        HStack {
            Button("Quit") {
                NSApp.terminate(nil)
            }
            Spacer()
            Button(continueButtonText) {
                appState.dismissWindow(.permissions)
                appState.performSetup(hasPermissions: true)

                Task {
                    appState.activate(withPolicy: .regular)
                    appState.openWindow(.settings)
                }
            }
            .keyboardShortcut(.defaultAction)
            .disabled(manager.permissionsState == .missing)
        }
        .padding(.horizontal, 12)
        .frame(height: 44)
        .background(.quinary)
        .overlay(alignment: .top) {
            Divider()
        }
    }

    @ViewBuilder
    private func permissionRow(_ permission: Permission) -> some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(permission.title)
                Text(permission.detail)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if permission.hasPermission {
                Image(systemName: "checkmark.circle")
                    .foregroundStyle(.green)
                    .accessibilityLabel("Permission Granted")
            } else {
                Button("Allow") {
                    permission.performRequest()
                    Task {
                        await permission.waitForPermission()
                        appState.activate(withPolicy: .regular)
                        appState.openWindow(.permissions)
                    }
                }
                .fixedSize()
            }
        }
        .padding(.vertical, 8)
    }
}
