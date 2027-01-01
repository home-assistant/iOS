import HADashboardUIKit
import SwiftUI

/// The users page of Home Assistant's settings (`ha-config-users`), for administrators, drawn the
/// way the app's settings are: each user with their username and group, and whether they own the
/// server, sign in only at home, are disabled or were made by the system. Adding and changing
/// users is the user dialog's work, which has no native version.
public struct DashboardUsersPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject private var host: Host

    public init(host: Host) {
        self.host = host
    }

    public var body: some View {
        DashboardConfigListPage(
            host: host,
            title: strings.config.usersTitle,
            request: .users,
            read: ConfigUser.list(from:)
        ) { users in
            Section {
                ForEach(users) { user in
                    DashboardConfigRow(
                        title: user.name,
                        lines: [
                            [user.username, user.groups.first.map(strings.config.userGroup)].compactMap { $0 }
                                .joined(separator: DashboardEntityPresenter.separator),
                            badges(of: user),
                        ].filter { !$0.isEmpty },
                        isDimmed: !user.isActive
                    ) {
                        DashboardConfigIcon(icon: user.isSystemGenerated ? .robotIcon : .accountIcon)
                    }
                }
            }
        }
    }

    /// "Owner · Local user": what the frontend's chips say of the user.
    private func badges(of user: ConfigUser) -> String {
        [
            user.isOwner ? strings.config.usersOwner : nil,
            user.isSystemGenerated ? strings.config.usersSystem : nil,
            user.isLocalOnly ? strings.config.usersLocal : nil,
            user.isActive ? nil : strings.config.usersNotActive,
        ]
        .compactMap { $0 }
        .joined(separator: DashboardEntityPresenter.separator)
    }
}

#Preview {
    NavigationStack {
        DashboardUsersPage(host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context))
    }
}
