#if !os(watchOS)
import HAIconic
import SwiftUI

/// The place of a picture that is on its way: a card with the outline of one in its middle.
public struct HAPicturePlaceholder: View {
    private let minHeight: CGFloat

    public init(minHeight: CGFloat) {
        self.minHeight = minHeight
    }

    public var body: some View {
        HACard {
            MaterialDesignIconsImage(icon: .imageOutlineIcon, size: 32)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, minHeight: minHeight)
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    HAPicturePlaceholder(minHeight: 120)
        .padding()
}
#endif
