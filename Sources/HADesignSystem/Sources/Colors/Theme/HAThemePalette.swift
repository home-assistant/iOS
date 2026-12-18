import Foundation

/// A theme as the design system draws it: what each of the frontend's colour variables resolves
/// to in it, in light mode and in dark mode, by name without the leading `--`. Whoever knows the
/// server's themes resolves them (the dashboard runtime's theme engine does) and hands the
/// result here.
///
/// It is carried down the view tree in the environment, and to UIKit as a trait, so that every
/// themed colour resolves through the palette of the part of the screen it is drawn in: the
/// app's theme, or a view's or card's own.
public struct HAThemePalette: Equatable, Hashable, Sendable {
    /// What tells two palettes apart without comparing every colour: the theme's name and the
    /// choices it was resolved with.
    public let id: String
    public let light: [String: HAThemeRGBA]
    public let dark: [String: HAThemeRGBA]

    public init(id: String, light: [String: HAThemeRGBA], dark: [String: HAThemeRGBA]) {
        self.id = id
        self.light = light
        self.dark = dark
    }

    /// A variable's colour in a mode, `nil` when the palette does not have it.
    public func color(_ variable: String, isDark: Bool) -> HAThemeRGBA? {
        let name = variable.hasPrefix("--") ? String(variable.dropFirst(2)) : variable
        return isDark ? dark[name] ?? light[name] : light[name]
    }

    public static func == (lhs: HAThemePalette, rhs: HAThemePalette) -> Bool {
        lhs.id == rhs.id
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
