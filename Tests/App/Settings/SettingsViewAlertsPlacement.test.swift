import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SnapshotTesting
import SwiftUI
import Testing
import UIKit

/// The top of the settings list while an alert that concerns the user is less than a week old:
/// Alerts sits above the servers.
@MainActor
@Suite(.sharedState)
struct SettingsViewAlertsPlacementTests {
    @Test func testSettingsWithAlertsOnTop() async {
        let previousServers = Current.servers
        let settings = PrivateSettingsStore()
        defer {
            Current.servers = previousServers
            settings.restore()
        }
        let servers = FakeServerManager()
        servers.add(identifier: .init(rawValue: "home"), serverInfo: with(ServerInfo.fake()) {
            $0.remoteName = "Home"
        })
        Current.servers = servers

        let recentAlerts = RecentServerAlertsObserver(
            fetch: { [ServerAlert.sample(id: "alert", day: 20)] },
            now: { ServerAlert.sample(id: "now", day: 20).date }
        )
        await recentAlerts.refresh()
        #expect(recentAlerts.hasRecentAlert)

        assertLightDarkSnapshots(
            of: SettingsView(recentAlerts: recentAlerts).injectingViewControllerProvider(),
            drawHierarchyInKeyWindow: true,
            layout: .fixed(width: 390, height: 520)
        )
    }
}
