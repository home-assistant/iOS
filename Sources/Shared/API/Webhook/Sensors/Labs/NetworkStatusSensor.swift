#if os(iOS)
import Foundation
import PromiseKit

/// Low Data Mode, whether the network is an expensive one, whether a VPN is up, and the device's
/// address on the local network.
final class NetworkStatusSensor: SensorProvider {
    let request: SensorProviderRequest
    init(request: SensorProviderRequest) {
        self.request = request
    }

    func sensors() -> Promise<[WebhookSensor]> {
        let _: NetworkStatusSensorUpdateSignaler = request.dependencies.updateSignaler(for: self)
        let status = Current.systemStatus
        let path = status.networkPath()

        return .value([
            Self.binarySensor(
                name: "Low Data Mode",
                id: .lowDataMode,
                icon: "mdi:speedometer-slow",
                state: path?.isConstrained
            ),
            Self.binarySensor(
                name: "Expensive Network",
                id: .expensiveNetwork,
                icon: "mdi:cash",
                state: path?.isExpensive
            ),
            Self.binarySensor(
                name: "VPN",
                id: .vpn,
                icon: "mdi:vpn",
                state: status.isVPNActive()
            ),
            Self.localIPAddressSensor(addresses: status.localIPAddresses()),
        ])
    }

    private static func binarySensor(name: String, id: WebhookSensorId, icon: String, state: Bool?) -> WebhookSensor {
        with(WebhookSensor(name: name, uniqueID: id.rawValue, icon: icon, state: state ?? "unavailable")) {
            $0.Type = "binary_sensor"
        }
    }

    static func localIPAddressSensor(addresses: [LocalIPAddress]) -> WebhookSensor {
        let usable = addresses.filter { !$0.isLinkLocal }
        let primary = preferredAddress(in: usable, isIPv6: false)
        let ipv6 = preferredAddress(in: usable.filter { $0.interface == primary?.interface }, isIPv6: true)
            ?? preferredAddress(in: usable, isIPv6: true)

        return with(WebhookSensor(
            name: "Local IP Address",
            uniqueID: WebhookSensorId.localIPAddress.rawValue,
            icon: "mdi:ip-network",
            state: primary?.address ?? ipv6?.address ?? "unavailable"
        )) { sensor in
            var attributes = [String: Any]()
            if let interface = (primary ?? ipv6)?.interface {
                attributes["Interface"] = interface
            }
            if let ipv6 {
                attributes["IPv6"] = ipv6.address
            }
            sensor.Attributes = attributes
        }
    }

    /// Wi-Fi first, then cellular, then whatever else is up, such as Ethernet on an iPad.
    private static func preferredAddress(in addresses: [LocalIPAddress], isIPv6: Bool) -> LocalIPAddress? {
        let candidates = addresses.filter { $0.isIPv6 == isIPv6 }
        let ranking: (LocalIPAddress) -> Int = { address in
            if address.interface == "en0" { return 0 }
            if address.interface.hasPrefix("pdp_ip") { return 1 }
            if address.interface.hasPrefix("en") { return 2 }
            return 3
        }
        return candidates
            // Tunnels and other virtual interfaces carry addresses nothing on the network can reach.
            .filter { ranking($0) < 3 }
            .min { ranking($0) < ranking($1) }
    }
}
#endif
