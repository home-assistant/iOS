#if !os(watchOS)
import HAIconic
import SwiftUI

/// The chip at the end of a set of chips that adds one more: "Add label". The filled
/// `ha-button` the frontend's `ha-labels-picker` ends its chips with.
public struct HAAddChipButton: View {
    private let title: String
    private let icon: MaterialDesignIcons
    private let action: () -> Void

    private static let height: CGFloat = 32

    public init(_ title: String, icon: MaterialDesignIcons = .playlistPlusIcon, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: DesignSystem.Spaces.one) {
                MaterialDesignIconsImage(icon: icon, size: 20)
                Text(title)
                    .font(.system(size: 14, weight: .medium))
            }
            .foregroundStyle(Color.haPrimary)
            .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
            .frame(height: Self.height)
            .background(Color.haPrimaryNormalFill)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HAFormFieldBox {
        HAAddChipButton("Add label") {}
    }
    .padding()
}

extension HAAddChipButton: FrontendComponent {
    public static var frontendComponentName: String {
        "ha-labels-picker"
    }

    public static var frontendComponentVersion: String {
        "2026-12-18"
    }
}
#endif
