#if os(watchOS)
import HAIconicKit
import SwiftUI

/// A Material Design icon, in the colour of the text around it.
struct MaterialIcon: View {
    let icon: MaterialDesignIcons
    var size = WatchDashboardMetrics.iconSize

    var body: some View {
        Image(uiImage: icon.image(ofSize: CGSize(width: size, height: size), color: .white))
            .renderingMode(.template)
            .resizable()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

#Preview {
    HStack {
        MaterialIcon(icon: .lightbulbIcon)
            .foregroundStyle(.yellow)
        MaterialIcon(icon: .lockIcon, size: 40)
    }
}
#endif
