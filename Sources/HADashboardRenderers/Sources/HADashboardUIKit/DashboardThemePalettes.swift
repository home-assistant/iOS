import Foundation

/// The palettes worked out of the server's themes, kept by what they were worked out from:
/// resolving every variable of a theme is too much to do on every drawing. Beside each is the
/// theme itself, for what a palette has no room for: the picture behind a page.
@MainActor
final class DashboardThemePalettes {
    static let shared = DashboardThemePalettes()

    /// A number for each server's context, for as long as that lives: two servers' themes are at the same
    /// version and not the same.
    private static let identities = NSMapTable<DashboardContext, NSNumber>.weakToStrongObjects()
    private static var lastIdentity = 0

    static func identity(of context: DashboardContext) -> Int {
        if let identity = identities.object(forKey: context) {
            return identity.intValue
        }
        lastIdentity += 1
        identities.setObject(NSNumber(value: lastIdentity), forKey: context)
        return lastIdentity
    }

    private var palettes: [String: HAThemePalette] = [:]
    private var themes: [String: DashboardThemePair] = [:]

    func palette(_ key: String, make: () -> DashboardThemePair) -> HAThemePalette {
        if let palette = palettes[key] {
            return palette
        }
        // Old versions of the themes are not asked for again.
        if palettes.count > 32 {
            palettes.removeAll()
            themes.removeAll()
        }
        let pair = make()
        let palette = HAThemePalette(id: key, light: pair.light, dark: pair.dark)
        palettes[key] = palette
        themes[key] = pair
        return palette
    }

    /// The theme a palette was worked out of; the frontend's own for no palette, and for one that
    /// was made some other way.
    func theme(of palette: HAThemePalette?) -> DashboardThemePair {
        palette.flatMap { themes[$0.id] } ?? .frontend
    }
}
