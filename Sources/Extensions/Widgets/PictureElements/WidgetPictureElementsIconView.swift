import Shared
import SwiftUI

struct WidgetPictureElementsIconView: View {
    static let size: CGFloat = 24

    let icon: MaterialDesignIcons
    let color: Color

    var body: some View {
        MaterialDesignIconsImage(icon: icon, size: Self.size * 0.62)
            .foregroundStyle(color)
            .frame(width: Self.size, height: Self.size)
            // Legible on any picture, light or dark.
            .background(.black.opacity(0.55), in: Circle())
            .overlay(Circle().strokeBorder(.white.opacity(0.2), lineWidth: 0.5))
    }
}

#Preview {
    WidgetPictureElementsIconView(icon: .lightbulbIcon, color: .yellow)
}
