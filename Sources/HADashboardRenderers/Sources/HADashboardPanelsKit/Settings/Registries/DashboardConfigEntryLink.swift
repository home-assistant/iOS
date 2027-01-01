import HADashboardUIKit
import SwiftUI

/// An integration's entry as a device's page lists it: the integration's icon and name, and the
/// entry's title. It pushes the integration's page.
struct DashboardConfigEntryLink<Host: DashboardPanelsHost>: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var host: Host
    let entry: ConfigEntry

    var body: some View {
        NavigationLink {
            RegistriesDestinationOr(address: RegistriesRoute.integration(domain: entry.domain).address) {
                DashboardIntegrationPage(host: host, domain: entry.domain)
            }
            .modifier(host.surroundings())
        } label: {
            row
        }
    }

    private var row: some View {
        DashboardConfigRow(
            title: context.presenter.integrationName(entry.domain),
            lines: [entry.title],
            isDimmed: entry.isDisabled
        ) {
            DashboardIntegrationIcon(domain: entry.domain)
        }
    }
}

#Preview {
    List {
        DashboardConfigEntryLink(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            entry: ConfigEntry(entryId: "hue", domain: "hue", title: "Hue Bridge")
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
