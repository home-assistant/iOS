#if !os(watchOS)
import HAIconic
import SwiftUI

/// What stands where a card would be while the app has no version of it: a card that says so,
/// and which card it is.
public struct HACardPlaceholder: View {
    private let title: String
    private let message: String

    public init(title: String, message: String) {
        self.title = title
        self.message = message
    }

    public var body: some View {
        HACard {
            HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                MaterialDesignIconsImage(icon: .alertCircleOutlineIcon, size: 24)
                    .foregroundStyle(.secondary)
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.micro) {
                    Text(title)
                        .font(DesignSystem.Font.subheadline.weight(.medium))
                    Text(message)
                        .font(DesignSystem.Font.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(DesignSystem.Spaces.oneAndHalf)
        }
    }
}

#Preview {
    HACardPlaceholder(title: "Card not available", message: "The \"gauge\" card has no native version yet.")
        .padding()
}
#endif
