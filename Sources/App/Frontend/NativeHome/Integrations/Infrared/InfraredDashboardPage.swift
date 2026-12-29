import HADashboardPanelsKit
import Shared
import SwiftUI

/// The infrared panel's first page (`infrared-config-dashboard`): whether the infrared devices
/// are all online, some, or none, how many are, and the way to their list.
struct InfraredDashboardPage<Host: DashboardIntegrationsHost>: View {
    @ObservedObject private var host: Host

    init(host: Host) {
        self.host = host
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
                        ? FrontendStrings.uiPanelConfigInfraredStatusOnline
                        :
                        (
                            status == .warning ? FrontendStrings.uiPanelConfigInfraredStatusWarning : FrontendStrings
                                .uiPanelConfigInfraredStatusOffline
                        ),
                    detail: FrontendStrings.format(
                        FrontendStrings.uiPanelConfigInfraredDevicesOnlineSummary,
                        ["online": String(online), "total": String(devices.count)]
                    )
                )
            }
            HAGroupedList(header: FrontendStrings.uiPanelConfigInfraredMyDevices) {
                IntegrationLinkRow(
                    path: InfraredRoute.devices.address,
                    headline: FrontendStrings.format(
                        FrontendStrings.uiPanelConfigInfraredDevicesCount,
                        ["count": devices.count]
                    ),
                    icon: .devicesIcon,
                    onUnavailable: { host.presentUnavailable(FrontendStrings.uiPanelConfigInfraredDevicesNavigation) }
                )
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigInfraredTitle)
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
