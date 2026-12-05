#if os(iOS)
import Darwin
import Foundation

/// An address assigned to one of the device's network interfaces.
public struct LocalIPAddress: Equatable {
    /// The BSD name of the interface, such as `en0` for Wi-Fi or `pdp_ip0` for cellular.
    public var interface: String
    public var address: String
    public var isIPv6: Bool

    public init(interface: String, address: String, isIPv6: Bool) {
        self.interface = interface
        self.address = address
        self.isIPv6 = isIPv6
    }

    /// Whether the address only works on the link it was assigned on, which makes it useless to
    /// anything trying to reach the device.
    public var isLinkLocal: Bool {
        isIPv6 ? address.lowercased().hasPrefix("fe80:") : address.hasPrefix("169.254.")
    }

    /// The addresses of every interface that is up, loopback aside.
    static func current() -> [LocalIPAddress] {
        var interfaces: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&interfaces) == 0, let first = interfaces else { return [] }
        defer { freeifaddrs(interfaces) }

        return sequence(first: first, next: { $0.pointee.ifa_next }).compactMap { pointer in
            let interface = pointer.pointee
            let flags = Int32(interface.ifa_flags)
            guard let address = interface.ifa_addr,
                  flags & IFF_UP != 0,
                  flags & IFF_LOOPBACK == 0 else { return nil }

            let family = address.pointee.sa_family
            guard family == UInt8(AF_INET) || family == UInt8(AF_INET6) else { return nil }

            var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            guard getnameinfo(
                address,
                socklen_t(address.pointee.sa_len),
                &host,
                socklen_t(host.count),
                nil,
                0,
                NI_NUMERICHOST
            ) == 0 else { return nil }

            // A scoped IPv6 address carries its interface after a `%`, which the interface field
            // already says.
            let numeric = String(cString: host).split(separator: "%").first.map(String.init) ?? ""
            return LocalIPAddress(
                interface: String(cString: interface.ifa_name),
                address: numeric,
                isIPv6: family == UInt8(AF_INET6)
            )
        }
    }
}
#endif
