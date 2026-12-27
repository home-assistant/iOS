import HADashboardPanelsKit
import SwiftUI

/// The connectivity page of Home Assistant's settings (`ha-config-connectivity`), drawn the way
/// the system's list is: a row for each protocol the server has (`configSections.connectivity`
/// through `filterNavigationPages`), with what the frontend says under each. Bluetooth is listed
/// only when it has config entries, which is asked for once.
struct DashboardConnectivityPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var strings
    @ObservedObject private var host: Host
    @State private var hasBluetoothConfigEntries = false

    /// The size of a row's icon, as the system's list draws them.
    private var iconSize: CGFloat { 24 }

    init(host: Host) {
        self.host = host
    }

    private var pages: [ConnectivityPage] {
        let hass = host.context.hass
        return ConnectivityPage.listed(
            components: hass.components,
            entityIds: hass.entities.keys,
            isAdmin: hass.user?.isAdmin == true,
            hasBluetoothConfigEntries: hasBluetoothConfigEntries
        )
    }

    var body: some View {
        HAInsetList {
            Section {
                ForEach(pages, id: \.self) { page in
                    row(page)
                }
            }
        }
        .navigationTitle(strings.connectivityTitle)
        .navigationBarTitleDisplayMode(.large)
        .task {
            guard host.context.hass.components.contains("bluetooth") else {
                return
            }
            if case let .success(entries) = await host.integrations(.common(.configEntries(domain: "bluetooth"))) {
                hasBluetoothConfigEntries = entries.arrayValue?.isEmpty == false
            }
        }
    }

    @ViewBuilder
    private func row(_ page: ConnectivityPage) -> some View {
        let title = strings.pageTitle(page)
        if page.icon != nil {
            DashboardConfigNavigationRow(
                path: page.path,
                title: title,
                description: strings.pageDescription(page),
                icon: page.icon,
                onUnavailable: { host.presentUnavailable(title) }
            )
        } else {
            // The protocol's own mark, where the frontend draws one: the integration's brand icon
            // in the icon's place.
            HStack(spacing: .zero) {
                DashboardIntegrationIcon(domain: page.brandDomain, size: iconSize)
                    .frame(width: 40, alignment: .leading)
                DashboardConfigNavigationRow(
                    path: page.path,
                    title: title,
                    description: strings.pageDescription(page),
                    onUnavailable: { host.presentUnavailable(title) }
                )
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardConnectivityPage(host: DashboardPanelsPreviewHost(
            context: DashboardIntegrationsPreviewFixtures
                .context
        ))
    }
}
