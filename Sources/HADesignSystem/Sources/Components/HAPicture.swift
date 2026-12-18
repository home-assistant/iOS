#if !os(watchOS)
import SwiftUI

/// A picture at its own proportions, as wide as the room it is given, with a card's corners. The
/// frontend's `hui-picture-card`, which draws its image and nothing around it.
///
/// ``HAPictureCard`` crops a picture to a ratio and can caption it; this one shows all of it.
public struct HAPicture: View {
    private let image: Image

    public init(image: Image) {
        self.image = image
    }

    public var body: some View {
        image
            .resizable()
            .scaledToFit()
            .clipShape(RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.oneAndHalf))
            .frame(maxWidth: .infinity)
    }
}

#Preview {
    HAPicture(image: Image(systemSymbol: .photo))
        .padding()
}

extension HAPicture: FrontendComponent {
    public static var frontendComponentName: String {
        "hui-picture-card"
    }

    public static var frontendComponentVersion: String {
        "2026-12-18"
    }
}
#endif
