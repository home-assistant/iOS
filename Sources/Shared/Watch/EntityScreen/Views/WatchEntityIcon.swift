import SwiftUI

/// A Material Design icon that takes the colour of the text around it.
struct WatchEntityIcon: View {
    let icon: MaterialDesignIcons
    var size: CGFloat = 24

    var body: some View {
        Image(uiImage: icon.image(ofSize: CGSize(width: max(size, 1), height: max(size, 1)), color: .white))
            .renderingMode(.template)
            .accessibilityHidden(true)
    }
}

#Preview {
    WatchEntityIcon(icon: .lightbulbIcon, size: 46)
        .foregroundStyle(.orange)
}
