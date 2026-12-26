import Foundation

/// The addresses a network interface has, read straight from the system, which needs no entitlement or
/// permission (unlike the SSID, which is gated behind location access).
public struct NetworkInterfaceAddresses: Equatable {
    /// The first IPv4 address of the interface.
    public var ipv4: String?
    /// The IPv6 addresses of the interface. Link-local ones (`fe80::/10`) are left out, they only work on the
    /// local link and are of no use in Home Assistant.
    public var ipv6: [String]
    /// Whether the interface exists and has an active link, which it can have without any address worth
    /// reporting: one that only has a link-local IPv6 address, or one still waiting for its lease, has none
    /// left after the filtering above and is still connected. An interface that is merely switched on, such
    /// as Wi-Fi that is enabled but not joined to a network, is not.
    public var isConnected: Bool

    public init(ipv4: String? = nil, ipv6: [String] = [], isConnected: Bool = false) {
        self.ipv4 = ipv4
        self.ipv6 = ipv6
        self.isConnected = isConnected || ipv4 != nil || !ipv6.isEmpty
    }

    /// Reads the addresses of the named interface, such as `en0`. An interface that is down, or up without a
    /// link, has none.
    static func read(ofInterface name: String) -> NetworkInterfaceAddresses {
        var result = NetworkInterfaceAddresses()
        var interfaces: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&interfaces) == 0, let first = interfaces else { return result }
        defer { freeifaddrs(interfaces) }

        for entry in sequence(first: first, next: { $0.pointee.ifa_next }) {
            let interface = entry.pointee
            guard String(cString: interface.ifa_name) == name,
                  isLinkActive(flags: interface.ifa_flags),
                  let address = interface.ifa_addr else {
                continue
            }

            result.isConnected = true
            switch Int32(address.pointee.sa_family) {
            case AF_INET:
                if result.ipv4 == nil {
                    result.ipv4 = address.withMemoryRebound(to: sockaddr_in.self, capacity: 1) {
                        string(from: $0.pointee.sin_addr)
                    }
                }
            case AF_INET6:
                let ipv6 = address.withMemoryRebound(to: sockaddr_in6.self, capacity: 1) { $0.pointee.sin6_addr }
                if !isLinkLocal(ipv6), let text = string(from: ipv6) {
                    result.ipv6.append(text)
                }
            default:
                break
            }
        }

        return result
    }

    /// Whether interface flags describe a live link. `IFF_UP` alone only says the interface is administratively
    /// enabled, which Wi-Fi is whenever it is switched on, joined to a network or not; `IFF_RUNNING` is the flag
    /// that follows the link itself.
    static func isLinkActive(flags: UInt32) -> Bool {
        let required = UInt32(IFF_UP) | UInt32(IFF_RUNNING)
        return flags & required == required
    }

    /// Text form of an IPv4 address, such as `192.168.178.27`.
    static func string(from address: in_addr) -> String? {
        withUnsafePointer(to: address) { text(of: $0, family: AF_INET, capacity: INET_ADDRSTRLEN) }
    }

    /// Text form of an IPv6 address, such as `2001:db8::1`.
    static func string(from address: in6_addr) -> String? {
        withUnsafePointer(to: address) { text(of: $0, family: AF_INET6, capacity: INET6_ADDRSTRLEN) }
    }

    /// Whether the address is in `fe80::/10`. `IN6_IS_ADDR_LINKLOCAL` is a C macro, which Swift can't call.
    static func isLinkLocal(_ address: in6_addr) -> Bool {
        withUnsafeBytes(of: address) { $0[0] == 0xFE && $0[1] & 0xC0 == 0x80 }
    }

    private static func text(of address: UnsafeRawPointer, family: Int32, capacity: Int32) -> String? {
        var buffer = [CChar](repeating: 0, count: Int(capacity))
        guard inet_ntop(family, address, &buffer, socklen_t(buffer.count)) != nil else { return nil }
        return String(decoding: buffer.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }, as: UTF8.self)
    }
}
