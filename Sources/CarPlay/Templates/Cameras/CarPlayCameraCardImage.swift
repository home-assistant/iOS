#if !os(macOS)
import CarPlay
import SFSafeSymbols
import UIKit

/// Draws the image of a camera's card, always 16:9: the first card's aspect ratio lays out its row.
enum CarPlayCameraCardImage {
    private static let aspectRatio: CGFloat = 16 / 9
    /// For when CarPlay doesn't tell its own, which it only does while connected.
    private static let defaultHeight: CGFloat = 120
    /// Stills are no wider than this, and CarPlay stops answering while it takes in larger images.
    private static let maximumPixelWidth: CGFloat = 640

    /// The still cropped to fill the card, or a camera icon while there is none.
    @available(iOS 26.4, macOS 26.4, *)
    static func image(from still: UIImage?) -> UIImage {
        let maximumHeight = CPListImageRowItemCardElement.maximumFullHeightImageSize.height
        let height = maximumHeight > 0 ? maximumHeight : defaultHeight
        let size = CGSize(width: height * aspectRatio, height: height)
        let icon = UIImage(systemSymbol: .webCameraFill).withTintColor(.white, renderingMode: .alwaysOriginal)
        let image = still ?? icon
        let scale = still == nil
            ? height / 2 / max(icon.size.width, icon.size.height)
            : max(size.width / image.size.width, size.height / image.size.height)
        let imageSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)

        let format = UIGraphicsImageRendererFormat.preferred()
        format.opaque = true
        format.scale = min(format.scale, maximumPixelWidth / size.width)
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor.black.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            image.draw(in: CGRect(
                x: (size.width - imageSize.width) / 2,
                y: (size.height - imageSize.height) / 2,
                width: imageSize.width,
                height: imageSize.height
            ))
        }
    }
}
#endif
