#if !os(watchOS)
import SwiftUI

/// The row of open, stop and close under a cover's drawing. The SwiftUI counterpart of the
/// frontend's `ha-more-info-cover-buttons`.
public struct HAMoreInfoCoverButtons: View {
    /// `max-width: 104px; height: 64px` of each button, and `max-width: 360px` of the row.
    private static let buttonMaxWidth: CGFloat = 104
    private static let buttonHeight: CGFloat = 64
    private static let maxWidth: CGFloat = 360
    private static let iconSize: CGFloat = 22

    private let buttons: [HAMoreInfoCoverButton]

    public init(buttons: [HAMoreInfoCoverButton]) {
        self.buttons = buttons
    }

    public var body: some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            ForEach(buttons) { button in
                Button(action: button.action) {
                    VStack(spacing: DesignSystem.Spaces.half) {
                        MaterialDesignIconsImage(icon: button.icon, size: Self.iconSize)
                        Text(button.title)
                            .font(.system(size: 12, weight: .medium))
                            .lineLimit(1)
                    }
                    .foregroundStyle(button.isDisabled ? Color.haDisabledText : Color(uiColor: .label))
                    .frame(maxWidth: Self.buttonMaxWidth)
                    .frame(height: Self.buttonHeight)
                    .background(Color.haDisabled.opacity(0.2))
                    .clipShape(RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.two))
                }
                .buttonStyle(.haControl)
                .disabled(button.isDisabled)
                .accessibilityLabel(Text(button.label))
            }
        }
        .frame(maxWidth: Self.maxWidth)
    }
}

#Preview {
    HAMoreInfoCoverButtons(buttons: [
        HAMoreInfoCoverButton(id: "open", icon: .arrowUpIcon, title: "Open", label: "Open cover") {},
        HAMoreInfoCoverButton(id: "stop", icon: .stopIcon, title: "Stop", label: "Stop cover") {},
        HAMoreInfoCoverButton(
            id: "close",
            icon: .arrowDownIcon,
            title: "Close",
            label: "Close cover",
            isDisabled: true
        ) {},
    ])
    .padding()
}

extension HAMoreInfoCoverButtons: FrontendComponent {
    public static var frontendComponentName: String { "ha-more-info-cover-buttons" }
    public static var frontendComponentVersion: String { "2026-12-11" }
}
#endif
