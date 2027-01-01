import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// The editors around the home dashboard in the states the snapshot tests draw them, on the
/// fixture host.
enum HomeEditingSnapshotPage: String, CaseIterable {
    /// The home's editor with favourites, a hidden summary and a link.
    case editHome = "edit-home"
    /// The home's editor on a server where nothing was saved yet.
    case editHomeEmpty = "edit-home-empty"
    /// A link's editor.
    case editShortcut = "edit-shortcut"
    /// The security summary's editor with a favourite and two alerts.
    case editSecurity = "edit-security"
    /// The security summary's editor on a server where nothing was saved yet.
    case editSecurityEmpty = "edit-security-empty"
    /// The notice about the new overview.
    case newOverview = "new-overview"
    /// The banner that opens the notice.
    case newOverviewBanner = "new-overview-banner"

    /// Taller than a phone where an editor is long, so the whole of it is drawn.
    @MainActor var size: CGSize {
        switch self {
        case .editHome, .editHomeEmpty: CGSize(width: 402, height: 1300)
        case .newOverviewBanner: CGSize(width: 402, height: 200)
        default: PanelSnapshotRenderer.phone
        }
    }

    @MainActor @ViewBuilder
    func view() -> some View {
        let host = DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context)
        switch self {
        case .editHome:
            DashboardEditHomeSheet(host: host)
        case .editHomeEmpty:
            DashboardEditHomeSheet(host: Self.emptied(host))
        case .editShortcut:
            DashboardEditShortcutSheet(
                shortcut: HomeCustomShortcut(path: "/map", label: "Where is everyone", color: "teal"),
                targets: [HomeNavigationTarget(path: "/map", label: "Map", icon: "mdi:map")],
                page: { _ in NavigationPageInfo(label: "Map", icon: "mdi:map") },
                onSave: { _ in }
            )
            .environmentObject(host.context)
        case .editSecurity:
            DashboardEditSecuritySheet(host: host)
        case .editSecurityEmpty:
            DashboardEditSecuritySheet(host: Self.emptied(host))
        case .newOverview:
            DashboardNewOverviewSheet()
        case .newOverviewBanner:
            DashboardNewOverviewBanner(host: host)
                .frame(maxHeight: .infinity, alignment: .top)
        }
    }

    @MainActor
    private static func emptied(_ host: DashboardPanelsPreviewHost) -> DashboardPanelsPreviewHost {
        host.homeEditingServer.systemData = [:]
        return host
    }
}
