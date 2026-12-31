#if os(macOS)
import Foundation

enum MacServerAddress {
    /// The URL of an address as typed: a full URL, or a host alone, which is taken to use `https`.
    static func url(from address: String) -> URL? {
        let address = address.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !address.isEmpty else { return nil }
        let url = URL(string: address.contains("://") ? address : "https://\(address)")
        return url?.host == nil ? nil : url
    }
}
#endif
