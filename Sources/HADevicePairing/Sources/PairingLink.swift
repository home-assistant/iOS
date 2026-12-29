import Foundation

/// The kind of link the QR codes hold: to the page that gets the app, with the offer after the `#`.
///
/// The app is associated with that page, whichever its build, so the system's camera opens the app. What
/// comes after the `#` stays on the phone.
struct PairingLink {
    private static let page = (scheme: "https", host: "www.home-assistant.io", path: "/get-mobile-app")

    /// What the part after the `#` starts with, which tells it from a plain link to the page.
    private let fragmentPrefix: String

    init(kind: String) {
        self.fragmentPrefix = "\(kind)?"
    }

    /// The fields of a link of this kind, `nil` for any other link.
    func fields(of url: URL) -> [URLQueryItem]? {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              components.scheme?.lowercased() == Self.page.scheme,
              components.host?.lowercased() == Self.page.host,
              [Self.page.path, Self.page.path + "/"].contains(components.path),
              let fragment = components.percentEncodedFragment, fragment.hasPrefix(fragmentPrefix) else {
            return nil
        }
        var query = URLComponents()
        query.percentEncodedQuery = String(fragment.dropFirst(fragmentPrefix.count))
        return query.queryItems ?? []
    }

    func url(fields: [URLQueryItem]) -> URL? {
        var query = URLComponents()
        query.queryItems = fields
        var components = URLComponents()
        components.scheme = Self.page.scheme
        components.host = Self.page.host
        components.path = Self.page.path
        components.percentEncodedFragment = query.percentEncodedQuery.map { fragmentPrefix + $0 }
        return components.url
    }
}
