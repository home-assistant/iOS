import SwiftUI

/// The number of an icon, where the icon is on the picture. The button with the same number is
/// beside the picture.
struct WidgetPictureElementsNumberView: View {
    static let size: CGFloat = 18

    let number: Int
    /// The color of the state while the entity is on, open or otherwise active: the number is then
    /// on a disc of that color, the way a lit icon stands out. `nil` while it is not.
    let activeColor: Color?

    var body: some View {
        Text(verbatim: "\(number)")
            .font(.system(size: 10, weight: .bold, design: .rounded))
            .monospacedDigit()
            .minimumScaleFactor(0.7)
            .lineLimit(1)
            .foregroundStyle(activeColor == nil ? Color.white : Color.black)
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
