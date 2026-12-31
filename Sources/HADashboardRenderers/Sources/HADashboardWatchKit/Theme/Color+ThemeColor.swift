#if os(watchOS)
import SwiftUI

extension Color {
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
#endif
