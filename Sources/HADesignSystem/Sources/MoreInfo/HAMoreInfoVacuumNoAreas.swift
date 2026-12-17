#if !os(watchOS)
import HAIconic
import SwiftUI

/// What the clean-areas screen says for a vacuum with no area mapped to it, and the button that
/// leads to mapping them for whoever can. The `.empty` of the frontend's
/// `ha-more-info-view-vacuum-clean-areas`.
public struct HAMoreInfoVacuumNoAreas: View {
    private let header: String
    private let text: String
    private let configureTitle: String?
    private let onConfigure: () -> Void

    private static let iconSize: CGFloat = 48
    private static let maxWidth: CGFloat = 420

    /// - Parameter configureTitle: the button's words. `nil` for someone who cannot map areas,
    ///   who gets no button.
    public init(header: String, text: String, configureTitle: String? = nil, onConfigure: @escaping () -> Void = {}) {
        self.header = header
        self.text = text
        self.configureTitle = configureTitle
        self.onConfigure = onConfigure
    }

    public var body: some View {
        VStack(spacing: .zero) {
            MaterialDesignIconsImage(icon: .textureBoxIcon, size: Self.iconSize)
            Text(header)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color(uiColor: .label))
                .padding(.top, DesignSystem.Spaces.oneAndHalf)
                .padding(.bottom, DesignSystem.Spaces.one)
            Text(text)
                .font(.system(size: 14))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, DesignSystem.Spaces.two)
            if let configureTitle {
                Button(action: onConfigure) {
                    HStack(spacing: DesignSystem.Spaces.one) {
                        MaterialDesignIconsImage(icon: .cogOutlineIcon, size: 18)
                        Text(configureTitle)
                    }
                }
                .buttonStyle(.haCompact(.brand, appearance: .plain))
            }
        }
        .foregroundStyle(Color(uiColor: .secondaryLabel))
        .padding(.vertical, DesignSystem.Spaces.four)
        .padding(.horizontal, DesignSystem.Spaces.two)
        .frame(maxWidth: Self.maxWidth)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    HAMoreInfoVacuumNoAreas(
        header: "No areas to clean",
        text: "Map the vacuum's segments to areas to clean them one by one.",
        configureTitle: "Configure"
    )
}
#endif
