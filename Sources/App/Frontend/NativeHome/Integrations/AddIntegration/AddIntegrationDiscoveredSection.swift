import HADashboardPanelsKit
import Shared
import SwiftUI

/// Discovered devices in "Add integration": picking one goes on with the flow that found it. Those
/// of an integration with several share a row when they are grouped (`ha-domain-integrations`).
struct AddIntegrationDiscoveredSection: View {
    @ObservedObject var model: AddIntegrationModel
    let rows: [DiscoveredDeviceRow]
    var isGrouped = false
    /// What the page asks, above the section's title.
    var heading: String?
    @Binding var destination: AddIntegrationDestination?

    /// The devices by integration, in the order of the first of each. One group is not a group.
    static func groups(of rows: [DiscoveredDeviceRow]) -> [[DiscoveredDeviceRow]] {
        var groups: [[DiscoveredDeviceRow]] = []
        for row in rows {
            if let known = groups.firstIndex(where: { $0[0].flow.handler == row.flow.handler }) {
                groups[known].append(row)
            } else {
                groups.append([row])
            }
        }
        return groups.count == 1 ? rows.map { [$0] } : groups
    }

    var body: some View {
        Section {
            ForEach(isGrouped ? Self.groups(of: rows) : rows.map { [$0] }, id: \.[0].id) { group in
                Button {
                    destination = group.count > 1
                        ? .discoveredGroup(domain: group[0].flow.handler)
                        : .flow(.resume(
                            type: .configFlow,
                            flowId: group[0].flow.flowId,
                            handler: group[0].flow.handler
                        ))
                } label: {
                    AddIntegrationRow(
                        domain: group[0].flow.handler,
                        title: group.count > 1 ? model.integrationName(of: group[0]) : group[0].title,
                        details: [
                            group.count > 1
                                ? FrontendStrings.format(
                                    FrontendStrings.uiPanelConfigIntegrationsDiscoveredDevices,
                                    ["count": group.count]
                                )
                                : model.integrationName(of: group[0]),
                        ],
                        accessory: group.count > 1 ? .page : .add
                    )
                    .contentShape(Rectangle())
                }
                .haTextStyle(.primary)
            }
        } header: {
            AddIntegrationHeader(heading: heading, title: FrontendStrings.uiPanelConfigIntegrationsDiscovered)
        }
    }
}

#Preview {
    List {
        AddIntegrationDiscoveredSection(
            model: AddIntegrationModel(host: DashboardIntegrationsPreviewFixtures.host()),
            rows: DiscoveredDevicesPage(
                flows: DashboardPanelsPreviewFixtures.discoveredFlows,
                translations: [:],
                integrationName: { $0 }
            ).rows,
            destination: .constant(nil)
        )
    }
}
