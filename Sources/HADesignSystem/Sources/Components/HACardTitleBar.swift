#if !os(watchOS)
import HAIconic
import SwiftUI

/// The top of a card that is about one entity: its name in the middle, and at the end the
/// button that opens everything else about it. The `.title` and `.more-info` of the frontend's
/// `hui-thermostat-card` and `hui-humidifier-card`.
public struct HACardTitleBar: View {
    private let title: String
    private let moreLabel: String
    private let onMore: () -> Void

    /// - Parameter moreLabel: what the button is read out as.
    public init(title: String, moreLabel: String, onMore: @escaping () -> Void) {
        self.title = title
        self.moreLabel = moreLabel
        self.onMore = onMore
    }

    public var body: some View {
        Text(title)
            .font(DesignSystem.Font.body)
            .lineLimit(1)
            // The name stays clear of the button, on both sides so that it stays centred.
            .padding(.horizontal, DesignSystem.Spaces.five)
            .frame(maxWidth: .infinity)
            .overlay(alignment: .trailing) {
                Button(action: onMore) {
                    MaterialDesignIconsImage(icon: .dotsVerticalIcon, size: 24)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(moreLabel)
            }
    }
}

#Preview {
    HACard {
        HACardTitleBar(title: "Living room thermostat", moreLabel: "More information") {}
            .padding()
    }
    .padding()
}

extension HACardTitleBar: FrontendComponent {
    public static var frontendComponentName: String {
        "hui-thermostat-card"
    }

    public static var frontendComponentVersion: String {
        "2026-12-18"
    }
}
#endif
