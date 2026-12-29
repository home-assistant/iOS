import HADashboardPanelsKit
import Shared
import SwiftUI

/// The page of a brand or an integration in "Add integration" (`ha-domain-integrations`): its
/// discovered devices, the devices added through a protocol, a brand's integrations, and the
/// integration's own set-up.
struct AddIntegrationBrandPage<Host: DashboardIntegrationsHost>: View {
    @ObservedObject var host: Host
    @ObservedObject var model: AddIntegrationModel
    let integration: IntegrationDescription
    let onFinish: (DataEntryFlowStep?) -> Void
    @State private var destination: AddIntegrationDestination?

    /// What the frontend's dialog has as its title here (`_getBrandHeading`).
    static func heading(of integration: IntegrationDescription, hasDiscovered: Bool) -> String {
        if !integration.iotStandards.isEmpty, integration.integrations.isEmpty, !hasDiscovered {
            return FrontendStrings.uiPanelConfigIntegrationsWhatDeviceType
        }
        if integration.iotStandards.isEmpty, integration.integrations.isEmpty, hasDiscovered {
            return FrontendStrings.uiPanelConfigIntegrationsConfirmAddDiscovered
        }
        return FrontendStrings.uiPanelConfigIntegrationsWhatToAdd
    }

    var body: some View {
        let discovered = model.discovered(for: integration)
        let heading = Self.heading(of: integration, hasDiscovered: !discovered.isEmpty)
        HAInsetList {
            if !discovered.isEmpty {
                AddIntegrationDiscoveredSection(
                    model: model,
                    rows: discovered,
                    heading: heading,
                    destination: $destination
                )
            }
            Section {
                ForEach(integration.pageRows) { row in
                    switch row {
                    case let .addDevice(added):
                        AddIntegrationPickButton(model: model, destination: $destination) {
                            await model.addDevice(added, brand: integration.name)
                        } label: {
                            AddIntegrationRow(domain: added.rawValue, title: added.addDeviceTitle, accessory: .page)
                        }
                    case let .integration(child):
                        AddIntegrationPickButton(model: model, destination: $destination) {
                            model.pickRow(child)
                        } label: {
                            AddIntegrationRow(child, leadsToPage: !child.iotStandards.isEmpty)
                        }
                    case let .setUp(itself):
                        AddIntegrationPickButton(model: model, destination: $destination) {
                            .open(.flow(.config(handler: itself.domain)))
                        } label: {
                            if discovered.isEmpty {
                                AddIntegrationRow(itself, leadsToPage: false)
                            } else {
                                AddIntegrationRow(
                                    domain: itself.domain,
                                    title: FrontendStrings.format(
                                        FrontendStrings.uiPanelConfigIntegrationsNewFlow,
                                        ["integration": itself.name]
                                    ),
                                    accessory: .add
                                )
                            }
                        }
                    }
                }
            } header: {
                if discovered.isEmpty {
                    AddIntegrationHeader(heading: heading)
                } else if !integration.integrations.isEmpty {
                    Text(FrontendStrings.uiPanelConfigIntegrationsAvailableIntegrations)
                }
            }
        }
        .navigationTitle(integration.name)
        .navigationBarTitleDisplayMode(.inline)
        .addIntegrationDestination($destination, host: host, model: model, onFinish: onFinish)
        // Again whenever a device is discovered or set up.
        .task(id: host.discoveredFlowIds) {
            await model.loadDiscovered()
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        AddIntegrationBrandPage(
            host: host,
            model: AddIntegrationModel(host: host),
            integration: IntegrationDescription(
                domain: "ikea",
                name: "IKEA",
                integrations: [IntegrationDescription(domain: "tradfri", name: "IKEA TRÅDFRI", hasConfigFlow: true)],
                iotStandards: ["zigbee", "matter"]
            ),
            onFinish: { _ in }
        )
    }
    .environmentObject(host.context)
}
