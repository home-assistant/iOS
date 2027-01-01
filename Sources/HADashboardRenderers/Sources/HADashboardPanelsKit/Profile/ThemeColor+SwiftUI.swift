import HADashboardUIKit
import SwiftUI
import UIKit

extension ThemeColor {
    /// A colour the system's colour picker hands back, in sRGB.
    init(_ color: Color) {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        UIColor(color).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        self.init(red: Double(red) * 255, green: Double(green) * 255, blue: Double(blue) * 255)
    }

    /// The colour, for the system's colour picker.
    var swiftUIColor: Color {
        Color(.sRGB, red: red / 255, green: green / 255, blue: blue / 255, opacity: alpha)
    }
}
