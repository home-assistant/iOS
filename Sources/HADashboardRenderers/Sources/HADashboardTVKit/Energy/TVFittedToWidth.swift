#if os(tvOS)
import SwiftUI

/// Scales something of a fixed size to the width there is.
struct TVFittedToWidth: ViewModifier {
    let size: CGSize

    /// No larger than this, where the card is as wide as the screen.
    private static let largest: CGFloat = 1.25

    func body(content: Content) -> some View {
        GeometryReader { geometry in
            let scale = min(geometry.size.width / size.width, Self.largest)
            content
                .scaleEffect(scale, anchor: .topLeading)
                .frame(width: size.width * scale, height: size.height * scale, alignment: .topLeading)
                .frame(maxWidth: .infinity)
        }
        .aspectRatio(size.width / size.height, contentMode: .fit)
        .frame(maxWidth: size.width * Self.largest)
    }
}
#endif
