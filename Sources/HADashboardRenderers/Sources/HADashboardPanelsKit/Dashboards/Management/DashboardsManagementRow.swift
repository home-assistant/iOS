import HADashboardUIKit
import SwiftUI

/// A dashboard of the settings' list: its icon, title and address, whether it is the default,
/// written in YAML, for administrators only and in the sidebar; a tap opens it, and the menu at
/// its end holds what can be done with it.
struct DashboardsManagementRow: View {
    @Environment(\.dashboardsStrings) private var allStrings
    let dashboard: ManagedDashboard
    let title: String
    let actions: [ManagedDashboardAction]
    let onOpen: () -> Void
    let onAction: (ManagedDashboardAction) -> Void

    private var strings: DashboardsManagementStrings {
        allStrings.management
    }

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            Button(action: onOpen) {
                Label {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .haTextStyle(.primary)
                        Text(details)
                            .haFont(.footnote)
                            .haTextStyle(.secondary)
                    }
                } icon: {
                    MaterialDesignIconsImage(
                        icon: MaterialDesignIcons(
                            serversideValueNamed: dashboard.icon ?? "mdi:view-dashboard",
                            fallback: .viewDashboardIcon
                        ),
                        size: 24
                    )
                    .haTextStyle(.secondary)
                }
            }
            .buttonStyle(.plain)
            Spacer(minLength: DesignSystem.Spaces.one)
            if !actions.isEmpty {
                Menu {
                    ForEach(actions, id: \.self) { action in
                        Button(role: action == .delete ? .destructive : nil) {
                            onAction(action)
                        } label: {
                            Text(name(of: action))
                        }
                        .disabled(action == .setAsDefault && dashboard.isDefault)
                    }
                } label: {
                    Image(systemSymbol: .ellipsis)
                        .frame(minWidth: 44, minHeight: 32)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(allStrings.common.menu)
            }
        }
        .haThemedFont()
    }

    /// "/lovelace-rooms · Default · YAML file · Admin-only · In sidebar"
    private var details: String {
        var parts = ["/\(dashboard.urlPath)"]
        if dashboard.isDefault {
            parts.append(strings.defaultBadge)
        }
        if dashboard.mode == .yaml {
            parts.append(strings.yaml)
        }
        if dashboard.requiresAdmin {
            parts.append(strings.adminOnly)
        }
        if dashboard.showsInSidebar {
            parts.append(strings.inSidebar)
        }
        return parts.joined(separator: " · ")
    }

    private func name(of action: ManagedDashboardAction) -> String {
        switch action {
        case .setAsDefault: strings.setAsDefault
        case .editPanel, .edit: strings.edit
        case .duplicate: strings.duplicate
        case .delete: strings.delete
        }
    }
}

#Preview {
    List {
        DashboardsManagementRow(
            dashboard: ManagedDashboard(urlPath: "lovelace-rooms", title: "Rooms", isDefault: true),
            title: "Rooms",
            actions: [.setAsDefault, .edit, .duplicate, .delete],
            onOpen: {},
            onAction: { _ in }
        )
    }
}
