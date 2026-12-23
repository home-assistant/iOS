import Foundation

/// What a web frame shows: a page that is somebody else's and stays a web page.
enum NativeHomeWebSource: Hashable {
    /// A page by its address, as a card or a panel names it: another site's, or one under the
    /// server's own address when it starts with a slash.
    case address(String)
    /// The interface of an add-on, which the server passes through under a session (ingress).
    case addon(slug: String)

    /// The address a page is loaded from, or `nil` for one that cannot be shown: nothing but a
    /// page over HTTP or HTTPS is, which keeps `javascript:` and `file:` addresses out as the
    /// frontend does.
    ///
    /// - Parameter serverURL: the server's address, for a page under it.
    static func url(forAddress address: String, serverURL: URL?) -> URL? {
        let address = address.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !address.isEmpty else {
            return nil
        }
        let url: URL? = if address.hasPrefix("/"), !address.hasPrefix("//") {
            serverURL.flatMap { URL(string: address, relativeTo: $0)?.absoluteURL }
        } else {
            URL(string: address)
        }
        guard let url, let scheme = url.scheme?.lowercased(), ["http", "https"].contains(scheme),
              url.host?.isEmpty == false else {
            return nil
        }
        return url
    }
}
