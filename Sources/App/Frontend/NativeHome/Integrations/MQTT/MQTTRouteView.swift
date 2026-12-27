import HADashboardPanelsKit
import SwiftUI

/// The page of the MQTT panel at a route.
///
/// The map of what MQTT set up (`/config/mqtt/visualization`) is a graph with an explorer in the
/// frontend and has no native version yet: its address says so.
struct MQTTRouteView<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var strings
    private let route: MQTTRoute
    @ObservedObject private var host: Host

    init(route: MQTTRoute, host: Host) {
        self.route = route
        self.host = host
    }

    var body: some View {
        switch route {
        case .dashboard:
            MQTTConfigPage(host: host)
        case .visualization:
            HAEmptyStateView(icon: .vectorPolylineIcon, heading: strings.mqtt.showMap) {}
                .navigationTitle(strings.mqtt.showMap)
                .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        MQTTRouteView(route: .dashboard, host: host)
    }
    .integrationsDestination(host: host)
    .environmentObject(host.context)
}
