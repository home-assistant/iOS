import HADashboardPanelsKit
import SwiftUI

/// The infrared panel's first page (`infrared-config-dashboard`): whether the infrared devices
/// are all online, some, or none, how many are, and the way to their list.
struct InfraredDashboardPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @ObservedObject private var host: Host

    init(host: Host) {
        self.host = host
    }

    private var strings: DashboardInfraredStrings {
        integrationsStrings.infrared
    }

    var body: some View {
        let devices = InfraredDevice.devices(in: host.context)
        let online = devices.filter(\.isOnline).count
        let status = InfraredDevice.status(of: devices)
        IntegrationPageScroll {
            HAGroupedList {
                IntegrationStatusRow(
                    level: status == .online ? .online : (status == .warning ? .warning : .offline),
                    status: status == .online
                        ? strings.statusOnline
                        : (status == .warning ? strings.statusWarning : strings.statusOffline),
                    detail: strings.devicesOnlineSummary(String(online), String(devices.count))
                )
            }
            HAGroupedList(header: strings.myDevices) {
                IntegrationLinkRow(
                    path: InfraredRoute.devices.address,
                    headline: strings.devicesCount(devices.count),
                    icon: .devicesIcon,
                    onUnavailable: { host.presentUnavailable(strings.devicesNavigation) }
                )
            }
        }
        .navigationTitle(strings.title)
        .navigationBarTitleDisplayMode(.large)
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        InfraredDashboardPage(host: host)
    }
    .integrationsDestination(host: host)
    .environmentObject(host.context)
}
