import HADashboardRuntimeKit
import UIKit

/// The integrations' icons as one server gives them, kept once fetched: a list shows the same
/// icon in many rows, and asks again each time a row comes back into view.
@MainActor
public final class DashboardBrandIcons {
    private let load: (DashboardImageSource) async -> Data?
    private let icons = NSCache<NSString, UIImage>()

    /// - Parameter load: Fetches a picture from the server, signed in.
    public init(load: @escaping (DashboardImageSource) async -> Data?) {
        self.load = load
    }

    /// The icon when it was already fetched.
    func cachedIcon(of domain: String, isDark: Bool) -> UIImage? {
        cachedIcon(at: Self.serverPath(of: domain, isDark: isDark))
    }

    /// The server's icon. `nil` when it has none to give, as a server older than its brands API.
    func icon(of domain: String, isDark: Bool) async -> UIImage? {
        await icon(at: Self.serverPath(of: domain, isDark: isDark))
    }

    /// The icon at a path of the server when it was already fetched.
    func cachedIcon(at path: String) -> UIImage? {
        icons.object(forKey: path as NSString)
    }

    /// The icon at a path of the server, for one that keeps icons of its own. `nil` when it has none.
    func icon(at path: String) async -> UIImage? {
        if let cached = cachedIcon(at: path) {
            return cached
        }
        guard let icon = await load(.serverPath(path)).flatMap(UIImage.init(data:)) else {
            return nil
        }
        icons.setObject(icon, forKey: path as NSString)
        return icon
    }

    /// `brandsUrl`: the icon on the server, in its version for dark backgrounds where it is dark.
    nonisolated static func serverPath(of domain: String, isDark: Bool) -> String {
        "/api/brands/integration/\(image(of: domain, isDark: isDark))"
    }

    /// The icon on the public site, where the server takes it from.
    nonisolated static func publicURL(of domain: String, isDark: Bool) -> URL? {
        URL(string: "https://brands.home-assistant.io/brands/\(image(of: domain, isDark: isDark))")
    }

    private nonisolated static func image(of domain: String, isDark: Bool) -> String {
        "\(domain)/\(isDark ? "dark_" : "")icon.png"
    }
}
