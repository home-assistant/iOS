#if os(macOS)
import Foundation

enum MacServerAddress {
    private static let schemes = ["http", "https"]

    /// The URL of an address as typed: a full URL, or a host alone, which is taken to use `https`.
    static func url(from address: String) -> URL? {
        let address = address.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !address.isEmpty else { return nil }
        guard let url = URL(string: address.contains("://") ? address : "https://\(address)"),
              let scheme = url.scheme?.lowercased(), schemes.contains(scheme),
              let host = url.host, !host.isEmpty else {
            return nil
        }
        return url
    }
}
#endif
