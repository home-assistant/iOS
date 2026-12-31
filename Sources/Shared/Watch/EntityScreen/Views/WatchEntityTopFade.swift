import SwiftUI

/// The shade at the top of a screen. The watch draws the clock and the entity's name there in white,
/// which a bright colour would hide.
struct WatchEntityTopFade: View {
    /// The screen's width over the width the sizes were drawn for.
    let scale: CGFloat

    var body: some View {
        LinearGradient(
            stops: [
                .init(color: .black.opacity(0.4), location: 0),
                // The name is the second line, and needs the shade as much as the clock.
                .init(color: .black.opacity(0.2), location: 0.6),
                .init(color: .clear, location: 1),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .frame(height: 76 * scale)
        .frame(maxHeight: .infinity, alignment: .top)
        .allowsHitTesting(false)
    }
}

#Preview {
    WatchEntityTopFade(scale: 1)
        .frame(width: 208, height: 248)
        .background(.yellow)
}
