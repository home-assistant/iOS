import HADashboardPanelsKit
import Shared
import SwiftUI

/// The page of something picked in "Add integration".
struct AddIntegrationDestinationView<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardConfigDestination) private var configDestination
    @ObservedObject var host: Host
    @ObservedObject var model: AddIntegrationModel
    let destination: AddIntegrationDestination
    /// Whether the page is pushed on a stack, whose back button then leaves it.
    var isPushed = true
    let onFinish: (DataEntryFlowStep?) -> Void

    var body: some View {
        switch destination {
        case let .flow(start):
            DashboardDataEntryFlowPage(host: host, start: start, isPushed: isPushed, onFinish: onFinish)
        case .matter:
            MatterAddDeviceSheet(host: host, isPushed: isPushed)
        case let .zwaveJS(entryId):
            ZWaveJSAddNodeSheet(host: host, entryId: entryId, isPushed: isPushed)
        case let .question(question):
            AddIntegrationOutcomeView(
                host: host,
                model: model,
                outcome: .ask(question),
                isPushed: isPushed,
                onFinish: onFinish
            )
        case .discovered, .discoveredGroup, .page, .zigbee, .address, .documentation:
            // These draw no way out of their own.
            Group {
                switch destination {
                case .discovered:
                    AddIntegrationDiscoveredPage(host: host, model: model, onFinish: onFinish)
                case let .discoveredGroup(domain):
                    AddIntegrationDiscoveredPage(host: host, model: model, domain: domain, onFinish: onFinish)
                case let .page(integration):
                    AddIntegrationBrandPage(host: host, model: model, integration: integration, onFinish: onFinish)
                case .zigbee:
                    ZHAAddDevicesPage(host: host)
                case let .address(address):
                    configDestination(address)
                case .flow, .matter, .zwaveJS, .documentation, .question:
                    EmptyView()
                }
            }
            .toolbar {
                if !isPushed {
                    ToolbarItem(placement: .cancellationAction) {
                        CloseButton()
                    }
                }
            }
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        AddIntegrationDestinationView(
            host: host,
            model: AddIntegrationModel(host: host),
            destination: .zigbee,
            isPushed: false,
            onFinish: { _ in }
        )
    }
    .environmentObject(host.context)
}
