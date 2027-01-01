#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif
import HADesignSystemKit

public extension UIColor {
    var isLight: Bool {
        /*
         https://www.w3.org/WAI/ER/WD-AERT/#color-contrast
         ((Red value X 299) + (Green value X 587) + (Blue value X 114)) / 1000
         Note: This algorithm is taken from a formula for converting RGB values to YIQ values.
         This brightness value gives a perceived brightness for a color.
         */
        guard let (red, green, blue, _) = rgbaComponents else { return false }

        let brightness = (red * 299.0 + green * 587.0 + blue * 114.0) / 1000.0
        return brightness > 0.875
    }
}
