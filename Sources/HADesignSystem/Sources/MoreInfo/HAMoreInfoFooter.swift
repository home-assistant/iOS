#if !os(watchOS)
import SwiftUI

/// The bar at the bottom of a screen of an entity's details that holds what the screen does: its
/// buttons over a line, on the card's colour down to the edge of the screen. The `.footer` and
/// `.buttons` of the frontend's more-info views.
public struct HAMoreInfoFooter<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        HStack {
            content
        }
        .padding(DesignSystem.Spaces.two)
        .frame(maxWidth: .infinity)
        .background(Color.haCardBackground.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.haDivider)
                .frame(height: DesignSystem.Border.Width.default)
        }
    }
}

#Preview {
    VStack {
        Spacer()
        HAMoreInfoFooter {
            Spacer(minLength: .zero)
            Button("Start cleaning") {}
                .buttonStyle(.haCompact())
        }
    }
}
#endif
