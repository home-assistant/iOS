import Foundation
import HADashboardPanelsKit
import SwiftUI

/// What the LoRaWAN panel's pages keep of what the server tells them: the connections and devices
/// as the subscription sends them, and the integration behind each device, for its icon.
@MainActor
final class LoRaWANPanelModel: ObservableObject {
    /// `nil` until the server sends it.
    @Published private(set) var network: LoRaWANNetwork?
    /// Whether the server refused the subscription, or closed it.
    @Published private(set) var hasFailed = false
    @Published private(set) var domains = LoRaWANDeviceDomains()
    /// How often the subscription was tried again; the pages follow it under this number.
    @Published private(set) var attempt = 0

    /// Whether nothing has come yet, neither the network nor a refusal.
    var isLoading: Bool {
        network == nil && !hasFailed
    }

    func follow(on host: some DashboardIntegrationsHost) async {
        hasFailed = false
        for await message in host.integrationsEvents(.lorawan(.devices)) {
            network = LoRaWANNetwork(value: message)
        }
        if !Task.isCancelled {
            hasFailed = true
        }
    }

    func retry() {
        attempt += 1
    }

    /// Only the icons need them: one that cannot be read leaves the devices without.
    func loadDomains(on host: some DashboardIntegrationsHost) async {
        async let devices = host.integrations(.lorawan(.registryDevices))
        async let entries = host.integrations(.lorawan(.configEntries))
        if case let .success(devices) = await devices, case let .success(entries) = await entries {
            domains = LoRaWANDeviceDomains(
                devices: ConfigDevice.list(from: devices),
                entries: ConfigEntry.list(from: entries)
            )
        }
    }

    /// What is known of a device now, or what was when it was opened.
    func current(_ device: LoRaWANDevice) -> LoRaWANDevice {
        network?.devices.first { $0.id == device.id } ?? device
    }
}
