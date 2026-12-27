import HADashboardPanelsKit
import SwiftUI

extension InfraredDevice {
    /// The infrared devices of a home, read from what the host already holds: the entity
    /// registry, the states and the device registry (`computeInfraredDevices`).
    @MainActor
    static func devices(in context: DashboardContext) -> [InfraredDevice] {
        let hass = context.hass
        let proxies = hass.entityIds.filter { $0.hasPrefix("infrared.") }.sorted().map { entityId in
            let state = hass.states[entityId]
            return InfraredProxy(
                entityId: entityId,
                deviceId: hass.entities[entityId]?.deviceId,
                name: hass.entities[entityId]?.name ?? state?.attributes["friendly_name"]?.stringValue ?? entityId,
                deviceClass: state?.attributes["device_class"]?.stringValue,
                state: state?.state
            )
        }
        return devices(from: proxies) { hass.devices[$0]?.displayName }
    }
}
