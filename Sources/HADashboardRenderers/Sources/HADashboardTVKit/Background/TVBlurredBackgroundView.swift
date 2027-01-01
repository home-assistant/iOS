#if os(tvOS)
import SwiftUI

/// The pictures behind a page, out of focus at the top and sharper the further down, for what is written
/// there to be read: the page's name, its views and its badges have no card behind them.
///
/// It is drawn once into one image. A blur over the whole of a television's screen is too much to work out
/// again for each frame of a page that scrolls.
struct TVBlurredBackgroundView: View, Equatable {
    let layers: [ThemeBackgroundLayer]
    /// By their addresses.
    let pictures: [String: UIImage]

    /// One blur over the others: the stronger, the sooner it is gone.
    struct Step: Hashable {
        let radius: CGFloat
        /// How far down the page it starts to fade, and is gone, from 0 to 1.
        let fadesFrom: CGFloat
        let fadesTo: CGFloat
    }

    static let steps = [
        Step(radius: 10, fadesFrom: 0.23, fadesTo: 0.65),
        Step(radius: 28, fadesFrom: 0.16, fadesTo: 0.47),
        Step(radius: 60, fadesFrom: 0.10, fadesTo: 0.29),
    ]

    var body: some View {
        ZStack {
            picture
            ForEach(Self.steps, id: \.self) { step in
                picture
                    .blur(radius: step.radius, opaque: true)
                    .mask {
                        LinearGradient(
                            stops: [
                                .init(color: .black, location: step.fadesFrom),
                                .init(color: .clear, location: step.fadesTo),
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }
            }
        }
        .drawingGroup()
    }

    private var picture: some View {
        TVBackgroundLayersView(layers: layers, pictures: pictures)
    }
}

#Preview {
    TVBlurredBackgroundView(layers: [], pictures: [:])
}
#endif
