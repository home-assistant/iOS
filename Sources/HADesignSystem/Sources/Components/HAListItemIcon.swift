#if !os(watchOS)
import HAIconic
import SwiftUI

/// The glyph at either end of a row of a list, or nothing where the row has none.
public struct HAListItemIcon: View {
    private let icon: MaterialDesignIcons?
    private let size: CGFloat

    public init(icon: MaterialDesignIcons?, size: CGFloat = 24) {
        self.icon = icon
        self.size = size
    }

    public var body: some View {
        if let icon {
            MaterialDesignIconsImage(icon: icon, size: size)
                .accessibilityHidden(true)
        }
    }
}

#Preview {
    HStack {
        HAListItemIcon(icon: .carIcon)
        HAListItemIcon(icon: .chevronRightIcon)
        HAListItemIcon(icon: nil)
    }
    .padding()
}
#endif
