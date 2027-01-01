import HADashboardUIKit
import SwiftUI

/// A row of a settings list that leads to another page (`ha-config-navigation-list`'s item), drawn
/// the way the app's settings are: the page's icon, its name and what it is about, and a chevron.
/// It pushes the page when the host draws it (``EnvironmentValues/dashboardConfigDestination``), or
/// asks the host for it when it is an editor the host shows over the whole screen
/// (``SwiftUICore/EnvironmentValues/dashboardAutomationEditor``); otherwise a tap says the page has
/// no native version yet.
public struct DashboardConfigNavigationRow: View {
    @Environment(\.dashboardConfigDestination) private var destination
    @Environment(\.dashboardAutomationEditor) private var openEditor
    private let path: String
    private let title: String
    private let description: String?
    private let icon: MaterialDesignIcons?
    private let onUnavailable: () -> Void

    private enum Constants {
        static let iconSize: CGFloat = 24
    }

    /// - Parameters:
    ///   - path: the page's address on the server, which says where the row leads.
    ///   - onUnavailable: what a tap does when the host does not draw the page.
    public init(
        path: String,
        title: String,
        description: String? = nil,
        icon: MaterialDesignIcons? = nil,
        onUnavailable: @escaping () -> Void
    ) {
        self.path = path
        self.title = title
        self.description = description
        self.icon = icon
        self.onUnavailable = onUnavailable
    }

    public var body: some View {
        if let page = destination(path) {
            if let openEditor, let route = AutomationsRoute(address: path), route.isEditor {
                button { openEditor(route) }
            } else {
                NavigationLink {
                    page
                } label: {
                    label
                }
            }
        } else {
            button(action: onUnavailable)
        }
    }

    private func button(action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                label
                Spacer(minLength: 8)
                // Every row leads somewhere, as a link of the list does.
                Image(systemSymbol: .chevronRight)
                    .font(.footnote.weight(.semibold))
                    .haTextStyle(.tertiary)
            }
        }
        .haTextTint()
    }

    private var label: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .haTextStyle(.primary)
                if let description, !description.isEmpty {
                    Text(description)
                        .haFont(.footnote)
                        .haTextStyle(.secondary)
                }
            }
        } icon: {
            if let icon {
                MaterialDesignIconsImage(icon: icon, size: Constants.iconSize)
            }
        }
        .haThemedFont()
    }
}

#Preview {
    NavigationStack {
        List {
            DashboardConfigNavigationRow(
                path: "/config/logs",
                title: "Logs",
                description: "View and search logs to diagnose issues",
                icon: .textBoxOutlineIcon,
                onUnavailable: {}
            )
        }
    }
}
