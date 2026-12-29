import HADashboardPanelsKit
import SwiftUI

extension DashboardIntegrationElements {
    /// What the panels of this package add to the settings' pages: the way from an integration's
    /// page and from its entries to its panel, "Add device" for Zigbee, Z-Wave and Matter, and on
    /// a device's page what Zigbee, Z-Wave, Matter and MQTT say of the device and offer to do
    /// with it. Everything here is an administrator's, as the panels are: anyone else gets
    /// nothing.
    ///
    /// A host sets it once, next to its other surroundings:
    /// `.environment(\.dashboardIntegrationElements, .integrations(host: host))`.
    @MainActor
    static func integrations<Host: DashboardIntegrationsHost>(host: Host) -> DashboardIntegrationElements {
        DashboardIntegrationElements(
            integrationPage: { domain, entries in
                let hass = host.context.hass
                guard hass.user?.isAdmin == true,
                      IntegrationPageSection<Host>.hasContent(domain: domain, components: hass.components) else {
                    return nil
                }
                return AnyView(IntegrationPageSection(host: host, domain: domain, entries: entries))
            },
            entryPanelAddress: { entry in
                host.context.hass.user?.isAdmin == true ? IntegrationConfigPanel.entryAddress(for: entry) : nil
            },
            devicePage: { device, domains in
                guard host.context.hass.user?.isAdmin == true,
                      !IntegrationDeviceDomain.elements(of: domains).isEmpty else {
                    return nil
                }
                return AnyView(IntegrationDeviceSections(host: host, device: device, domains: domains).id(device.id))
            }
        )
    }
}
