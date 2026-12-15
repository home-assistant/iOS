import Foundation

/// The `picture` card: an image, which can act on a tap. `PictureCardConfig` in the frontend.
public struct LovelacePictureCard: Equatable, Sendable {
    /// A path on the server or a URL. A picture picked from the media library has no path a
    /// client can read without resolving it, and is left out.
    public let image: String?
    /// An `image` or `person` entity whose picture is shown in place of `image`.
    public let imageEntity: String?
    public let altText: String?
    public let tapAction: LovelaceAction?

    public init(value: LovelaceValue) {
        self.image = value["image"]?.stringValue
        self.imageEntity = value["image_entity"]?.stringValue
        self.altText = value["alt_text"]?.stringValue
        self.tapAction = LovelaceAction(value: value["tap_action"])
    }
}
