import HADashboardPanelsKit
import Shared
import SwiftUI

/// What uses a serial port: an integration's entry or an app, with its icon, leading to where it
/// is configured.
struct SerialConsumerRow<Host: DashboardIntegrationsHost>: View {
    @ObservedObject var host: Host
    let consumer: SerialPortConsumer

    private var name: String {
        let name = consumer.name(integrationName: host.context.presenter.integrationName)
        return consumer.isActive
            ? name
            : FrontendStrings.format(FrontendStrings.uiPanelConfigSerialConsumerNotRunning, ["name": name])
    }

    var body: some View {
        if let address = consumer.address(components: host.context.hass.components) {
            IntegrationBrandLinkRow(
                path: address,
                title: name,
                onUnavailable: { host.presentUnavailable(name) },
                icon: { icon }
            )
        } else {
            HStack(spacing: .zero) {
                icon
                    .frame(width: 40, alignment: .leading)
                Text(name)
                    .haTextStyle(.primary)
            }
            .haThemedFont()
            .accessibilityElement(children: .combine)
        }
    }

    @ViewBuilder
    private var icon: some View {
        if consumer.kind == .configEntry, let domain = consumer.domain {
            DashboardIntegrationIcon(domain: domain, size: 24)
        } else {
            SerialAppIcon(host: host, slug: consumer.kind == .app ? consumer.slug : nil)
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        HAInsetList {
            SerialConsumerRow(
                host: host,
                consumer: SerialPortConsumer(kind: .configEntry, title: "SkyConnect", domain: "zha", configEntryId: "1")
            )
            SerialConsumerRow(
                host: host,
                consumer: SerialPortConsumer(kind: .app, isActive: false, slug: "core_zwave_js")
            )
            SerialConsumerRow(host: host, consumer: SerialPortConsumer(kind: .unknown, title: "Something else"))
        }
    }
}
