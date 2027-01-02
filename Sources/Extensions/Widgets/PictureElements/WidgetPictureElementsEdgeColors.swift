import UIKit

/// The color a picture has, on average, along each of its edges.
struct WidgetPictureElementsEdgeColors: Equatable {
    var top: UIColor
    var bottom: UIColor
    var left: UIColor
    var right: UIColor

    /// Whether what is drawn on `color` has to be dark to be read. An edge of a see-through
    /// picture is see-through as well, and shows `base` behind it.
    static func isLight(_ color: UIColor, over base: UIColor) -> Bool {
        var (red, green, blue, alpha): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        var (baseRed, baseGreen, baseBlue, baseAlpha): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        base.getRed(&baseRed, green: &baseGreen, blue: &baseBlue, alpha: &baseAlpha)
        let luminance = 0.299 * (red * alpha + baseRed * (1 - alpha))
            + 0.587 * (green * alpha + baseGreen * (1 - alpha))
            + 0.114 * (blue * alpha + baseBlue * (1 - alpha))
        return luminance > 0.6
    }
}
