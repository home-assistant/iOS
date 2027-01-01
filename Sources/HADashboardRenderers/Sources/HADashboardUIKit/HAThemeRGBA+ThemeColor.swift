import Foundation

extension HAThemeRGBA {
    /// A colour the theme engine resolved, as the design system draws it.
    init(_ color: ThemeColor) {
        self.init(red: color.red, green: color.green, blue: color.blue, alpha: color.alpha)
    }
}
