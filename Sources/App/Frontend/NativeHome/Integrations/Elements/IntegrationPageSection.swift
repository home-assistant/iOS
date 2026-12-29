import HADashboardPanelsKit
import Shared
import SwiftUI

/// What an integration with a panel of its own adds to its page (`ha-config-integration-page`'s
/// actions), as a section of the page's list: the way to the panel ("Zigbee settings"), while the
/// integration is loaded, and for a protocol "Add device", which opens what adds a device to its
/// network, or, while the protocol is not set up, says so and offers to set it up
/// (`protocolIntegrationPicked`).
struct IntegrationPageSection<Host: DashboardIntegrationsHost>: View {
    /// What "Add device" opens as a sheet.
    private enum Sheet: String, Identifiable {
        case zwaveJS
        case matter

        var id: String { rawValue }
    }

    @ObservedObject var host: Host
    let domain: String
    let entries: [ConfigEntry]
    @State private var sheet: Sheet?
    @State private var confirmation: IntegrationConfirmation?
    @State private var flow: DataEntryFlowStart?

    /// Whether the page of an integration gets the section at all.
    static func hasContent(domain: String, components: Set<String>) -> Bool {
        IntegrationConfigPanel.pageAddress(forDomain: domain, components: components) != nil
            || IntegrationProtocol(domain: domain) != .unknown
    }

    private var addDevice: IntegrationAddDevice? {
        IntegrationAddDevice(
            protocol: IntegrationProtocol(domain: domain),
            isLoaded: host.context.hass.components.contains(domain),
            entries: entries
        )
    }

    /// The panel's name on the button: the connectivity list's ("Zigbee" for ZHA), else the
    /// integration's (`_configPanelName`).
    private var panelName: String {
        IntegrationConfigPanel.connectivityPage(forDomain: domain).map(IntegrationWords.pageTitle)
            ?? host.context.presenter.integrationName(domain)
    }

    var body: some View {
        let panel = IntegrationConfigPanel.pageAddress(forDomain: domain, components: host.context.hass.components)
        let addDevice = addDevice
        if panel != nil || addDevice != nil {
            Section {
                if let panel {
                    let title = FrontendStrings.format(
                        FrontendStrings.uiPanelConfigIntegrationsIntegrationPageOpenConfigPanel,
                        ["name": panelName]
                    )
                    IntegrationElementRow(
                        title: title,
                        symbol: .gearshape,
                        address: panel,
                        onUnavailable: { host.presentUnavailable(title) }
                    )
                }
                if let addDevice {
                    addDeviceRow(addDevice)
                        .sheet(item: $sheet) { sheet in
                            NavigationStack {
                                switch (sheet, addDevice) {
                                case let (.zwaveJS, .zwaveJS(entryId)):
                                    ZWaveJSAddNodeSheet(host: host, entryId: entryId)
                                default:
                                    MatterAddDeviceSheet(host: host)
                                }
                            }
                            .modifier(host.surroundings())
                        }
                        .integrationConfirmation($confirmation)
                        .dashboardDataEntryFlow(host: host, start: $flow)
                }
            }
        }
    }

    private func addDeviceRow(_ addDevice: IntegrationAddDevice) -> some View {
        let title = FrontendStrings.uiPanelConfigIntegrationsIntegrationPageAddDevice
        // The Zigbee search is a page of its own; the others open over this one.
        return IntegrationElementRow(
            title: title,
            symbol: .plus,
            address: addDevice == .zha ? addDevice.address : nil,
            onUnavailable: { host.presentUnavailable(title) },
            perform: { open(addDevice) }
        )
    }

    private func open(_ addDevice: IntegrationAddDevice) {
        switch addDevice {
        case let .setUp(integration):
            let name = integration.name
            let hardware = FrontendStrings.uiPanelConfigIntegrationsConfigFlowSupportedHardware
            confirmation = IntegrationConfirmation(
                title: FrontendStrings.format(
                    FrontendStrings.uiPanelConfigIntegrationsConfigFlowMissingZwaveZigbeeTitle,
                    ["integration": name]
                ),
                text: integration == .matter
                    ? FrontendStrings.format(
                        FrontendStrings.uiPanelConfigIntegrationsConfigFlowMissingMatter,
                        ["brand": name, "integration": name, "supported_hardware_link": hardware]
                    )
                    : FrontendStrings.format(
                        FrontendStrings.uiPanelConfigIntegrationsConfigFlowMissingZwaveZigbee,
                        ["brand": name, "supported_hardware_link": hardware, "integration": name]
                    ),
                confirm: FrontendStrings.uiPanelConfigIntegrationsConfigFlowProceed,
                isDestructive: false
            ) {
                flow = .config(handler: integration.rawValue)
            }
        case .zwaveJS:
            sheet = .zwaveJS
        case .matter:
            sheet = .matter
        case .zha:
            break
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        List {
            IntegrationPageSection(
                host: host,
                domain: "zha",
                entries: [ConfigEntry(entryId: "zha", domain: "zha", title: "Zigbee")]
            )
        }
    }
    .integrationsDestination(host: host)
    .environmentObject(host.context)
}
