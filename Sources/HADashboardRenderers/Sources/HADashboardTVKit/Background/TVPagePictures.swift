#if os(tvOS)
import UIKit

/// The pictures behind the pages, fetched once: going from one view to the next keeps the picture they share
/// on screen.
@MainActor
final class TVPagePictures {
    static let shared = TVPagePictures()

    /// A television's screen, in pixels.
    private nonisolated static let longestSide: CGFloat = 3840
    private let pictures = NSCache<NSString, UIImage>()

    private init() {
        // They are large, and few are on screen in turn.
        pictures.countLimit = 4
    }

    /// One that has been fetched before.
    func picture(at address: String, of context: DashboardContext) -> UIImage? {
        pictures.object(forKey: key(address, context))
    }

    /// Fetches one, unless it has been before. `nil` when it cannot be had or is no picture.
    func load(_ address: String, of context: DashboardContext) async -> UIImage? {
        if let picture = picture(at: address, of: context) {
            return picture
        }
        guard let data = await context.pictureData(at: address), let picture = await Self.picture(from: data) else {
            return nil
        }
        pictures.setObject(picture, forKey: key(address, context))
        return picture
    }

    private func key(_ address: String, _ context: DashboardContext) -> NSString {
        "\(ObjectIdentifier(context).hashValue) \(address)" as NSString
    }

    /// Decoded away from the main thread, and no larger than a screen has use for.
    private nonisolated static func picture(from data: Data) async -> UIImage? {
        guard let image = UIImage(data: data), image.size.width > 0, image.size.height > 0 else {
            return nil
        }
        let scale = longestSide / max(image.size.width, image.size.height)
        guard scale < 1 else {
            return await image.byPreparingForDisplay() ?? image
        }
        return await image.byPreparingThumbnail(ofSize: CGSize(
            width: image.size.width * scale,
            height: image.size.height * scale
        )) ?? image
    }
}
#endif
