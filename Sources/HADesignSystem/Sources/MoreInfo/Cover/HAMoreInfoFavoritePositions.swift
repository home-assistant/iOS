#if !os(watchOS)
import SwiftUI

/// The pills under a cover's buttons, each a position it can be sent to with one tap. The
/// SwiftUI counterpart of the frontend's `ha-more-info-cover-favorite-positions`.
public struct HAMoreInfoFavoritePositions: View {
    /// `width: 72px; height: 36px` of each pill, and `max-width: 384px` of the row.
    private static let size = CGSize(width: 72, height: 36)
    private static let maxWidth: CGFloat = 384

    private let positions: [HAMoreInfoFavoritePosition]
    private let activeColor: Color
    private let isDisabled: Bool

    /// - Parameter activeColor: Fills the pill of the position the cover is at:
    ///   `--favorite-item-active-background-color`.
    public init(positions: [HAMoreInfoFavoritePosition], activeColor: Color = .haPrimary, isDisabled: Bool = false) {
        self.positions = positions
        self.activeColor = activeColor
        self.isDisabled = isDisabled
    }

    public var body: some View {
        FlowLayout(spacing: DesignSystem.Spaces.two, centersRows: true) {
            ForEach(positions) { position in
                Button(action: position.action) {
                    Text(position.title)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(position.isActive ? Color.white : Color(uiColor: .label))
                        .frame(width: Self.size.width, height: Self.size.height)
                        .background(position.isActive ? activeColor : Color.haDisabled.opacity(0.2))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .haHapticOnTap()
                .accessibilityLabel(Text(position.label))
                .accessibilityAddTraits(position.isActive ? .isSelected : [])
            }
        }
        .frame(maxWidth: Self.maxWidth)
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.5 : 1)
    }
}

#Preview {
    HAMoreInfoFavoritePositions(positions: [
        HAMoreInfoFavoritePosition(id: "0", title: "0%", label: "Set position to 0%") {},
        HAMoreInfoFavoritePosition(id: "25", title: "25%", label: "Set position to 25%", isActive: true) {},
        HAMoreInfoFavoritePosition(id: "75", title: "75%", label: "Set position to 75%") {},
        HAMoreInfoFavoritePosition(id: "100", title: "100%", label: "Set position to 100%") {},
    ])
    .padding()
}

extension HAMoreInfoFavoritePositions: FrontendComponent {
    public static var frontendComponentName: String { "ha-more-info-cover-favorite-positions" }
    public static var frontendComponentVersion: String { "2026-12-11" }
}
#endif
