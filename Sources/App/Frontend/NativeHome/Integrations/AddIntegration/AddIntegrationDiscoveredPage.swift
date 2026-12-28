import HADashboardPanelsKit
import Shared
import SwiftUI

/// The devices the integrations discovered, in "Add integration": all of them by integration, or
/// those of one.
struct AddIntegrationDiscoveredPage<Host: DashboardIntegrationsHost>: View {
    @ObservedObject var host: Host
    @ObservedObject var model: AddIntegrationModel
    /// The integration whose devices are listed; `nil` for every one.
    var domain: String?
    let onFinish: (DataEntryFlowStep?) -> Void
    @State private var destination: AddIntegrationDestination?

    var body: some View {
        let rows = model.discovered.filter { domain == nil || $0.flow.handler == domain }
        HAInsetList {
            if rows.isEmpty {
                Text(FrontendStrings.uiPanelConfigIntegrationsNoneFound)
                    .haTextStyle(.secondary)
            } else {
                AddIntegrationDiscoveredSection(
                    model: model,
                    rows: rows,
                    isGrouped: domain == nil,
                    destination: $destination
                )
            }
        }
        .navigationTitle(
            domain == nil
                ? FrontendStrings.uiPanelConfigIntegrationsDiscovered
                : rows.first.map(model.integrationName) ?? FrontendStrings.uiPanelConfigIntegrationsDiscovered
        )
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
        AddIntegrationDiscoveredPage(host: host, model: AddIntegrationModel(host: host), onFinish: { _ in })
    }
    .environmentObject(host.context)
}
