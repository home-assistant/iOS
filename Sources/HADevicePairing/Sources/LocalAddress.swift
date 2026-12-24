import Foundation
import Network

/// The addresses devices have on a home network.
enum LocalAddress {
    /// The interfaces a home network is on: Wi-Fi and Ethernet. The others are the system's own
    /// (AirDrop, tunnels), which a phone cannot reach this device through.
    private static let interfacePrefix = "en"

    /// This device's addresses on the local network, IPv4 first.
    static func all() -> [String] {
        var list: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&list) == 0 else {
            return []
        }
        defer { freeifaddrs(list) }
        var found: [(isIPv4: Bool, address: String)] = []
        for entry in sequence(first: list, next: { $0?.pointee.ifa_next }) {
            guard let interface = entry?.pointee, let address = interface.ifa_addr,
                  Int32(interface.ifa_flags) & (IFF_UP | IFF_LOOPBACK) == IFF_UP,
                  String(cString: interface.ifa_name).hasPrefix(interfacePrefix) else {
                continue
            }
            let family = Int32(address.pointee.sa_family)
            guard family == AF_INET || family == AF_INET6 else {
                continue
            }
            var buffer = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            guard getnameinfo(
                address,
                socklen_t(address.pointee.sa_len),
                &buffer,
                socklen_t(buffer.count),
                nil,
                0,
                NI_NUMERICHOST
            ) == 0 else {
                continue
            }
            let text = String(cString: buffer)
            // A link-local IPv6 address names an interface of this device ("%en0"), which means
            // nothing on another.
            if isLocal(text), !text.contains("%") {
                found.append((family == AF_INET, text))
            }
        }
        return ordered(found.filter(\.isIPv4).map(\.address) + found.filter { !$0.isIPv4 }.map(\.address))
    }

    /// Leaves out the addresses a device gives itself on an interface nothing else answered on (a
    /// cable to nowhere), unless they are all there is.
    static func ordered(_ addresses: [String]) -> [String] {
        let assigned = addresses.filter { !$0.hasPrefix(selfAssignedPrefix) }
        return assigned.isEmpty ? addresses : assigned
    }

    private static let selfAssignedPrefix = "169.254."

    /// Whether an address can only be on a local network. A name is not one: what it leads to is for
    /// whoever answers the lookup to say.
    static func isLocal(_ host: String) -> Bool {
        if let address = IPv4Address(host) {
            let bytes = [UInt8](address.rawValue)
            return bytes[0] == 10
                || (bytes[0] == 172 && (16 ... 31).contains(bytes[1]))
                || (bytes[0] == 192 && bytes[1] == 168)
                || (bytes[0] == 169 && bytes[1] == 254)
        }
        if let address = IPv6Address(host) {
            // Unique local addresses, fc00::/7.
            return [UInt8](address.rawValue)[0] & 0xFE == 0xFC
        }
        return false
    }
}
