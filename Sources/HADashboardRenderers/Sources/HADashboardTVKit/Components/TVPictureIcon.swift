#if os(tvOS)
import SwiftUI

/// An icon in a dark circle, so that it reads on whatever picture is behind it. White in focus.
struct TVPictureIcon: View {
    let icon: MaterialDesignIcons
    let color: Color
    var size = TVDashboardMetrics.iconCircle
    let isFocused: Bool

    var body: some View {
        MaterialIcon(icon: icon, size: size * 0.6)
            .foregroundStyle(isFocused ? .black : color)
            .frame(width: size, height: size)
            .background(isFocused ? .white : .black.opacity(0.7), in: Circle())
    }
}

#Preview {
    HStack(spacing: 40) {
        TVPictureIcon(icon: .lightbulbIcon, color: .yellow, isFocused: false)
        TVPictureIcon(icon: .lightbulbIcon, color: .yellow, isFocused: true)
    }
    .padding(80)
}
#endif
