//
//  HideForm.swift
//  Hide
//

import SwiftUI

/// A compact stack of settings.
struct HideForm<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            content
        }
        .padding([.horizontal, .bottom], 12)
        .padding(.top, 2)
        .frame(maxWidth: .infinity)
        .labeledContentStyle(HideFormLabeledContentStyle())
        .toggleStyle(HideFormToggleStyle())
        .focusSection()
        .accessibilityElement(children: .contain)
    }
}

/// A bordered group of rows in an ``HideForm``.
struct HideFormGroup<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        HideGroupBox(padding: EdgeInsets(top: 0, leading: 10, bottom: 0, trailing: 10)) {
            HideSection(spacing: 0, options: .hasDividers) {
                content
            }
        }
    }
}

private struct HideFormLabeledContentStyle: LabeledContentStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) {
            configuration.label
                .frame(maxWidth: .infinity, alignment: .leading)
            configuration.content
                .layoutPriority(1)
        }
        .lineLimit(1)
        .frame(height: 35)
    }
}

private struct HideFormToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        LabeledContent {
            Toggle(configuration)
                .toggleStyle(.switch)
                .controlSize(.mini)
                .labelsHidden()
        } label: {
            configuration.label
        }
    }
}
