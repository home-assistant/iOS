import SwiftUI
import UIKit

/// The number of an icon, where the icon is on the picture. The button with the same number is
/// beside the picture.
struct WidgetPictureElementsNumberView: View {
    static let size: CGFloat = 18

    let number: Int
    /// The color of the state while the entity is on, open or otherwise active: the number is then
    /// on a disc of that color, the way a lit icon stands out. `nil` while it is not.
    let activeColor: Color?

    /// Black or white, whichever stands out more on a disc of `color`: a light can be any color.
    static func ink(on color: Color) -> Color {
        var (red, green, blue): (CGFloat, CGFloat, CGFloat) = (0, 0, 0)
        UIColor(color).getRed(&red, green: &green, blue: &blue, alpha: nil)
        func linear(_ value: CGFloat) -> CGFloat {
            value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        let luminance = 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
        // Where the contrast with black and with white is the same.
        return luminance > 0.179 ? .black : .white
    }

    var body: some View {
        Text(verbatim: "\(number)")
            .font(.system(size: 10, weight: .bold, design: .rounded))
            .monospacedDigit()
            .minimumScaleFactor(0.7)
            .lineLimit(1)
            .foregroundStyle(activeColor.map(Self.ink) ?? .white)
            .frame(width: Self.size, height: Self.size)
            // Legible on any picture, light or dark.
            .background(activeColor ?? Color.black.opacity(0.7), in: Circle())
            .overlay(Circle().strokeBorder(.white.opacity(0.25), lineWidth: 0.5))
    }
}

#Preview {
    HStack {
        WidgetPictureElementsNumberView(number: 12, activeColor: .yellow)
        WidgetPictureElementsNumberView(number: 7, activeColor: nil)
    }
}
