#if !os(watchOS)
import SwiftUI

/// A web page framed in a card, under the card's title where it has one. The SwiftUI
/// counterpart of the frontend's `hui-iframe-card`.
///
/// The page itself is the caller's: the package loads nothing, and takes whatever view shows it.
/// Given a number of rows by a grid it fills them; left to itself it is as tall as its
/// proportions make it for the width it gets.
public struct HAWebFrameCard<Content: View>: View {
    @Environment(\.haCardFillsHeight) private var fillsHeight
    private let title: String?
    private let heightOverWidth: CGFloat
    private let showsBackground: Bool
    private let content: Content

    /// - Parameters:
    ///   - heightOverWidth: How tall the frame is for its width where nothing else decides:
    ///     the frontend's `aspect_ratio`, which is a half when the card names none.
    ///   - showsBackground: `false` for the frontend's `hide_background`: the page alone, on
    ///     no card.
    public init(
        title: String? = nil,
        heightOverWidth: CGFloat = 0.5,
        showsBackground: Bool = true,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.heightOverWidth = heightOverWidth
        self.showsBackground = showsBackground
        self.content = content()
    }

    public var body: some View {
        if showsBackground {
            HACard(header: title) { frame }
        } else {
            frame
                .clipShape(RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.oneAndHalf))
        }
    }

    @ViewBuilder private var frame: some View {
        if fillsHeight {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            Color.clear
                .aspectRatio(1 / max(heightOverWidth, 0.01), contentMode: .fit)
                .overlay { content }
        }
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAWebFrameCard(title: "Grafana") {
            Color.haPrimary.opacity(0.2)
        }
        HAWebFrameCard(heightOverWidth: 0.25, showsBackground: false) {
            Color.haPrimary.opacity(0.2)
        }
    }
    .padding()
}

extension HAWebFrameCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-iframe-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
