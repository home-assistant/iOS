import HAKit

/// Where a picture glance card's picture comes from: a camera's still, the picture the card names
/// for the state its entity is in, an image entity's picture, or the card's own picture. The
/// frontend's `hui-picture-glance-card` with its `hui-image`.
public enum PictureGlanceImage {
    public static func source(
        of card: HADashboardPictureGlanceCard,
        entity: HAEntity?,
        imageEntity: HAEntity?
    ) -> DashboardImageSource? {
        if let camera = card.cameraImage {
            return .camera(entityId: camera)
        }
        if let state = entity?.state, let path = card.stateImage?[state]?.stringValue {
            return .serverPath(path)
        }
        if card.imageEntity != nil {
            return (imageEntity?.attributes.dictionary["entity_picture"] as? String)
                .map(DashboardImageSource.serverPath)
        }
        return card.image?.source.map(DashboardImageSource.serverPath)
    }
}
