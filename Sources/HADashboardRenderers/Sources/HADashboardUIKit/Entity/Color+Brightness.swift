import SwiftUI

extension Color {
    /// The colour with its red, green and blue multiplied by a factor: the CSS filter
    /// `brightness()`. SwiftUI's own `brightness(_:)` adds to them instead.
    func dimmed(by factor: Double) -> Color {
        guard factor < 1 else {
            return self
        }
        return Color(uiColor: UIColor { traits in
            let color = UIColor(self).resolvedColor(with: traits)
            var red: CGFloat = 0
            var green: CGFloat = 0
            var blue: CGFloat = 0
            var alpha: CGFloat = 0
            guard color.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
                return color
            }
            return UIColor(red: red * factor, green: green * factor, blue: blue * factor, alpha: alpha)
        })
    }
}
