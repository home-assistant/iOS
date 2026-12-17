#if !os(watchOS)
import SwiftUI

/// An entity drawn as a picture, in practice a camera's still, as a cell of a dashboard's grid:
/// the picture fills the frame it is given and is cropped to it, with what it is called and the
/// state it is in on a small plate at its foot. The frontend's `hui-picture-entity-card`.
///
/// ``HAPictureCard`` is the same card at a ratio of its own, for where nothing gives it a frame.
public struct HAPictureEntityCard: View {
    private let image: Image
    private let caption: String?

    /// - Parameter caption: the name, the state or both. `nil` leaves the picture bare.
    public init(image: Image, caption: String? = nil) {
        self.image = image
        self.caption = caption
    }

    public var body: some View {
        // The frame comes from outside; the picture fills it and is cropped to it.
        Color.clear
            .overlay {
                image
                    .resizable()
                    .scaledToFill()
            }
            .clipShape(RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.oneAndHalf))
            .overlay(alignment: .bottomLeading) {
                if let caption {
                    Text(caption)
                        .font(DesignSystem.Font.footnote.weight(.medium))
                        .foregroundStyle(.white)
                        .padding(.horizontal, DesignSystem.Spaces.one)
                        .padding(.vertical, DesignSystem.Spaces.half)
                        .background(.black.opacity(0.5), in: Capsule())
                        .padding(DesignSystem.Spaces.one)
                }
            }
    }
}

#Preview {
    HAPictureEntityCard(image: Image(systemSymbol: .photo), caption: "Front door · Idle")
        .frame(height: 160)
        .padding()
}

extension HAPictureEntityCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-picture-entity-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
