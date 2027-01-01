import Foundation
#if os(iOS)
import CoreTelephony
import Network
#endif

public enum NetworkType: Int, CaseIterable {
    case unknown
    case noConnection
    case wifi
    case cellular
    case ethernet
    case wwan2g
    case wwan3g
    case wwan4g
    case wwan5g
    case unknownTechnology

    var description: String {
        switch self {
        case .unknown:
            return "Unknown"
        case .noConnection:
            return "No Connection"
        case .wifi:
            return "Wi-Fi"
        case .cellular:
            return "Cellular"
        case .ethernet:
            return "Ethernet"
        case .wwan2g:
            return "2G"
        case .wwan3g:
            return "3G"
        case .wwan4g:
            return "4G"
        case .wwan5g:
            return "5G"
        case .unknownTechnology:
            return "Unknown Technology"
        }
    }

    var icon: String {
        switch self {
        case .unknown, .unknownTechnology:
            return "mdi:help-circle"
        case .noConnection:
            return "mdi:sim-off"
        case .wifi:
            return "mdi:wifi"
        case .cellular:
            return "mdi:signal"
        case .ethernet:
            return "mdi:ethernet"
        case .wwan2g:
            return "mdi:signal-2g"
        case .wwan3g:
            return "mdi:signal-3g"
        case .wwan4g:
            return "mdi:signal-4g"
        case .wwan5g:
            return "mdi:signal-5g"
        }
    }

    #if os(iOS) && !targetEnvironment(macCatalyst)
    init(_ radioTech: String) {
        if [CTRadioAccessTechnologyNR, CTRadioAccessTechnologyNRNSA].contains(radioTech) {
            // although these are declared available in 14.0, they will crash on use before 14.1
            self = .wwan5g
            return
        }

        switch radioTech {
        case CTRadioAccessTechnologyGPRS,
             CTRadioAccessTechnologyEdge,
             CTRadioAccessTechnologyCDMA1x:
            self = .wwan2g
        case CTRadioAccessTechnologyWCDMA,
             CTRadioAccessTechnologyHSDPA,
             CTRadioAccessTechnologyHSUPA,
             CTRadioAccessTechnologyCDMAEVDORev0,
             CTRadioAccessTechnologyCDMAEVDORevA,
             CTRadioAccessTechnologyCDMAEVDORevB,
             CTRadioAccessTechnologyeHRPD:
            self = .wwan3g
        case CTRadioAccessTechnologyLTE:
            self = .wwan4g
        default:
            Current.Log.warning("Unknown connection technology: \(radioTech)")
            self = .unknownTechnology
        }
    }
    #endif
}

#if os(iOS)
public final class NetworkReachability {
    /// Posted when connectivity actually changed, which `ConnectivityWrapper` decides after refreshing
    /// network information: the network type changed, or the device moved to a different Wi-Fi network.
    public static let didChangeNotification = Notification.Name("NetworkReachabilityChanged")

    /// Posted for every path update, including the Wi-Fi to Wi-Fi transitions that leave the network
    /// type unchanged but make the cached SSID stale.
    public static let pathDidUpdateNotification = Notification.Name("NetworkReachabilityPathDidUpdate")

    /// Internal so tests can map one fixed reading through both `getSimpleNetworkType()` and
    /// `getNetworkType()`; the live path can't be built or held still in a test.
    enum Connection {
        case unavailable
        case wifi
        case cellular
    }

    /// What the system reports about one network interface, copied out of `NWInterface`, which can't be built
    /// in a test.
    struct InterfaceSnapshot: Equatable {
        var name: String
        var type: NWInterface.InterfaceType
    }

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "io.home-assistant.reachability")

    public init() {
        monitor.pathUpdateHandler = { _ in
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: NetworkReachability.pathDidUpdateNotification, object: nil)
            }
        }
        monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }

    private static func connection(for path: NWPath) -> Connection {
        guard path.status == .satisfied else { return .unavailable }
        if path.usesInterfaceType(.cellular) {
            return .cellular
        }
        return .wifi
    }

    private var connection: Connection {
        Self.connection(for: monitor.currentPath)
    }

    public func getSimpleNetworkType() -> NetworkType {
        Self.simpleNetworkType(for: connection)
    }

    static func simpleNetworkType(for connection: Connection) -> NetworkType {
        switch connection {
        case .unavailable:
            return .noConnection
        case .wifi:
            return .wifi
        case .cellular:
            return .cellular
        }
    }

    /// The name of the Wi-Fi interface the system reports, for example `en0`; `nil` when Wi-Fi isn't connected.
    public func getWiFiInterfaceName() -> String? {
        Self.wifiInterfaceName(in: monitor.currentPath.availableInterfaces.map {
            InterfaceSnapshot(name: $0.name, type: $0.type)
        })
    }

    /// The name of the first Wi-Fi interface among `interfaces`; `nil` when there is none.
    static func wifiInterfaceName(in interfaces: [InterfaceSnapshot]) -> String? {
        interfaces.first { $0.type == .wifi }?.name
    }

    public func getNetworkType() -> NetworkType {
        Self.networkType(for: connection)
    }

    static func networkType(for connection: Connection) -> NetworkType {
        switch connection {
        case .unavailable:
            return .noConnection
        case .wifi:
            return .wifi
        case .cellular:
            #if !targetEnvironment(macCatalyst)
            return getWWANNetworkType()
            #else
            return .cellular
            #endif
        }
    }

    #if !(targetEnvironment(macCatalyst) || os(macOS))
    static func getWWANNetworkType() -> NetworkType {
        let networkTypes = (CTTelephonyNetworkInfo().serviceCurrentRadioAccessTechnology ?? [:])
            .sorted(by: { $0.key < $1.key })
            .map(\.value)
            .map(NetworkType.init(_:))

        return networkTypes.first(where: { $0 != .unknownTechnology }) ?? .unknown
    }
    #endif
}
#endif
