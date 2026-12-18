import Foundation

/// How a config flow was started, for the sources that mean "a device was discovered": the
/// frontend's `DISCOVERY_SOURCES`. A flow started any other way (by the user, by an import) is
/// `unknown` here, and is not a discovery.
public enum ConfigFlowDiscoverySource: String, CaseIterable, Sendable {
    case bluetooth
    case dhcp
    case discovery
    case hardware
    case hassio
    case homekit
    case integrationDiscovery = "integration_discovery"
    case mqtt
    case ssdp
    case usb
    case zeroconf
    case unknown

    /// - Parameter source: the `source` of a flow's context, as the server sends it.
    public init(source: String?) {
        self = source.flatMap(ConfigFlowDiscoverySource.init(rawValue:)) ?? .unknown
    }

    /// Whether a flow started this way is a device waiting to be set up.
    public var isDiscovery: Bool {
        self != .unknown
    }
}
