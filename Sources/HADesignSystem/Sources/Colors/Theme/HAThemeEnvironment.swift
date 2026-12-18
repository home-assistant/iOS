import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// The theme palette of the part of the screen being drawn. `nil` draws the frontend's defaults.
struct HAThemePaletteKey: EnvironmentKey {
    static let defaultValue: HAThemePalette? = nil
}

public extension EnvironmentValues {
    /// The theme the views under it are drawn in: set at the top for the app's theme, and again
    /// under a view or a card with a theme of its own.
    var haThemePalette: HAThemePalette? {
        get { self[HAThemePaletteKey.self] }
        set { self[HAThemePaletteKey.self] = newValue }
    }
}

#if canImport(UIKit) && !os(watchOS)
/// The theme palette as a trait, which is what a dynamic colour can read when it resolves.
@available(iOS 17.0, *)
struct HAThemePaletteTrait: UITraitDefinition {
    static let defaultValue: HAThemePalette? = nil
    static let affectsColorAppearance = true
    static let name = "HAThemePalette"
}

@available(iOS 17.0, *)
extension HAThemePaletteKey: UITraitBridgedEnvironmentKey {
    static func read(from traitCollection: UITraitCollection) -> HAThemePalette? {
        traitCollection[HAThemePaletteTrait.self]
    }

    static func write(to mutableTraits: inout UIMutableTraits, value: HAThemePalette?) {
        mutableTraits[HAThemePaletteTrait.self] = value
    }
}

extension UIColor {
    /// A colour that resolves through the theme palette of where it is drawn, and otherwise is
    /// the fallback (itself adaptive to light and dark).
    static func haThemed(_ variable: String, fallback: UIColor) -> UIColor {
        UIColor { traits in
            // The theme of where it is drawn when UIKit says so, else the app's.
            var palette = HAThemeStore.current
            if #available(iOS 17.0, *), let local = traits[HAThemePaletteTrait.self] {
                palette = local
            }
            if let rgba = palette?.color(variable, isDark: traits.userInterfaceStyle == .dark) {
                return UIColor(red: rgba.red / 255, green: rgba.green / 255, blue: rgba.blue / 255, alpha: rgba.alpha)
            }
            return fallback.resolvedColor(with: traits)
        }
    }
}
#endif
