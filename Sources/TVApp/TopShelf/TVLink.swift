import Foundation

/// The links that open a page of the TV app, in the form the iPhone app's have:
/// `homeassistant://navigate/home/areas-kitchen`.
enum TVLink {
    private static let host = "navigate"

    /// The scheme this build of the app answers to.
    static let scheme = Bundle.main.object(forInfoDictionaryKey: "HAURLScheme") as? String ?? "homeassistant"

    static func url(areaId: String) -> URL? {
        var components = URLComponents()
        components.scheme = scheme
        components.host = host
        components.path = NativeHomePath.address(forViewPath: NativeHomePath.areaViewPrefix + areaId)
        return components.url
    }

    /// The page of the built-in home a link leads to, or `nil` when it leads somewhere else.
    static func route(for url: URL) -> TVRoute? {
        guard url.scheme == scheme, url.host() == host else {
            return nil
        }
        return NativeHomePath.viewPath(forAddress: url.path(percentEncoded: false)).map { .home(viewPath: $0) }
    }
}
