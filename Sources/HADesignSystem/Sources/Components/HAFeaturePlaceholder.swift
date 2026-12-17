#if !os(watchOS)
import HAIconic
import SwiftUI

/// What stands where a card's feature would be while the app has no control for it: its type in
/// a quiet bar the height of a feature. Tapping it says what is missing.
public struct HAFeaturePlaceholder: View {
    private let title: String
    private let accessibilityLabel: String
    private let onTap: () -> Void

    /// `--feature-height` and `--feature-border-radius` of the frontend's card features.
    private static let height: CGFloat = 42
    private static let cornerRadius: CGFloat = 12

    /// - Parameters:
    ///   - title: the feature's type, as its configuration names it.
    ///   - accessibilityLabel: the same, said in words.
    public init(title: String, accessibilityLabel: String, onTap: @escaping () -> Void) {
        self.title = title
        self.accessibilityLabel = accessibilityLabel
        self.onTap = onTap
    }

    public var body: some View {
        Button(action: onTap) {
            HStack(spacing: DesignSystem.Spaces.one) {
                MaterialDesignIconsImage(icon: .hammerWrenchIcon, size: 16)
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(.secondary)
            .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
            .frame(maxWidth: .infinity, minHeight: Self.height)
            .background(Color.haNeutralQuietFill)
            .clipShape(RoundedRectangle(cornerRadius: Self.cornerRadius))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }
}

#Preview {
    HAFeaturePlaceholder(title: "target-humidity", accessibilityLabel: "target-humidity is not available") {}
        .padding()
}
#endif
