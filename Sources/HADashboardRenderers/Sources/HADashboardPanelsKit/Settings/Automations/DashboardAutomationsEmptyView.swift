import HADashboardUIKit
import SwiftUI

/// What the list of automations, scenes or scripts shows while there is none (the pickers' `empty`
/// slot): what they are good for, and the way to their documentation.
struct DashboardAutomationsEmptyView: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @EnvironmentObject private var context: DashboardContext
    let kind: ConfigAutomationKind
    /// The server's version, for the documentation of it; `nil` while it is not known.
    let version: String?

    private var strings: DashboardConfigStrings {
        panelStrings.config
    }

    var body: some View {
        HAEmptyStateView(icon: icon, heading: heading, description: text) {
            Button {
                context.perform(.openURL(DocumentationAddress.url(version: version, path: documentation)))
            } label: {
                HStack(spacing: DesignSystem.Spaces.one) {
                    Text(strings.learnMore)
                    MaterialDesignIconsImage(icon: .openInNewIcon, size: 16)
                }
            }
            .buttonStyle(.textButton)
        }
    }

    private var icon: MaterialDesignIcons {
        switch kind {
        case .automation: .robotHappyIcon
        case .scene: .paletteIcon
        case .script: .scriptTextIcon
        }
    }

    private var heading: String {
        switch kind {
        case .automation: strings.automationsEmptyTitle
        case .scene: strings.scenesEmptyTitle
        case .script: strings.scriptsEmptyTitle
        }
    }

    private var text: String {
        switch kind {
        case .automation:
            // The frontend's stand-in for a user without a name.
            strings.automationsEmptyText + "\n\n" + strings.automationsEmptyExample(context.hass.user?.name ?? "Alice")
        case .scene: strings.scenesEmptyText
        case .script: strings.scriptsEmptyText
        }
    }

    private var documentation: String {
        switch kind {
        case .automation: "/docs/automation/editor/"
        case .scene: "/docs/scene/editor/"
        case .script: "/docs/script/editor/"
        }
    }
}

#Preview {
    DashboardAutomationsEmptyView(kind: .scene, version: nil)
        .environmentObject(DashboardConfigPreviewFixtures.context)
}
