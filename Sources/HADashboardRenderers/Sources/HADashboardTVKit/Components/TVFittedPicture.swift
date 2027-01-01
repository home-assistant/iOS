#if os(tvOS)
import SwiftUI

/// A picture as wide as its card, at its own shape or the one the card gives it, and never taller
/// than the screen. While it loads, its place is kept.
struct TVFittedPicture: View {
    @Environment(\.dashboardTheme) private var theme

    let picture: UIImage?
    /// The width over the height. `nil` for the picture's own.
    var aspectRatio: CGFloat?

    var body: some View {
        theme.color(.card)
            .aspectRatio(Self.shape(of: picture, aspectRatio: aspectRatio), contentMode: .fit)
            .overlay {
                if let picture {
                    Image(uiImage: picture)
                        .resizable()
                        .scaledToFill()
                }
            }
            .clipped()
            .frame(maxWidth: .infinity, maxHeight: TVDashboardMetrics.maximumPictureHeight)
    }

    private static let defaultAspectRatio: CGFloat = 16 / 9

    /// The width over the height a picture is drawn at: the one asked for, or its own.
    static func shape(of picture: UIImage?, aspectRatio: CGFloat?) -> CGFloat {
        if let aspectRatio {
            return aspectRatio
        }
        guard let size = picture?.size, size.width > 0, size.height > 0 else {
            return defaultAspectRatio
        }
        return size.width / size.height
    }
}

#Preview {
    TVFittedPicture(picture: nil)
        .padding(80)
}
#endif
