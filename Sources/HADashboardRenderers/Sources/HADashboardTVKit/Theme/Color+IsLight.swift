#if os(tvOS)
import SwiftUI

extension Color {
    /// Whether black reads better on it than white.
    var isLight: Bool {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        guard UIColor(self).getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            return false
        }
        return 0.299 * red + 0.587 * green + 0.114 * blue > 0.55
    }
}
#endif
