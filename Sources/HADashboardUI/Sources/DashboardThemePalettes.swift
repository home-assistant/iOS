import Foundation

/// The palettes worked out of the server's themes, kept by what they were worked out from:
/// resolving every variable of a theme is too much to do on every drawing.
@MainActor
final class DashboardThemePalettes {
    static let shared = DashboardThemePalettes()

    private var palettes: [String: HAThemePalette] = [:]

    func palette(_ key: String, make: () -> HAThemePalette) -> HAThemePalette {
        if let palette = palettes[key] {
            return palette
        }
        // Old versions of the themes are not asked for again.
        if palettes.count > 32 {
            palettes.removeAll()
        }
        let palette = make()
        palettes[key] = palette
        return palette
    }
}
