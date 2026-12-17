#if !os(watchOS)
import SwiftUI

/// The round swatches under a light's controls, each a colour it can be set to with one tap. The
/// SwiftUI counterpart of the frontend's `ha-more-info-light-favorite-colors`.
public struct HAMoreInfoFavoriteColors: View {
    /// `--ha-favorite-color-button-size`.
    private static let size: CGFloat = 40
    /// `--favorite-items-max-width`: four swatches to a row.
    private static let maxWidth: CGFloat = 250

    private let colors: [HAMoreInfoFavoriteColor]
    private let isDisabled: Bool

    public init(colors: [HAMoreInfoFavoriteColor], isDisabled: Bool = false) {
        self.colors = colors
        self.isDisabled = isDisabled
    }

    public var body: some View {
        FlowLayout(spacing: DesignSystem.Spaces.two, centersRows: true) {
            ForEach(colors) { favorite in
                Button(action: favorite.action) {
                    Circle()
                        .fill(favorite.color)
                        .overlay {
                            if favorite.isPale {
                                Circle().strokeBorder(Color(uiColor: .separator), lineWidth: 1)
                            }
                        }
                        .frame(width: Self.size, height: Self.size)
                }
                .buttonStyle(.plain)
                .haHapticOnTap()
                .accessibilityLabel(Text(favorite.label))
            }
        }
        .frame(maxWidth: Self.maxWidth)
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.5 : 1)
    }
}

#Preview {
    HAMoreInfoFavoriteColors(colors: [
        HAMoreInfoFavoriteColor(id: "1", color: .orange, isPale: false, label: "Orange") {},
        HAMoreInfoFavoriteColor(id: "2", color: Color(red: 1, green: 0.9, blue: 0.8), isPale: true, label: "Warm") {},
        HAMoreInfoFavoriteColor(id: "3", color: .white, isPale: true, label: "White") {},
        HAMoreInfoFavoriteColor(id: "4", color: .blue, isPale: false, label: "Blue") {},
        HAMoreInfoFavoriteColor(id: "5", color: .purple, isPale: false, label: "Purple") {},
    ])
    .padding()
}

extension HAMoreInfoFavoriteColors: FrontendComponent {
    public static var frontendComponentName: String { "ha-more-info-light-favorite-colors" }
    public static var frontendComponentVersion: String { "2026-12-11" }
}
#endif
