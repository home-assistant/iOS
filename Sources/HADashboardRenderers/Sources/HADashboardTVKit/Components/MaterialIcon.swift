#if os(tvOS)
import SwiftUI

/// A Material Design icon, in the colour of the text around it.
public struct MaterialIcon: View {
    private let icon: MaterialDesignIcons
    private let size: CGFloat

    public init(icon: MaterialDesignIcons, size: CGFloat = 44) {
        self.icon = icon
        self.size = size
    }

    public var body: some View {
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
        MaterialIcon(icon: .lockIcon, size: 80)
    }
}
#endif
