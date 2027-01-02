import SwiftUI

extension Color {
    /// A colour the theme engine read, in the colour space of CSS.
    init(_ color: ThemeColor) {
        self.init(
            .sRGB,
            red: color.red / 255,
            green: color.green / 255,
            blue: color.blue / 255,
            opacity: color.alpha
        )
    }
}
